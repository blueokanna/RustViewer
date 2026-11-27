use hbb_common::tokio::time::sleep;
use input_linux::{
    AbsoluteAxis, AbsoluteInfo, AbsoluteInfoSetup, EventKind, InputEvent, InputId, Key,
    RelativeAxis, UInputHandle, sys,
};
use nix::libc::O_NONBLOCK;
use std::{fs::File, io, os::unix::fs::OpenOptionsExt, thread, time::Duration};

pub(super) struct MouseDevice(UInputHandle<File>);

impl MouseDevice {
    pub(super) async fn new(x: (i32, i32), y: (i32, i32)) -> io::Result<Self> {
        let device = UInputHandle::new(
            File::options()
                .write(true)
                .custom_flags(O_NONBLOCK)
                .open("/dev/uinput")?,
        );
        device.set_evbit(EventKind::Key)?;
        for button in [Key::ButtonLeft, Key::ButtonMiddle, Key::ButtonRight] {
            device.set_keybit(button)?;
        }

        device.set_evbit(EventKind::Relative)?;
        for axis in [
            RelativeAxis::X,
            RelativeAxis::Y,
            RelativeAxis::Wheel,
            RelativeAxis::HorizontalWheel,
        ] {
            device.set_relbit(axis)?;
        }

        device.set_evbit(EventKind::Absolute)?;
        let axes =
            [(AbsoluteAxis::X, x), (AbsoluteAxis::Y, y)].map(|(axis, (minimum, maximum))| {
                AbsoluteInfoSetup {
                    axis,
                    info: AbsoluteInfo {
                        minimum,
                        maximum,
                        ..Default::default()
                    },
                }
            });
        for axis in &axes {
            device.set_absbit(axis.axis)?;
        }
        device.create(
            &InputId {
                bustype: sys::BUS_USB,
                vendor: 0x2222,
                product: 0x3333,
                version: 0,
            },
            b"RustViewer UInput Mouse",
            0,
            &axes,
        )?;

        // Give the compositor time to discover the device before delivering events.
        sleep(Duration::from_millis(300)).await;
        Ok(Self(device))
    }

    pub(super) fn move_to(&self, x: i32, y: i32) -> io::Result<()> {
        self.emit(
            EventKind::Absolute,
            &[(AbsoluteAxis::X as u16, x), (AbsoluteAxis::Y as u16, y)],
        )
    }

    pub(super) fn move_relative(&self, x: i32, y: i32) -> io::Result<()> {
        // Preserve the Wayland uinput sensitivity used by the existing service.
        let scale = |value: i32| (value as f32 / 2.).ceil() as i32;
        self.emit(
            EventKind::Relative,
            &[
                (RelativeAxis::X as u16, scale(x)),
                (RelativeAxis::Y as u16, scale(y)),
            ],
        )
    }

    pub(super) fn button(&self, button: Key, pressed: bool) -> io::Result<()> {
        self.emit(EventKind::Key, &[(button as u16, i32::from(pressed))])
    }

    pub(super) fn scroll_vertical(&self, delta: i32) -> io::Result<()> {
        let Some(steps) = delta.checked_abs() else {
            return Err(io::ErrorKind::InvalidInput.into());
        };
        for _ in 0..steps {
            self.emit(
                EventKind::Relative,
                &[(RelativeAxis::Wheel as u16, -delta.signum())],
            )?;
        }
        Ok(())
    }

    fn emit(&self, kind: EventKind, values: &[(u16, i32)]) -> io::Result<()> {
        // Mouse frames contain at most two data events followed by SYN_REPORT.
        let mut events = [sys::input_event::from(InputEvent::zeroed()); 3];
        for (event, &(code, value)) in events.iter_mut().zip(values) {
            *event = InputEvent {
                kind,
                code,
                value,
                ..InputEvent::zeroed()
            }
            .into();
        }
        let mut pending = &events[..=values.len()];
        while !pending.is_empty() {
            match self.0.write(pending) {
                Ok(0) => return Err(io::ErrorKind::WriteZero.into()),
                Ok(written) => pending = &pending[written..],
                Err(error) if error.kind() == io::ErrorKind::Interrupted => continue,
                Err(error) => return Err(error),
            }
        }
        thread::sleep(Duration::from_millis(1));
        Ok(())
    }
}
