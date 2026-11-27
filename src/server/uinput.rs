use crate::ipc::{self, new_listener, Connection, Data, DataKeyboard, DataMouse};
use enigo::{Key, KeyboardControllable, MouseButton, MouseControllable};
use hbb_common::{
    allow_err, bail, log,
    tokio::{self, runtime::Runtime},
    ResultType,
};

mod keyboard;
mod mouse;

static IPC_CONN_TIMEOUT: u64 = 1000;
static IPC_REQUEST_TIMEOUT: u64 = 1000;
static IPC_POSTFIX_KEYBOARD: &str = "_uinput_keyboard";
static IPC_POSTFIX_MOUSE: &str = "_uinput_mouse";
static IPC_POSTFIX_CONTROL: &str = "_uinput_control";

pub mod client {
    use super::*;

    pub struct UInputKeyboard {
        conn: Connection,
        rt: Runtime,
    }

    impl UInputKeyboard {
        pub async fn new() -> ResultType<Self> {
            let conn = ipc::connect(IPC_CONN_TIMEOUT, IPC_POSTFIX_KEYBOARD).await?;
            let rt = Runtime::new()?;
            Ok(Self { conn, rt })
        }

        fn send(&mut self, data: Data) -> ResultType<()> {
            self.rt.block_on(self.conn.send(&data))
        }

        fn send_get_key_state(&mut self, data: Data) -> ResultType<bool> {
            self.rt.block_on(self.conn.send(&data))?;

            match self
                .rt
                .block_on(self.conn.next_timeout(IPC_REQUEST_TIMEOUT))
            {
                Ok(Some(Data::KeyboardResponse(ipc::DataKeyboardResponse::GetKeyState(state)))) => {
                    Ok(state)
                }
                Ok(Some(resp)) => {
                    // FATAL error!!!
                    bail!(
                        "FATAL error, wait keyboard result other response: {:?}",
                        &resp
                    );
                }
                Ok(None) => {
                    // FATAL error!!!
                    // Maybe wait later
                    bail!("FATAL error, wait keyboard result, receive None",);
                }
                Err(e) => {
                    // FATAL error!!!
                    bail!(
                        "FATAL error, wait keyboard result timeout {}, {}",
                        &e,
                        IPC_REQUEST_TIMEOUT
                    );
                }
            }
        }
    }

    impl KeyboardControllable for UInputKeyboard {
        fn as_any(&self) -> &dyn std::any::Any {
            self
        }

        fn as_mut_any(&mut self) -> &mut dyn std::any::Any {
            self
        }

        fn get_key_state(&mut self, key: Key) -> bool {
            match self.send_get_key_state(Data::Keyboard(DataKeyboard::GetKeyState(key))) {
                Ok(state) => state,
                Err(e) => {
                    // unreachable!()
                    log::error!("Failed to get key state {}", &e);
                    false
                }
            }
        }

        fn key_sequence(&mut self, sequence: &str) {
            // Sequence events are normally handled in the --server process before reaching here.
            // Forward via IPC as a fallback — input_text_wayland can still handle ASCII chars
            // via keysym/uinput, though non-ASCII will be skipped (no clipboard in --service).
            log::debug!(
                "UInputKeyboard::key_sequence called (len={})",
                sequence.len()
            );
            allow_err!(self.send(Data::Keyboard(DataKeyboard::Sequence(sequence.to_string()))));
        }

        // TODO: handle error???
        fn key_down(&mut self, key: Key) -> enigo::ResultType {
            allow_err!(self.send(Data::Keyboard(DataKeyboard::KeyDown(key))));
            Ok(())
        }
        fn key_up(&mut self, key: Key) {
            allow_err!(self.send(Data::Keyboard(DataKeyboard::KeyUp(key))));
        }
        fn key_click(&mut self, key: Key) {
            allow_err!(self.send(Data::Keyboard(DataKeyboard::KeyClick(key))));
        }
    }

    pub struct UInputMouse {
        conn: Connection,
        rt: Runtime,
    }

    impl UInputMouse {
        pub async fn new() -> ResultType<Self> {
            let conn = ipc::connect(IPC_CONN_TIMEOUT, IPC_POSTFIX_MOUSE).await?;
            let rt = Runtime::new()?;
            Ok(Self { conn, rt })
        }

        fn send(&mut self, data: Data) -> ResultType<()> {
            self.rt.block_on(self.conn.send(&data))
        }

        pub fn send_refresh(&mut self) -> ResultType<()> {
            self.rt
                .block_on(self.conn.send(&Data::Mouse(DataMouse::Refresh)))?;
            // Wait for the service to confirm it recreated the device, so a
            // failed refresh is distinguishable from a good one.
            match self.rt.block_on(self.conn.next_timeout(IPC_REQUEST_TIMEOUT)) {
                Ok(Some(Data::Empty)) => Ok(()),
                Ok(Some(resp)) => bail!("unexpected uinput mouse refresh response: {:?}", &resp),
                Ok(None) => bail!("uinput mouse refresh failed, connection closed"),
                Err(e) => bail!("uinput mouse refresh timeout {}, {}", IPC_REQUEST_TIMEOUT, e),
            }
        }
    }

