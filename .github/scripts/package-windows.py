"""Package a Windows x64 Release bundle and verify both shipped payloads."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

import brotli


ROOT = Path(__file__).resolve().parents[2]
BUNDLE = ROOT / 'flutter/build/windows/x64/runner/Release'
PORTABLE = ROOT / 'libs/portable'
PAYLOAD_MARKER = b'rustviewer'


def run(*args, **kwargs):
    return subprocess.run([str(arg) for arg in args], check=True, **kwargs)


def sha256(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def bundle_hashes(root):
    paths = sorted(path for path in root.rglob('*') if path.is_file())
    hashes = {path.relative_to(root).as_posix().lower(): sha256(path) for path in paths}
    if len(hashes) != len(paths):
        raise ValueError(f'Case-insensitive filename collision in {root}')
    return hashes


def verify_portable(portable, expected):
    blob = (PORTABLE / 'data.bin').read_bytes()
    if not blob.startswith(PAYLOAD_MARKER) or portable.read_bytes().count(blob) != 1:
        raise ValueError('The portable executable must embed exactly one generated payload')

    cursor = len(PAYLOAD_MARKER)

    def read(length):
        nonlocal cursor
        end = cursor + length
        if end > len(blob):
            raise ValueError('Truncated portable payload')
        value = blob[cursor:end]
        cursor = end
        return value

    def read_field():
        return read(int.from_bytes(read(4), 'big'))

    actual = {}
    while not blob.startswith(PAYLOAD_MARKER, cursor):
        name = read_field().decode().replace('\\', '/').removeprefix('./').lower()
        data = brotli.decompress(read_field())
        stored_md5 = read(32).decode()
        if name in actual or stored_md5 != hashlib.md5(data).hexdigest():
            raise ValueError(f'Invalid portable entry {name}')
        actual[name] = hashlib.sha256(data).hexdigest()

    entrypoint = blob[cursor + len(PAYLOAD_MARKER):].decode().replace('\\', '/')
    if entrypoint != './rustviewer.exe' or actual != expected:
        raise ValueError('Portable payload differs from the Release bundle')


def msbuild_path():
    vswhere = Path(os.environ['ProgramFiles(x86)']) / 'Microsoft Visual Studio/Installer/vswhere.exe'
    result = run(
        vswhere, '-latest', '-products', '*', '-version', '[17.0,18.0)',
        '-requires', 'Microsoft.Component.MSBuild', '-find', 'MSBuild/Current/Bin/MSBuild.exe',
        capture_output=True, text=True,
    )
    candidates = result.stdout.splitlines()
    if not candidates:
        raise RuntimeError('Visual Studio 2022 MSBuild is required')
    return candidates[0]


def package(stage, output):
    manifest = (ROOT / 'flutter/pubspec.yaml').read_text(encoding='utf-8')
    match = re.search(r'^version:[ \t]*(\d+\.\d+\.\d+)\+(\d+)[ \t]*$', manifest, re.M)
    if match is None:
        raise ValueError('Expected a Flutter version with a numeric build number')
    version, revision = match.groups()
    app_version = f'{version}+{revision}'

    stage.mkdir(parents=True)
    output.mkdir(parents=True)
    project = stage / 'res/msi'
    shutil.copytree(ROOT / 'res/msi', project, ignore=shutil.ignore_patterns('packages', 'bin', 'obj', 'x64', 'ARM64'))
    shutil.copy2(ROOT / 'res/icon.ico', project.parent)
    shutil.copy2(ROOT / 'LICENCE', stage)

    expected = bundle_hashes(BUNDLE)
    for name in ('rustviewer.exe', 'librustviewer.dll', 'dylib_virtual_display.dll', 'data/app.so'):
        if name not in expected:
            raise ValueError(f'Missing Release file {name}')

    msbuild = msbuild_path()
    configuration = ['/p:Configuration=Release', '/p:Platform=x64', '/v:minimal']
    run('nuget', 'restore', project / 'CustomActions/packages.config', '-PackagesDirectory', project / 'packages', '-NonInteractive')
    run(sys.executable, project / 'preprocess.py', '-d', BUNDLE, '-v', version, '--revision-version', revision)
    run(msbuild, project / 'Package/Package.wixproj', '/t:Restore', *configuration)
    run(msbuild, project / 'msi.sln', '/m', *configuration)
    generated_msi, = (project / 'Package/bin').rglob('Package.msi')
    msi = output / f'rustviewer-{version}-x64.msi'
    shutil.copy2(generated_msi, msi)

    portable = output / f'rustviewer-{version}-portable.exe'
    cargo_target = ROOT / 'target'
    run(sys.executable, PORTABLE / 'generate.py', '-f', BUNDLE, '-o', PORTABLE, '-l', '5',
        env={**os.environ, 'CARGO_TARGET_DIR': str(cargo_target)})
    shutil.copy2(cargo_target / 'release/rustviewer-portable-packer.exe', portable)
    verify_portable(portable, expected)

    extracted = stage / 'msi-extracted'
    run('msiexec.exe', '/a', msi, '/qn', f'TARGETDIR={extracted}', '/L*v', stage / 'msi-extract.log')
    runner, = extracted.rglob('rustviewer.exe')
    if bundle_hashes(runner.parent) != expected:
        raise ValueError('MSI payload differs from the Release bundle')
    result = run(runner, '--version', capture_output=True, text=True, timeout=30, cwd=runner.parent)
    if result.stdout.strip() != version:
        raise ValueError(f'MSI application reported an unexpected version: {result.stdout!r}')

    receipt = output / 'package-verification.json'
    receipt.write_text(json.dumps({
        'tag': f'v{app_version}',
        'commit': run('git', 'rev-parse', 'HEAD', cwd=ROOT, capture_output=True, text=True).stdout.strip(),
        'cargo_lock_sha256': sha256(ROOT / 'Cargo.lock'),
        'flutter_lock_sha256': sha256(ROOT / 'flutter/pubspec.lock'),
        'file_count': len(expected),
        'msi_sha256': sha256(msi),
        'portable_sha256': sha256(portable),
        'bundle': expected,
    }, indent=2) + '\n', encoding='utf-8', newline='\n')
    (output / 'SHA256SUMS').write_text(
        ''.join(f'{sha256(path)}  {path.name}\n' for path in (msi, portable, receipt)),
        encoding='ascii', newline='\n',
    )
    print(f'MSI and portable each match all {len(expected)} Release files. MSI --version reported {version}.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('stage', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    package(args.stage.resolve(), args.output.resolve())
