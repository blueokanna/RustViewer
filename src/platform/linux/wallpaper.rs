// Desktop setting paths and commands follow reujab/wallpaper.rs 3.2.0 (Unlicense).
use gtk::glib::{KeyFile, KeyFileFlags, Variant, VariantTy, variant::ToVariant};
use hbb_common::{ResultType, allow_err, anyhow::Context, bail, log};
use std::{
    env,
    fs::File,
    io::{BufRead, BufReader},
    process::Command,
    time::Instant,
};

const GNOME_SCHEMA: &str = "org.gnome.desktop.background";
const GNOME_LIGHT: &str = "picture-uri";
const GNOME_DARK: &str = "picture-uri-dark";
const XFCE_CHANNEL: &str = "xfce4-desktop";

enum WallpaperSetting {
    Gnome(&'static str),
    Dconf { key: &'static str, uri: bool },
    Kde,
    Xfce(String),
    Lxde,
}

impl WallpaperSetting {
    fn for_desktop(desktop: &str) -> ResultType<Vec<(Self, String)>> {
        if desktop.contains("GNOME") || matches!(desktop, "Unity" | "Pantheon") {
            let light = Self::Gnome(GNOME_LIGHT);
            let mut settings = vec![(light, gsettings_get(GNOME_LIGHT)?)];
            if let Ok(value) = gsettings_get(GNOME_DARK) {
                settings.push((Self::Gnome(GNOME_DARK), value));
            }
            return Ok(settings);
        }
        if desktop == "XFCE" {
            return xfce_properties()?
                .into_iter()
                .map(|property| {
                    let setting = Self::Xfce(property);
                    let value = setting.get()?;
                    Ok((setting, value))
                })
                .collect();
        }
        let setting = match desktop {
            "X-Cinnamon" => Self::Dconf {
                key: "/org/cinnamon/desktop/background/picture-uri",
                uri: true,
            },
            "MATE" => Self::Dconf {
                key: "/org/mate/desktop/background/picture-filename",
                uri: false,
            },
            "Deepin" => Self::Dconf {
                key: "/com/deepin/wrap/gnome/desktop/background/picture-uri",
                uri: true,
            },
            "KDE" => Self::Kde,
            "LXDE" => Self::Lxde,
            _ => bail!("unsupported desktop: {desktop}"),
        };
        let value = setting.get()?;
        Ok(vec![(setting, value)])
    }

    fn get(&self) -> ResultType<String> {
        match self {
            Self::Gnome(key) => gsettings_get(key),
            Self::Dconf { key, .. } => setting_string(&output("dconf", &["read", key])?),
            Self::Kde => {
                let path = dirs::config_dir()
                    .context("could not find config directory")?
                    .join("plasma-org.kde.plasma.desktop-appletsrc");
                for line in BufReader::new(File::open(path)?).lines() {
                    if let Some(uri) = line?.strip_prefix("Image=") {
                        return Ok(uri.trim().to_owned());
                    }
                }
                bail!("no KDE image found")
            }
            Self::Xfce(property) => output(
                "xfconf-query",
                &["--channel", XFCE_CHANNEL, "--property", property],
            ),
            Self::Lxde => {
                let session = env::var("DESKTOP_SESSION").unwrap_or_else(|_| "LXDE".into());
                let path = dirs::config_dir()
                    .context("could not find config directory")?
                    .join(format!("pcmanfm/{session}/desktop-items-0.conf"));
                let config = KeyFile::new();
                config.load_from_file(path, KeyFileFlags::NONE)?;
                Ok(config.string("*", "wallpaper")?.into())
            }
        }
    }

    fn set(&self, value: &str) -> ResultType<()> {
        match self {
            Self::Gnome(key) => gsettings_set(key, value),
            Self::Dconf { key, .. } => {
                output("dconf", &["write", key, &value.to_variant().print(false)])?;
                Ok(())
            }
            Self::Kde => {
                let uri = nextjson::to_string(&value)
                    .map_err(|error| hbb_common::anyhow::anyhow!("{error}"))?;
                let script = format!(
                    "for (const desktop of desktops()) {{\n\
                       desktop.currentConfigGroup = [\"Wallpaper\", \"org.kde.image\", \"General\"];\n\
                       desktop.writeConfig(\"Image\", {uri});\n\
                     }}"
                );
                output(
                    "qdbus",
                    &[
                        "org.kde.plasmashell",
                        "/PlasmaShell",
                        "org.kde.PlasmaShell.evaluateScript",
                        &script,
                    ],
                )?;
                Ok(())
            }
            Self::Xfce(property) => {
                output(
                    "xfconf-query",
                    &[
                        "--channel",
                        XFCE_CHANNEL,
                        "--property",
                        property,
                        "--set",
                        value,
                    ],
                )?;
                Ok(())
            }
            Self::Lxde => {
                output("pcmanfm", &["-w", value])?;
                Ok(())
            }
        }
    }

    fn cleared_value(&self) -> &'static str {
        match self {
            Self::Gnome(GNOME_LIGHT) | Self::Kde | Self::Dconf { uri: true, .. } => "file://",
            _ => "",
        }
    }
}

pub struct WallPaperRemover {
    settings: Vec<(WallpaperSetting, String)>,
}

impl WallPaperRemover {
    pub fn new() -> ResultType<Self> {
        let start = Instant::now();
        let desktop = env::var("XDG_CURRENT_DESKTOP").unwrap_or_default();
        let settings = WallpaperSetting::for_desktop(&desktop)?;
        if settings
            .iter()
            .all(|(_, value)| matches!(value.as_str(), "" | "file://"))
        {
            bail!("already solid color");
        }
        let mut remover = Self {
            settings: Vec::with_capacity(settings.len()),
        };
        for (setting, original) in settings {
            let optional = matches!(setting, WallpaperSetting::Gnome(GNOME_DARK));
            let result = setting.set(setting.cleared_value());
            remover.settings.push((setting, original));
            if optional {
                if let Err(error) = result {
                    log::warn!("Could not clear dark background: {error}");
                }
            } else {
                result?;
            }
        }
        log::info!("cleared wallpaper in {:?}", start.elapsed());
        Ok(remover)
    }