    impl MouseControllable for UInputMouse {
        fn as_any(&self) -> &dyn std::any::Any {
            self
        }

        fn as_mut_any(&mut self) -> &mut dyn std::any::Any {
            self
        }

        fn mouse_move_to(&mut self, x: i32, y: i32) {
            allow_err!(self.send(Data::Mouse(DataMouse::MoveTo(x, y))));
        }
        fn mouse_move_relative(&mut self, x: i32, y: i32) {
            allow_err!(self.send(Data::Mouse(DataMouse::MoveRelative(x, y))));
        }
        // TODO: handle error???
        fn mouse_down(&mut self, button: MouseButton) -> enigo::ResultType {
            allow_err!(self.send(Data::Mouse(DataMouse::Down(button))));
            Ok(())
        }
        fn mouse_up(&mut self, button: MouseButton) {
            allow_err!(self.send(Data::Mouse(DataMouse::Up(button))));
        }
        fn mouse_click(&mut self, button: MouseButton) {
            allow_err!(self.send(Data::Mouse(DataMouse::Click(button))));
        }
        fn mouse_scroll_x(&mut self, length: i32) {
            allow_err!(self.send(Data::Mouse(DataMouse::ScrollX(length))));
        }
        fn mouse_scroll_y(&mut self, length: i32) {
            allow_err!(self.send(Data::Mouse(DataMouse::ScrollY(length))));
        }
    }

    pub async fn set_resolution(minx: i32, maxx: i32, miny: i32, maxy: i32) -> ResultType<()> {
        let mut conn = ipc::connect(IPC_CONN_TIMEOUT, IPC_POSTFIX_CONTROL).await?;
        conn.send(&Data::Control(ipc::DataControl::Resolution {
            minx,
            maxx,
            miny,
            maxy,
        }))
        .await?;
        let _ = conn.next().await?;
        Ok(())
    }
}

pub mod service {
    use super::keyboard::{KeyboardDevice, key_event};
    use super::mouse::MouseDevice;
    use super::*;
    use hbb_common::lazy_static;
    use input_linux::{Key as LinuxKey, LedKind};
    #[cfg(target_os = "linux")]
    use tokio::net::UnixStream as RawIpcConnection;
    use scrap::wayland::{
        pipewire::RDP_SESSION_INFO, remote_desktop_portal::OrgFreedesktopPortalRemoteDesktop,
    };
    #[cfg(target_os = "linux")]
    use std::os::unix::io::AsRawFd;
    use std::{collections::HashMap, sync::Mutex};

