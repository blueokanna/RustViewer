use evdev::Key;
use hbb_common::tokio::time::sleep;
use input_linux::{
    Bitmask, EvdevHandle, EventKind, InputEvent, InputId, Key as LinuxKey, LedKind, MiscKind,
    UInputHandle, sys,
};
use nix::libc::O_NONBLOCK;
use std::{fs::File, io, os::unix::fs::OpenOptionsExt, time::Duration};

pub(super) struct KeyboardDevice {
    device: UInputHandle<File>,
    state: EvdevHandle<File>,
}

impl KeyboardDevice {
    pub(super) async fn new() -> io::Result<Self> {
        let device = UInputHandle::new(
            File::options()
                .write(true)
                .custom_flags(O_NONBLOCK)
                .open("/dev/uinput")?,
        );
        device.set_evbit(EventKind::Key)?;
        for code in Key::KEY_ESC.code()..=Key::BTN_TRIGGER_HAPPY40.code() {
            if !format!("{:?}", Key::new(code)).starts_with("unknown key:") {
                device.set_keybit(input_linux::Key::from_code(code).map_err(io::Error::other)?)?;
            }
        }

        device.set_evbit(EventKind::Led)?;
        for led in [LedKind::NumLock, LedKind::CapsLock, LedKind::ScrollLock] {
            device.set_ledbit(led)?;
        }
        device.set_evbit(EventKind::Misc)?;
        device.set_mscbit(MiscKind::Scancode)?;
        device.create(
            &InputId {
                bustype: sys::BUS_USB,
                vendor: 0x1234,
                product: 0x5678,
                version: 0x111,
            },
            b"RustViewer UInput Keyboard",
            0,
            &[],
        )?;

        // The input event node may appear shortly after the kernel creates the device.
        let open_event_node = || {
            File::options()
                .read(true)
                .custom_flags(O_NONBLOCK)
                .open(device.evdev_path()?)
                .map(EvdevHandle::new)
        };
        let mut state = open_event_node();
        for _ in 0..15 {
            if !matches!(&state, Err(error) if error.kind() == io::ErrorKind::NotFound) {
                break;
            }
            sleep(Duration::from_millis(20)).await;
            state = open_event_node();
        }
        Ok(Self {
            device,
            state: state?,
        })
    }

    pub(super) fn emit<const N: usize>(&self, events: &[InputEvent; N]) -> io::Result<()> {
        self.write(&events.map(sys::input_event::from))?;
        self.write(&[InputEvent::zeroed().into()])
    }

    pub(super) fn pressed_keys(&self) -> io::Result<Bitmask<LinuxKey>> {
        let mut keys = LinuxKey::bitmask();
        self.state.key_state(&mut keys)?;
        Ok(keys)
    }

    pub(super) fn led_is_on(&self, led: LedKind) -> io::Result<bool> {
        let mut leds = LedKind::bitmask();
        self.state.led_state(&mut leds)?;
        Ok(leds.get(led))
    }

    fn write(&self, events: &[sys::input_event]) -> io::Result<()> {
        let mut pending = events;
        while !pending.is_empty() {
            match self.device.write(pending) {
                Ok(0) => return Err(io::ErrorKind::WriteZero.into()),
                Ok(written) => pending = &pending[written..],
                Err(error) if error.kind() == io::ErrorKind::Interrupted => continue,
                Err(error) => return Err(error),
            }
        }
        Ok(())
    }
}

pub(super) fn key_event(code: u16, value: i32) -> InputEvent {
    InputEvent {
        kind: EventKind::Key,
        code,
        value,
        ..InputEvent::zeroed()
    }
}