    pub fn support() -> bool {
        let desktop = env::var("XDG_CURRENT_DESKTOP").unwrap_or_default();
        (desktop.contains("GNOME") || matches!(desktop.as_str(), "Unity" | "Pantheon" | "XFCE"))
            && WallpaperSetting::for_desktop(&desktop).is_ok()
    }
}

impl Drop for WallPaperRemover {
    fn drop(&mut self) {
        for (setting, value) in &self.settings {
            allow_err!(setting.set(value));
        }
    }
}

fn output(command: &str, args: &[&str]) -> ResultType<String> {
    let output = Command::new(command).args(args).output()?;
    if !output.status.success() {
        bail!(
            "{command} exited with {}: {}",
            output.status,
            String::from_utf8_lossy(&output.stderr).trim()
        );
    }
    let mut text = String::from_utf8(output.stdout)?;
    if text.ends_with('\n') {
        text.pop();
    }
    Ok(text)
}

fn setting_string(value: &str) -> ResultType<String> {
    Ok(Variant::parse(Some(VariantTy::STRING), value)?.try_get::<String>()?)
}

fn gsettings_get(key: &str) -> ResultType<String> {
    setting_string(&output("gsettings", &["get", GNOME_SCHEMA, key])?)
}

fn gsettings_set(key: &str, value: &str) -> ResultType<()> {
    output(
        "gsettings",
        &["set", GNOME_SCHEMA, key, &value.to_variant().print(false)],
    )?;
    Ok(())
}

fn xfce_properties() -> ResultType<Vec<String>> {
    let result = output("xfconf-query", &["--channel", XFCE_CHANNEL, "--list"])?;
    let properties: Vec<_> = result
        .lines()
        .filter(|line| line.ends_with("last-image"))
        .map(str::to_owned)
        .collect();
    if properties.is_empty() {
        bail!("no XFCE desktop wallpaper settings found");
    }
    Ok(properties)
}