    lazy_static::lazy_static! {
    static ref KEY_MAP: HashMap<enigo::Key, evdev::Key> = HashMap::from(
        [
            (enigo::Key::Alt, evdev::Key::KEY_LEFTALT),
            (enigo::Key::Backspace, evdev::Key::KEY_BACKSPACE),
            (enigo::Key::CapsLock, evdev::Key::KEY_CAPSLOCK),
            (enigo::Key::Control, evdev::Key::KEY_LEFTCTRL),
            (enigo::Key::Delete, evdev::Key::KEY_DELETE),
            (enigo::Key::DownArrow, evdev::Key::KEY_DOWN),
            (enigo::Key::End, evdev::Key::KEY_END),
            (enigo::Key::Escape, evdev::Key::KEY_ESC),
            (enigo::Key::F1, evdev::Key::KEY_F1),
            (enigo::Key::F10, evdev::Key::KEY_F10),
            (enigo::Key::F11, evdev::Key::KEY_F11),
            (enigo::Key::F12, evdev::Key::KEY_F12),
            (enigo::Key::F2, evdev::Key::KEY_F2),
            (enigo::Key::F3, evdev::Key::KEY_F3),
            (enigo::Key::F4, evdev::Key::KEY_F4),
            (enigo::Key::F5, evdev::Key::KEY_F5),
            (enigo::Key::F6, evdev::Key::KEY_F6),
            (enigo::Key::F7, evdev::Key::KEY_F7),
            (enigo::Key::F8, evdev::Key::KEY_F8),
            (enigo::Key::F9, evdev::Key::KEY_F9),
            (enigo::Key::Home, evdev::Key::KEY_HOME),
            (enigo::Key::LeftArrow, evdev::Key::KEY_LEFT),
            (enigo::Key::Meta, evdev::Key::KEY_LEFTMETA),
            (enigo::Key::Option, evdev::Key::KEY_OPTION),
            (enigo::Key::PageDown, evdev::Key::KEY_PAGEDOWN),
            (enigo::Key::PageUp, evdev::Key::KEY_PAGEUP),
            (enigo::Key::Return, evdev::Key::KEY_ENTER),
            (enigo::Key::RightArrow, evdev::Key::KEY_RIGHT),
            (enigo::Key::Shift, evdev::Key::KEY_LEFTSHIFT),
            (enigo::Key::Space, evdev::Key::KEY_SPACE),
            (enigo::Key::Tab, evdev::Key::KEY_TAB),
            (enigo::Key::UpArrow, evdev::Key::KEY_UP),
            (enigo::Key::Numpad0, evdev::Key::KEY_KP0),  // check if correct?
            (enigo::Key::Numpad1, evdev::Key::KEY_KP1),
            (enigo::Key::Numpad2, evdev::Key::KEY_KP2),
            (enigo::Key::Numpad3, evdev::Key::KEY_KP3),
            (enigo::Key::Numpad4, evdev::Key::KEY_KP4),
            (enigo::Key::Numpad5, evdev::Key::KEY_KP5),
            (enigo::Key::Numpad6, evdev::Key::KEY_KP6),
            (enigo::Key::Numpad7, evdev::Key::KEY_KP7),
            (enigo::Key::Numpad8, evdev::Key::KEY_KP8),
            (enigo::Key::Numpad9, evdev::Key::KEY_KP9),
            (enigo::Key::Cancel, evdev::Key::KEY_CANCEL),
            (enigo::Key::Clear, evdev::Key::KEY_CLEAR),
            (enigo::Key::Alt, evdev::Key::KEY_LEFTALT),
            (enigo::Key::Pause, evdev::Key::KEY_PAUSE),
            (enigo::Key::Kana, evdev::Key::KEY_KATAKANA),  // check if correct?
            (enigo::Key::Hangul, evdev::Key::KEY_HANGEUL),  // check if correct?
            // (enigo::Key::Junja, evdev::Key::KEY_JUNJA),     // map?
            // (enigo::Key::Final, evdev::Key::KEY_FINAL),     // map?
            (enigo::Key::Hanja, evdev::Key::KEY_HANJA),
            // (enigo::Key::Kanji, evdev::Key::KEY_KANJI),      // map?
            // (enigo::Key::Convert, evdev::Key::KEY_CONVERT),
            (enigo::Key::Select, evdev::Key::KEY_SELECT),
            (enigo::Key::Print, evdev::Key::KEY_PRINT),
            // (enigo::Key::Execute, evdev::Key::KEY_EXECUTE),
            (enigo::Key::Snapshot, evdev::Key::KEY_SYSRQ),
            (enigo::Key::Insert, evdev::Key::KEY_INSERT),
            (enigo::Key::Help, evdev::Key::KEY_HELP),
            (enigo::Key::Sleep, evdev::Key::KEY_SLEEP),
            // (enigo::Key::Separator, evdev::Key::KEY_SEPARATOR),
            (enigo::Key::Scroll, evdev::Key::KEY_SCROLLLOCK),
            (enigo::Key::NumLock, evdev::Key::KEY_NUMLOCK),
            (enigo::Key::RWin, evdev::Key::KEY_RIGHTMETA),
            (enigo::Key::Apps, evdev::Key::KEY_COMPOSE),    // it's a little strange that the key is mapped to KEY_COMPOSE, not KEY_MENU
            (enigo::Key::Multiply, evdev::Key::KEY_KPASTERISK),
            (enigo::Key::Add, evdev::Key::KEY_KPPLUS),
            (enigo::Key::Subtract, evdev::Key::KEY_KPMINUS),
            (enigo::Key::Decimal, evdev::Key::KEY_KPCOMMA),   // KEY_KPDOT and KEY_KPCOMMA are exchanged?
            (enigo::Key::Divide, evdev::Key::KEY_KPSLASH),
            (enigo::Key::Equals, evdev::Key::KEY_KPEQUAL),
            (enigo::Key::NumpadEnter, evdev::Key::KEY_KPENTER),
            (enigo::Key::RightAlt, evdev::Key::KEY_RIGHTALT),
            (enigo::Key::RightControl, evdev::Key::KEY_RIGHTCTRL),
            (enigo::Key::RightShift, evdev::Key::KEY_RIGHTSHIFT),
        ]);

        static ref KEY_MAP_LAYOUT: HashMap<char, (evdev::Key, bool)> = HashMap::from(
            [
                ('a', (evdev::Key::KEY_A, false)),
                ('b', (evdev::Key::KEY_B, false)),
                ('c', (evdev::Key::KEY_C, false)),
                ('d', (evdev::Key::KEY_D, false)),
                ('e', (evdev::Key::KEY_E, false)),
                ('f', (evdev::Key::KEY_F, false)),
                ('g', (evdev::Key::KEY_G, false)),
                ('h', (evdev::Key::KEY_H, false)),
                ('i', (evdev::Key::KEY_I, false)),
                ('j', (evdev::Key::KEY_J, false)),
                ('k', (evdev::Key::KEY_K, false)),
                ('l', (evdev::Key::KEY_L, false)),
                ('m', (evdev::Key::KEY_M, false)),
                ('n', (evdev::Key::KEY_N, false)),
                ('o', (evdev::Key::KEY_O, false)),
                ('p', (evdev::Key::KEY_P, false)),
                ('q', (evdev::Key::KEY_Q, false)),
                ('r', (evdev::Key::KEY_R, false)),
                ('s', (evdev::Key::KEY_S, false)),
                ('t', (evdev::Key::KEY_T, false)),
                ('u', (evdev::Key::KEY_U, false)),
                ('v', (evdev::Key::KEY_V, false)),
                ('w', (evdev::Key::KEY_W, false)),
                ('x', (evdev::Key::KEY_X, false)),
                ('y', (evdev::Key::KEY_Y, false)),
                ('z', (evdev::Key::KEY_Z, false)),
                ('0', (evdev::Key::KEY_0, false)),
                ('1', (evdev::Key::KEY_1, false)),
                ('2', (evdev::Key::KEY_2, false)),
                ('3', (evdev::Key::KEY_3, false)),
                ('4', (evdev::Key::KEY_4, false)),
                ('5', (evdev::Key::KEY_5, false)),
                ('6', (evdev::Key::KEY_6, false)),
                ('7', (evdev::Key::KEY_7, false)),
                ('8', (evdev::Key::KEY_8, false)),
                ('9', (evdev::Key::KEY_9, false)),
                ('`', (evdev::Key::KEY_GRAVE, false)),
                ('-', (evdev::Key::KEY_MINUS, false)),
                ('=', (evdev::Key::KEY_EQUAL, false)),
                ('[', (evdev::Key::KEY_LEFTBRACE, false)),
                (']', (evdev::Key::KEY_RIGHTBRACE, false)),
                ('\\', (evdev::Key::KEY_BACKSLASH, false)),
                (',', (evdev::Key::KEY_COMMA, false)),
                ('.', (evdev::Key::KEY_DOT, false)),
                ('/', (evdev::Key::KEY_SLASH, false)),
                (';', (evdev::Key::KEY_SEMICOLON, false)),
                ('\'', (evdev::Key::KEY_APOSTROPHE, false)),
                // Space is intentionally in both KEY_MAP_LAYOUT (char-to-evdev for text input)
                // and KEY_MAP (Key::Space for key events). Both maps serve different lookup paths.
                (' ', (evdev::Key::KEY_SPACE, false)),

                // Shift + key
                ('A', (evdev::Key::KEY_A, true)),
                ('B', (evdev::Key::KEY_B, true)),
                ('C', (evdev::Key::KEY_C, true)),
                ('D', (evdev::Key::KEY_D, true)),
                ('E', (evdev::Key::KEY_E, true)),
                ('F', (evdev::Key::KEY_F, true)),
                ('G', (evdev::Key::KEY_G, true)),
                ('H', (evdev::Key::KEY_H, true)),
                ('I', (evdev::Key::KEY_I, true)),
                ('J', (evdev::Key::KEY_J, true)),
                ('K', (evdev::Key::KEY_K, true)),
                ('L', (evdev::Key::KEY_L, true)),
                ('M', (evdev::Key::KEY_M, true)),
                ('N', (evdev::Key::KEY_N, true)),
                ('O', (evdev::Key::KEY_O, true)),
                ('P', (evdev::Key::KEY_P, true)),
                ('Q', (evdev::Key::KEY_Q, true)),
                ('R', (evdev::Key::KEY_R, true)),
                ('S', (evdev::Key::KEY_S, true)),
                ('T', (evdev::Key::KEY_T, true)),
                ('U', (evdev::Key::KEY_U, true)),
                ('V', (evdev::Key::KEY_V, true)),
                ('W', (evdev::Key::KEY_W, true)),
                ('X', (evdev::Key::KEY_X, true)),
                ('Y', (evdev::Key::KEY_Y, true)),
                ('Z', (evdev::Key::KEY_Z, true)),
                (')', (evdev::Key::KEY_0, true)),
                ('!', (evdev::Key::KEY_1, true)),
                ('@', (evdev::Key::KEY_2, true)),
                ('#', (evdev::Key::KEY_3, true)),
                ('$', (evdev::Key::KEY_4, true)),
                ('%', (evdev::Key::KEY_5, true)),
                ('^', (evdev::Key::KEY_6, true)),
                ('&', (evdev::Key::KEY_7, true)),
                ('*', (evdev::Key::KEY_8, true)),
                ('(', (evdev::Key::KEY_9, true)),
                ('~', (evdev::Key::KEY_GRAVE, true)),
                ('_', (evdev::Key::KEY_MINUS, true)),
                ('+', (evdev::Key::KEY_EQUAL, true)),
                ('{', (evdev::Key::KEY_LEFTBRACE, true)),
                ('}', (evdev::Key::KEY_RIGHTBRACE, true)),
                ('|', (evdev::Key::KEY_BACKSLASH, true)),
                ('<', (evdev::Key::KEY_COMMA, true)),
                ('>', (evdev::Key::KEY_DOT, true)),
                ('?', (evdev::Key::KEY_SLASH, true)),
                (':', (evdev::Key::KEY_SEMICOLON, true)),
                ('"', (evdev::Key::KEY_APOSTROPHE, true)),
            ]);

        // ((minx, maxx), (miny, maxy))
        static ref RESOLUTION: Mutex<((i32, i32), (i32, i32))> = Mutex::new(((0, 0), (0, 0)));
    }

