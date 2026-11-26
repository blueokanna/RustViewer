use hbb_common::{bail, ResultType};
use std::process::Command;

/// Firstly run the specified app, then alert a dialog. Return the clicked button value.
///
/// # Arguments
///
/// * `app` - The app to execute the script.
/// * `alert_type` - Alert type. . informational, warning, critical
/// * `title` - The alert title.
/// * `message` - The alert message.
/// * `buttons` - The buttons to show.
pub fn alert(
    app: String,
    alert_type: String,
    title: String,
    message: String,
    buttons: Vec<String>,
) -> ResultType<String> {
    const SCRIPT: &str = r#"function run(argv) {
        var p = JSON.parse(argv[0]);
        var app = Application(p[0]);
        app.includeStandardAdditions = true;
        var result = app.displayAlert(p[1], {message: p[2], as: p[3], buttons: p[4]});
        return JSON.stringify(result.buttonReturned);
    }"#;
    let params = nextjson::to_string(&(app, title, message, alert_type, buttons))
        .map_err(|err| anyhow::anyhow!("Encoding alert arguments: {err}"))?;
    let result = Command::new("/usr/bin/osascript")
        .args(["-l", "JavaScript", "-e", SCRIPT, &params])
        .output()?;
    if !result.status.success() {
        bail!("osascript failed ({}): {}", result.status, String::from_utf8_lossy(&result.stderr));
    }
    nextjson::from_slice(&result.stdout)
        .map_err(|err| anyhow::anyhow!("Reading alert button: {err}"))
}
