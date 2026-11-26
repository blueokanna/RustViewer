use nextjson::{NsonDeserialize, NsonSerialize};

mod client;
mod server;

#[cfg(target_os = "windows")]
mod windows;
#[cfg(target_os = "linux")]
mod linux;
#[cfg(target_os = "macos")]
mod macos;
#[cfg(any(target_os = "windows", target_os = "linux"))]
mod win_linux;

#[cfg(target_os = "windows")]
use windows::create_event_loop;
#[cfg(target_os = "macos")]
use macos::create_event_loop;
#[cfg(target_os = "linux")]
pub use linux::is_supported;

pub use client::*;
pub use server::*;

#[derive(Debug, NsonSerialize, NsonDeserialize, Clone)]
#[njson(tag = "t", content = "c")]
pub enum CustomEvent {
    Cursor(Cursor),
    Clear,
    Exit,
}

#[derive(Debug, NsonDeserialize, Clone)]
pub struct Cursor {
    pub x: f32,
    pub y: f32,
    pub argb: u32,
    pub btns: i32,
    pub text: String,
}

impl nextjson::NsonSchema for Cursor {
    const SCHEMA: nextjson::TypeSchema = nextjson::TypeSchema::Opaque;
}

impl NsonSerialize for Cursor {
    fn nextencode<E: nextjson::FormatEncoder>(&self, encoder: &mut E) -> Result<(), E::Error> {
        encoder.begin_object()?;
        encoder.key("t")?;
        encoder.write_str("Cursor")?;
        encoder.key("x")?;
        self.x.nextencode(encoder)?;
        encoder.key("y")?;
        self.y.nextencode(encoder)?;
        encoder.key("argb")?;
        self.argb.nextencode(encoder)?;
        encoder.key("btns")?;
        self.btns.nextencode(encoder)?;
        encoder.key("text")?;
        self.text.nextencode(encoder)?;
        encoder.end_object()
    }
}