    /// Input text on Wayland using layout-independent methods.
    /// ASCII chars (0x20-0x7E): Portal keysym or uinput fallback
    /// Non-ASCII chars: skipped — this runs in the --service (root) process where clipboard
    /// operations are unreliable (typically no user session environment).
    /// Non-ASCII input is normally handled by the --server process via input_text_via_clipboard_server.
    fn input_text_wayland(text: &str, keyboard: &KeyboardDevice) {
        let portal_info = {
            let session_info = RDP_SESSION_INFO.lock().unwrap();
            session_info
                .as_ref()
                .map(|info| (info.conn.clone(), info.session.clone()))
        };

        for c in text.chars() {
            let keysym = char_to_keysym(c);
            if can_input_via_keysym(c, keysym) {
                // Try Portal first — down+up on the same channel
                if let Some((ref conn, ref session)) = portal_info {
                    let portal = scrap::wayland::pipewire::get_portal(conn);
                    if portal
                        .notify_keyboard_keysym(session, HashMap::new(), keysym, 1)
                        .is_ok()
                    {
                        if let Err(e) =
                            portal.notify_keyboard_keysym(session, HashMap::new(), keysym, 0)
                        {
                            log::warn!(
                                "input_text_wayland: portal key-up failed for keysym {:#x}: {:?}",
                                keysym,
                                e
                            );
                        }
                        continue;
                    }
                }
                // Portal unavailable or failed, fallback to uinput (down+up together)
                let key = enigo::Key::Layout(c);
                if let Ok((evdev_key, is_shift)) = map_key(&key) {
                    let mut shift_pressed = false;
                    if is_shift {
                        let shift_down = key_event(evdev::Key::KEY_LEFTSHIFT.code(), 1);
                        if keyboard.emit(&[shift_down]).is_ok() {
                            shift_pressed = true;
                        } else {
                            log::warn!("input_text_wayland: failed to press Shift for '{}'", c);
                        }
                    }
                    let key_down = key_event(evdev_key.code(), 1);
                    let key_up = key_event(evdev_key.code(), 0);
                    allow_err!(keyboard.emit(&[key_down, key_up]));
                    if shift_pressed {
                        let shift_up = key_event(evdev::Key::KEY_LEFTSHIFT.code(), 0);
                        allow_err!(keyboard.emit(&[shift_up]));
                    }
                }
            } else {
                log::debug!("Skipping non-ASCII character in uinput service (no clipboard access)");
            }
        }
    }

