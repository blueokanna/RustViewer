use clipboard_master::{CallbackResult, ClipboardHandler};
use std::{env, io, sync::mpsc};
use wl_clipboard_rs::{paste::Seat, watch};
use x11rb::{
    connection::Connection,
    protocol::{
        Event,
        xfixes::{ConnectionExt as _, SelectionEventMask},
        xproto::ConnectionExt as _,
    },
    rust_connection::RustConnection,
};

enum Backend {
    Wayland(watch::Watcher),
    X11 {
        connection: RustConnection,
        stop_tx: mpsc::Sender<()>,
        stop_rx: mpsc::Receiver<()>,
    },
}

pub(super) enum Shutdown {
    Wayland(watch::CancelHandle),
    X11(mpsc::Sender<()>),
}

impl Shutdown {
    pub(super) fn signal(self) {
        drop(self);
    }
}

impl Drop for Shutdown {
    fn drop(&mut self) {
        match self {
            Self::Wayland(handle) => handle.cancel(),
            Self::X11(sender) => {
                let _ = sender.send(());
            }
        }
    }
}

pub(super) struct Master<H> {
    handler: H,
    backend: Backend,
}

impl<H: ClipboardHandler> Master<H> {
    pub(super) fn new(handler: H) -> io::Result<Self> {
        let backend = if env::var_os("WAYLAND_DISPLAY").is_some() {
            match watch::Watcher::new(watch::ClipboardType::Regular, Seat::Unspecified) {
                Ok(watcher) => Backend::Wayland(watcher),
                Err(error) => {
                    hbb_common::log::debug!("Wayland clipboard listener unavailable: {error}");
                    connect_x11()?
                }
            }
        } else {
            connect_x11()?
        };
        Ok(Self { handler, backend })
    }

    pub(super) fn shutdown_channel(&self) -> Shutdown {
        match &self.backend {
            Backend::Wayland(watcher) => Shutdown::Wayland(watcher.cancel_handle()),
            Backend::X11 { stop_tx, .. } => Shutdown::X11(stop_tx.clone()),
        }
    }

    pub(super) fn run(&mut self) -> io::Result<()> {
        loop {
            let event = match &mut self.backend {
                Backend::Wayland(watcher) => watcher
                    .next_event()
                    .map(|event| event.is_some())
                    .map_err(io::Error::other),
                Backend::X11 {
                    connection,
                    stop_rx,
                    ..
                } => {
                    if stop_rx.try_recv().is_ok() {
                        return Ok(());
                    }
                    match connection.poll_for_event() {
                        Ok(Some(Event::XfixesSelectionNotify(_))) => Ok(true),
                        Ok(Some(_)) => continue,
                        Ok(None) => match stop_rx.recv_timeout(self.handler.sleep_interval()) {
                            Err(mpsc::RecvTimeoutError::Timeout) => continue,
                            _ => return Ok(()),
                        },
                        Err(error) => Err(io::Error::other(error)),
                    }
                }
            };

            let callback = match event {
                Ok(true) => self.handler.on_clipboard_change(),
                Ok(false) => return Ok(()),
                Err(error) => {
                    return match self
                        .handler
                        .on_clipboard_error(io::Error::new(error.kind(), error.to_string()))
                    {
                        CallbackResult::Next => Err(error),
                        CallbackResult::Stop => Ok(()),
                        CallbackResult::StopWithError(error) => Err(error),
                    };
                }
            };
            match callback {
                CallbackResult::Next => continue,
                CallbackResult::Stop => return Ok(()),
                CallbackResult::StopWithError(error) => return Err(error),
            }
        }
    }
}

fn connect_x11() -> io::Result<Backend> {
    let (connection, screen) = x11rb::connect(None).map_err(io::Error::other)?;
    let root = connection.setup().roots[screen].root;
    let clipboard = connection
        .intern_atom(false, b"CLIPBOARD")
        .map_err(io::Error::other)?
        .reply()
        .map_err(io::Error::other)?
        .atom;
    connection
        .xfixes_query_version(5, 0)
        .map_err(io::Error::other)?
        .reply()
        .map_err(io::Error::other)?;
    connection
        .xfixes_select_selection_input(
            root,
            clipboard,
            SelectionEventMask::SET_SELECTION_OWNER
                | SelectionEventMask::SELECTION_CLIENT_CLOSE
                | SelectionEventMask::SELECTION_WINDOW_DESTROY,
        )
        .map_err(io::Error::other)?
        .check()
        .map_err(io::Error::other)?;
    let (stop_tx, stop_rx) = mpsc::channel();
    Ok(Backend::X11 {
        connection,
        stop_tx,
        stop_rx,
    })
}
