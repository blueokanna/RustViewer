fn main() -> Result<(), Box<dyn std::error::Error>> {
    #[cfg(windows)]
    {
        let version = include_str!("../../flutter/pubspec.yaml")
            .lines()
            .find_map(|line| line.strip_prefix("version:"))
            .ok_or("missing Flutter version")?
            .trim();
        let (release, build) = version
            .split_once('+')
            .ok_or("missing Flutter build number")?;
        if release != env!("CARGO_PKG_VERSION") {
            return Err("portable and Flutter release versions differ".into());
        }
        let mut resource_version = 0u64;
        for part in release.split('.').chain(std::iter::once(build)) {
            resource_version = (resource_version << 16) | u64::from(part.parse::<u16>()?);
        }
        let mut res = winresource::WindowsResource::new();
        res.set_icon("../../res/icon.ico")
            .set("CompanyName", "RustViewer")
            .set("ProductName", "RustViewer")
            .set("FileDescription", "RustViewer Remote Desktop")
            .set("OriginalFilename", "rustviewer.exe")
            .set("LegalCopyright", "Copyright © RustViewer contributors and the RustDesk Authors. Licensed under AGPLv3.")
            .set("FileVersion", version)
            .set("ProductVersion", version)
            .set_version_info(winresource::VersionInfo::FILEVERSION, resource_version)
            .set_version_info(winresource::VersionInfo::PRODUCTVERSION, resource_version)
            .set_language(winapi::um::winnt::MAKELANGID(
                winapi::um::winnt::LANG_ENGLISH,
                winapi::um::winnt::SUBLANG_ENGLISH_US,
            ))
            .set_manifest_file("../../res/manifest.xml");
        res.compile()?;
    }
    Ok(())
}