    /// Send a single key down or up event for a Layout character.
    /// Used by KeyDown/KeyUp to maintain correct press/release semantics.
    /// `down`: true for key press, false for key release.
    fn input_char_wayland_key_event(chr: char, down: bool, keyboard: &KeyboardDevice) {
        let keysym = char_to_keysym(chr);
        let portal_state: u32 = if down { 1 } else { 0 };

        if can_input_via_keysym(chr, keysym) {
            let portal_info = {
                let session_info = RDP_SESSION_INFO.lock().unwrap();
                session_info
                    .as_ref()
                    .map(|info| (info.conn.clone(), info.session.clone()))
            };
            if let Some((ref conn, ref session)) = portal_info {
                let portal = scrap::wayland::pipewire::get_portal(conn);
                if portal
                    .notify_keyboard_keysym(session, HashMap::new(), keysym, portal_state)
                    .is_ok()
                {
                    return;
                }
            }
            // Portal unavailable or failed, fallback to uinput
            let key = enigo::Key::Layout(chr);
            if let Ok((evdev_key, is_shift)) = map_key(&key) {
                if down {
                    // Press: Shift↓ (if needed) → Key↓
                    if is_shift {
                        let shift_down = key_event(evdev::Key::KEY_LEFTSHIFT.code(), 1);
                        if let Err(e) = keyboard.emit(&[shift_down]) {
                            log::warn!("input_char_wayland_key_event: failed to press Shift for '{}': {:?}", chr, e);
                        }
                    }
                    let key_down = key_event(evdev_key.code(), 1);
                    allow_err!(keyboard.emit(&[key_down]));
                } else {
                    // Release: Key↑ → Shift↑ (if needed)
                    let key_up = key_event(evdev_key.code(), 0);
                    allow_err!(keyboard.emit(&[key_up]));
                    if is_shift {
                        let shift_up = key_event(evdev::Key::KEY_LEFTSHIFT.code(), 0);
                        if let Err(e) = keyboard.emit(&[shift_up]) {
                            log::warn!("input_char_wayland_key_event: failed to release Shift for '{}': {:?}", chr, e);
                        }
                    }
                }
            }
        } else {
            // Non-ASCII: no reliable down/up semantics available.
            // Clipboard paste is atomic and handled elsewhere.
            log::debug!(
                "Skipping non-ASCII character key {} in uinput service",
                if down { "down" } else { "up" }
            );
        }
    }

