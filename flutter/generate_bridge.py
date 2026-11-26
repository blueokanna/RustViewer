"""Regenerate the RustViewer bridge with flutter_rust_bridge_codegen 2.13.0."""

import os
from pathlib import Path
import shutil
import subprocess


def main():
    flutter = Path(__file__).resolve().parent
    root = flutter.parent
    generator = shutil.which('flutter_rust_bridge_codegen')
    expected = 'flutter_rust_bridge_codegen 2.13.0'
    if not generator or subprocess.check_output(
        [generator, '--version'], text=True
    ).strip() != expected:
        raise SystemExit('Install the matching generator with '
                         '`cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked`.')
    output = str(root / 'src' / 'bridge_generated.rs')
    if os.name == 'nt':
        # FRB compares this path with a canonical Windows verbatim path.
        output = ('\\\\?\\UNC\\' + output[2:] if output.startswith('\\\\')
                  else '\\\\?\\' + output)
    subprocess.run([
        generator, 'generate', '--rust-input', 'crate::flutter_ffi',
        '--rust-root', '.', '--rust-output', output, '--dart-root', 'flutter',
        '--dart-output', 'flutter/lib/native/bridge',
        '--dart-entrypoint-class-name', 'RustViewerCore', '--no-add-mod-to-lib',
        '--no-auto-upgrade-dependency', '--type-64bit-int', '--no-build-runner',
        '--no-dart-fix', '--stop-on-error',
    ], cwd=root, check=True)
    subprocess.run([shutil.which('dart') or 'dart', 'run', 'build_runner', 'build',
                    '--delete-conflicting-outputs',
                    '--build-filter=lib/native/bridge/flutter_ffi.freezed.dart'],
                   cwd=flutter, check=True)


if __name__ == '__main__':
    main()
