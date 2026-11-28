// The logind calls and restart fallback order follow keepawake and system_shutdown.
// Their MIT notices are in flutter/assets/licenses/native-dependency-notices.txt.
use dbus::{
    arg::{AppendAll, OwnedFd},
    blocking::Connection,
};
use std::{
    fs::File,
    io::{self, Write},
    process::Command,
    time::Duration,
};

// libdbus uses INT_MAX for DBUS_TIMEOUT_INFINITE. A desktop restart dialog can
// hold the reply until the user answers, so a timeout could skip the dialog.
const DBUS_TIMEOUT: Duration = Duration::from_millis(i32::MAX as u64);

pub(super) struct LogindInhibit {
    _idle: Option<OwnedFd>,
    _sleep: Option<OwnedFd>,
    _connection: Connection,
}

impl LogindInhibit {
    pub(super) fn new(idle: bool, sleep: bool) -> Result<Self, dbus::Error> {
        let connection = Connection::new_system()?;
        let proxy = connection.with_proxy(
            "org.freedesktop.login1",
            "/org/freedesktop/login1",
            DBUS_TIMEOUT,
        );
        let inhibit = |what: &str| -> Result<OwnedFd, dbus::Error> {
            let (fd,) = proxy.method_call(
                "org.freedesktop.login1.Manager",
                "Inhibit",
                (what, "keepawake-rs", "User requested", "block"),
            )?;
            Ok(fd)
        };
        let idle = idle.then(|| inhibit("idle")).transpose()?;
        let sleep = sleep.then(|| inhibit("sleep")).transpose()?;
        Ok(Self {
            _idle: idle,
            _sleep: sleep,
            _connection: connection,
        })
    }
}

pub(crate) fn force_reboot() -> io::Result<()> {
    File::create("/proc/sys/kernel/sysrq")?.write_all(b"128")?;
    File::create("/proc/sysrq-trigger")?.write_all(b"b")
}

fn request_reboot(
    connection: &Connection,
    service: &str,
    path: &str,
    interface: &str,
    method: &str,
    args: impl AppendAll,
) -> bool {
    let bus = connection.with_proxy(
        "org.freedesktop.DBus",
        "/org/freedesktop/DBus",
        DBUS_TIMEOUT,
    );
    let owner: Result<(bool,), _> =
        bus.method_call("org.freedesktop.DBus", "NameHasOwner", (service,));
    if !matches!(owner, Ok((true,))) {
        return false;
    }

    let target = connection.with_proxy(service, path, DBUS_TIMEOUT);
    // GNOME reports a dismissed confirmation as G_IO_ERROR_CANCELLED.
    match target.method_call::<(), _, _, _>(interface, method, args) {
        Ok(()) => true,
        Err(error) => error.name().is_some_and(|name| {
            name.contains("org.gtk.GDBus.UnmappedGError.Quark") && name.contains(".Code19")
        }),
    }
}

pub(crate) fn reboot() -> io::Result<()> {
    if let Ok(session) = Connection::new_session() {
        // Check active session managers before services that can reboot directly.
        let requests = [
            (
                "org.gnome.SessionManager",
                "/org/gnome/SessionManager",
                "org.gnome.SessionManager",
                "Reboot",
            ),
            (
                "org.kde.ksmserver",
                "/KSMServer",
                "org.kde.KSMServerInterface",
                "logout",
            ),
            (
                "org.xfce.SessionManager",
                "/org/xfce/SessionManager",
                "org.xfce.SessionManager",
                "Restart",
            ),
            (
                "org.freedesktop.login1",
                "/org/freedesktop/login1",
                "org.freedesktop.login1.Manager",
                "Reboot",
            ),
            (
                "org.freedesktop.PowerManagement",
                "/org/freedesktop/PowerManagement",
                "org.freedesktop.PowerManagement",
                "Reboot",
            ),
            (
                "org.freedesktop.SessionManagement",
                "/org/freedesktop/SessionManagement",
                "org.freedesktop.SessionManagement",
                "Reboot",
            ),
            (
                "org.freedesktop.ConsoleKit",
                "/org/freedesktop/ConsoleKit/Manager",
                "org.freedesktop.ConsoleKit.Manager",
                "Restart",
            ),
            (
                "org.freedesktop.Hal",
                "/org/freedesktop/Hal/devices/computer",
                "org.freedesktop.Hal.Device.SystemPowerManagement",
                "Reboot",
            ),
            (
                "org.freedesktop.systemd1",
                "/org/freedesktop/systemd1",
                "org.freedesktop.systemd1.Manager",
                "Reboot",
            ),
        ];
        for (service, path, interface, method) in requests {
            let handled = match service {
                "org.kde.ksmserver" => {
                    request_reboot(&session, service, path, interface, method, (-1, 1, 2))
                }
                "org.xfce.SessionManager" | "org.freedesktop.login1" => {
                    request_reboot(&session, service, path, interface, method, (true,))
                }
                _ => request_reboot(&session, service, path, interface, method, ()),
            };
            if handled {
                return Ok(());
            }
        }
    }

    let output = Command::new("shutdown").args(["-r", "now"]).output()?;
    if output.status.success() && output.stderr.is_empty() {
        return Ok(());
    }
    Err(io::Error::other(
        String::from_utf8_lossy(&output.stderr).into_owned(),
    ))
}