    /// Check if character can be input via keysym (ASCII printable with valid keysym).
    #[inline]
    pub(crate) fn can_input_via_keysym(c: char, keysym: i32) -> bool {
        // ASCII printable: 0x20 (space) to 0x7E (tilde)
        (c as u32 >= 0x20 && c as u32 <= 0x7E) && keysym != 0
    }

    /// Convert a Unicode character to X11 keysym.
    pub(crate) fn char_to_keysym(c: char) -> i32 {
        let codepoint = c as u32;
        if codepoint == 0 {
            // Null character has no keysym
            0
        } else if (0x20..=0x7E).contains(&codepoint) {
            // ASCII printable (0x20-0x7E): keysym == Unicode codepoint
            codepoint as i32
        } else if (0xA0..=0xFF).contains(&codepoint) {
            // Latin-1 supplement (0xA0-0xFF): keysym == Unicode codepoint (per X11 keysym spec)
            codepoint as i32
        } else {
            // Everything else (control chars 0x01-0x1F, DEL 0x7F, and all other non-ASCII Unicode):
            // keysym = 0x01000000 | codepoint (X11 Unicode keysym encoding)
            (0x0100_0000 | codepoint) as i32
        }
    }

    pub fn map_key(key: &enigo::Key) -> ResultType<(evdev::Key, bool)> {
        if let Some(k) = KEY_MAP.get(&key) {
            log::trace!("mapkey matched in KEY_MAP, evdev={:?}", &k);
            return Ok((k.clone(), false));
        } else {
            match key {
                enigo::Key::Layout(c) => {
                    if let Some((k, is_shift)) = KEY_MAP_LAYOUT.get(&c) {
                        log::trace!("mapkey Layout matched, evdev={:?}", k);
                        return Ok((k.clone(), is_shift.clone()));
                    }
                }
                // enigo::Key::Raw(c) => {
                //     let k = evdev::Key::new(c);
                //     if !format!("{:?}", &k).contains("unknown key") {
                //         return Ok(k.clone());
                //     }
                // }
                _ => {}
            }
        }
        bail!("Failed to map key {:?}", &key);
    }

    async fn ipc_send_data(stream: &mut Connection, data: &Data) {
        allow_err!(stream.send(data).await);
    }

    async fn handle_keyboard(
        stream: &mut Connection,
        keyboard: &KeyboardDevice,
        data: &DataKeyboard,
    ) {
        let data_desc = match data {
            DataKeyboard::Sequence(seq) => format!("Sequence(len={})", seq.len()),
            DataKeyboard::KeyDown(Key::Layout(_))
            | DataKeyboard::KeyUp(Key::Layout(_))
            | DataKeyboard::KeyClick(Key::Layout(_)) => "Layout(<redacted>)".to_string(),
            _ => format!("{:?}", data),
        };
        log::trace!("handle_keyboard received: {}", data_desc);
        match data {
            DataKeyboard::Sequence(seq) => {
                // Normally handled by --server process (input_text_via_clipboard_server).
                // Fallback: input_text_wayland handles ASCII via keysym/uinput;
                // non-ASCII will be skipped (no clipboard access in --service process).
                if !seq.is_empty() {
                    input_text_wayland(seq, keyboard);
                }
            }
            DataKeyboard::KeyDown(enigo::Key::Raw(code)) => {
                if *code < 8 {
                    log::error!(
                        "Invalid Raw keycode {} (must be >= 8 due to XKB offset), skipping",
                        code
                    );
                } else {
                    let down_event = key_event(*code - 8, 1);
                    allow_err!(keyboard.emit(&[down_event]));
                }
            }
            DataKeyboard::KeyUp(enigo::Key::Raw(code)) => {
                if *code < 8 {
                    log::error!(
                        "Invalid Raw keycode {} (must be >= 8 due to XKB offset), skipping",
                        code
                    );
                } else {
                    let up_event = key_event(*code - 8, 0);
                    allow_err!(keyboard.emit(&[up_event]));
                }
            }
            DataKeyboard::KeyDown(key) => {
                if let Key::Layout(chr) = key {
                    input_char_wayland_key_event(*chr, true, keyboard);
                } else {
                    if let Ok((k, _is_shift)) = map_key(key) {
                        let down_event = key_event(k.code(), 1);
                        allow_err!(keyboard.emit(&[down_event]));
                    }
                }
            }
            DataKeyboard::KeyUp(key) => {
                if let Key::Layout(chr) = key {
                    input_char_wayland_key_event(*chr, false, keyboard);
                } else {
                    if let Ok((k, _)) = map_key(key) {
                        let up_event = key_event(k.code(), 0);
                        allow_err!(keyboard.emit(&[up_event]));
                    }
                }
            }
            DataKeyboard::KeyClick(key) => {
                if let Key::Layout(chr) = key {
                    input_text_wayland(&chr.to_string(), keyboard);
                } else {
                    if let Ok((k, _is_shift)) = map_key(key) {
                        let down_event = key_event(k.code(), 1);
                        let up_event = key_event(k.code(), 0);
                        allow_err!(keyboard.emit(&[down_event, up_event]));
                    }
                }
            }
            DataKeyboard::GetKeyState(key) => {
                let key_state = match key {
                    Key::CapsLock => keyboard.led_is_on(LedKind::CapsLock).unwrap_or(false),
                    Key::NumLock => keyboard.led_is_on(LedKind::NumLock).unwrap_or(false),
                    key => keyboard.pressed_keys().is_ok_and(|keys| match key {
                        Key::Shift => keys.get(LinuxKey::LeftShift) || keys.get(LinuxKey::RightShift),
                        Key::Control => keys.get(LinuxKey::LeftCtrl) || keys.get(LinuxKey::RightCtrl),
                        Key::Alt => keys.get(LinuxKey::LeftAlt) || keys.get(LinuxKey::RightAlt),
                        Key::Meta => keys.get(LinuxKey::LeftMeta) || keys.get(LinuxKey::RightMeta),
                        _ => false,
                    }),
                };
                ipc_send_data(
                    stream,
                    &Data::KeyboardResponse(ipc::DataKeyboardResponse::GetKeyState(key_state)),
                )
                .await;
            }
        }
    }

    fn handle_mouse(mouse: &MouseDevice, data: &DataMouse) {
        log::trace!("handle_mouse {:?}", &data);
        match data {
            DataMouse::MoveTo(x, y) => {
                allow_err!(mouse.move_to(*x, *y))
            }
            DataMouse::MoveRelative(x, y) => {
                allow_err!(mouse.move_relative(*x, *y))
            }
            DataMouse::Down(button) | DataMouse::Up(button) | DataMouse::Click(button) => {
                let btn = match button {
                    MouseButton::Left => LinuxKey::ButtonLeft,
                    MouseButton::Middle => LinuxKey::ButtonMiddle,
                    MouseButton::Right => LinuxKey::ButtonRight,
                    _ => return,
                };
                let result = match data {
                    DataMouse::Click(_) => mouse.button(btn, true).and_then(|_| mouse.button(btn, false)),
                    _ => mouse.button(btn, matches!(data, DataMouse::Down(_))),
                };
                allow_err!(result)
            }
            DataMouse::ScrollX(_length) => {
                // TODO: not supported for now
            }
            DataMouse::ScrollY(length) => {
                allow_err!(mouse.scroll_vertical(*length))
            }
            DataMouse::Refresh => {
                // unreachable!()
            }
        }
    }

    fn spawn_keyboard_handler(mut stream: Connection) {
        log::debug!("spawn_keyboard_handler: new keyboard handler connection");
        tokio::spawn(async move {
            let keyboard = match KeyboardDevice::new().await {
                Ok(keyboard) => {
                    log::debug!("UInput keyboard device created successfully");
                    keyboard
                }
                Err(e) => {
                    log::error!("Failed to create keyboard {}", e);
                    return;
                }
            };
            loop {
                tokio::select! {
                    res = stream.next() => {
                        match res {
                            Err(err) => {
                                log::info!("UInput keyboard ipc connection closed: {}", err);
                                break;
                            }
                            Ok(Some(data)) => {
                                match data {
                                    Data::Keyboard(data) => {
                                        handle_keyboard(&mut stream, &keyboard, &data).await;
                                    }
                                    _ => {
                                        log::warn!("Unexpected data type in keyboard handler");
                                    }
                                }
                            }
                            _ => {}
                        }
                    }
                }
            }
        });
    }

    fn spawn_mouse_handler(mut stream: ipc::Connection) {
        let resolution = RESOLUTION.lock().unwrap();
        if resolution.0 .0 == resolution.0 .1 || resolution.1 .0 == resolution.1 .1 {
            return;
        }
        let rng_x = resolution.0.clone();
        let rng_y = resolution.1.clone();
        tokio::spawn(async move {
            log::info!(
                "Create uinput mouse with rng_x: ({}, {}), rng_y: ({}, {})",
                rng_x.0,
                rng_x.1,
                rng_y.0,
                rng_y.1
            );
            let mut mouse = match MouseDevice::new(rng_x, rng_y).await {
                Ok(mouse) => mouse,
                Err(e) => {
                    log::error!("Failed to create mouse, {}", e);
                    return;
                }
            };
            loop {
                tokio::select! {
                    res = stream.next() => {
                        match res {
                            Err(err) => {
                                log::info!("UInput mouse ipc connection closed: {}", err);
                                break;
                            }
                            Ok(Some(data)) => {
                                match data {
                                    Data::Mouse(data) => {
                                        if let DataMouse::Refresh = data {
                                            let (rng_x, rng_y) = {
                                                let resolution = RESOLUTION.lock().unwrap();
                                                (resolution.0.clone(), resolution.1.clone())
                                            };
                                            log::info!(
                                                "Refresh uinput mouse with rng_x: ({}, {}), rng_y: ({}, {})",
                                                rng_x.0,
                                                rng_x.1,
                                                rng_y.0,
                                                rng_y.1
                                            );
                                            match MouseDevice::new(rng_x, rng_y).await {
                                                Ok(m) => {
                                                    mouse = m;
                                                    // Ack: device adopted the new range.
                                                    allow_err!(stream.send(&Data::Empty).await);
                                                }
                                                Err(e) => {
                                                    // Keep the current device; withhold the ack
                                                    // so the client times out and retries.
                                                    log::error!(
                                                        "Failed to recreate uinput mouse, keeping current: {}",
                                                        e
                                                    );
                                                }
                                            }
                                        } else {
                                            handle_mouse(&mouse, &data);
                                        }
                                    }
                                    _ => {
                                    }
                                }
                            }
                            _ => {}
                        }
                    }
                }
            }
        });
    }

    fn spawn_controller_handler(mut stream: ipc::Connection) {
        tokio::spawn(async move {
            loop {
                tokio::select! {
                    res = stream.next() => {
                        match res {
                            Err(_err) => {
                                // log::info!("UInput controller ipc connection closed: {}", err);
                                break;
                            }
                            Ok(Some(data)) => {
                                match data {
                                    Data::Control(data) => match data {
                                        ipc::DataControl::Resolution{
                                            minx,
                                            maxx,
                                            miny,
                                            maxy,
                                        } => {
                                            *RESOLUTION.lock().unwrap() = ((minx, maxx), (miny, maxy));
                                            allow_err!(stream.send(&Data::Empty).await);
                                        }
                                    }
                                    _ => {
                                    }
                                }
                            }
                            _ => {}
                        }
                    }
                }
            }
        });
    }

    #[cfg(target_os = "linux")]
    fn authorize_uinput_peer(postfix: &str, stream: &RawIpcConnection) -> bool {
        if !hbb_common::config::is_service_ipc_postfix(postfix) {
            return true;
        }
        let peer_uid = ipc::peer_uid_from_fd(stream.as_raw_fd());
        let active_uid = crate::platform::linux::get_active_userid_fresh()
            .trim()
            .parse::<u32>()
            .ok();
        let authorized =
            peer_uid.is_some_and(|uid| ipc::is_allowed_service_peer_uid(uid, active_uid));
        if !authorized {
            crate::ipc::log_rejected_uinput_connection(postfix, peer_uid, active_uid);
            return false;
        }
        if let Err(err) =
            ipc::ensure_peer_executable_matches_current_by_fd(stream.as_raw_fd(), postfix)
        {
            log::warn!(
                "Rejected connection on protected uinput ipc channel due to executable mismatch: postfix={}, err={}",
                postfix,
                err
            );
            return false;
        }
        true
    }

    /// Start uinput service.
    async fn start_service<F: FnOnce(ipc::Connection) + Copy>(postfix: &str, handler: F) {
        match new_listener(postfix).await {
            Ok(mut incoming) => {
                while let Some(result) = incoming.next().await {
                    match result {
                        Ok(stream) => {
                            #[cfg(target_os = "linux")]
                            if !authorize_uinput_peer(postfix, &stream) {
                                continue;
                            }
                            log::debug!("Got new connection of uinput ipc {}", postfix);
                            handler(Connection::new(stream));
                        }
                        Err(err) => {
                            log::error!("Couldn't get uinput mouse client: {:?}", err);
                        }
                    }
                }
            }
            Err(err) => {
                log::error!("Failed to start uinput mouse ipc service: {}", err);
            }
        }
    }

    /// Start uinput keyboard service.
    #[tokio::main(flavor = "current_thread")]
    pub async fn start_service_keyboard() {
        log::info!("start uinput keyboard service");
        start_service(IPC_POSTFIX_KEYBOARD, spawn_keyboard_handler).await;
    }

    /// Start uinput mouse service.
    #[tokio::main(flavor = "current_thread")]
    pub async fn start_service_mouse() {
        log::info!("start uinput mouse service");
        start_service(IPC_POSTFIX_MOUSE, spawn_mouse_handler).await;
    }

    /// Start uinput mouse service.
    #[tokio::main(flavor = "current_thread")]
    pub async fn start_service_control() {
        log::info!("start uinput control service");
        start_service(IPC_POSTFIX_CONTROL, spawn_controller_handler).await;
    }

    pub fn stop_service_keyboard() {
        log::info!("stop uinput keyboard service");
    }
    pub fn stop_service_mouse() {
        log::info!("stop uinput mouse service");
    }
    pub fn stop_service_control() {
        log::info!("stop uinput control service");
    }
}
