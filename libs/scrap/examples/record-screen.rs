extern crate quest;
extern crate repng;
extern crate scrap;
extern crate webm;

use std::fs::{File, OpenOptions};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::Arc;
use std::time::{Duration, Instant};
use std::{io, thread};

use clap::{Arg, Command};
use scrap::codec::{EncoderApi, EncoderCfg};
use webm::mux;

use scrap::vpxcodec as vpx_encode;
use scrap::{Capturer, Display, TraitCapturer, STRIDE_ALIGN};

const USAGE: &'static str = "
Simple WebM screen capture.

Usage:
  record-screen <path> [--time=<s>] [--fps=<fps>] [--quality=<quality>] [--ba=<kbps>] [--codec CODEC]
  record-screen (-h | --help)

Options:
  -h --help                 Show this screen.
  --time=<s>                Recording duration in seconds.
  --fps=<fps>               Frames per second [default: 30].
  --quality=<quality>       Video quality [default: 1.0].
  --ba=<kbps>               Audio bitrate in kilobits per second [default: 96].
  --codec CODEC             Configure the codec used. [default: vp9]
                            Valid values: vp8, vp9.
";

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let args = Command::new("record-screen")
        .override_help(USAGE)
        .arg(Arg::new("path").required(true))
        .arg(Arg::new("time").long("time"))
        .arg(Arg::new("fps").long("fps").default_value("30"))
        .arg(
            Arg::new("quality")
                .long("quality")
                .allow_negative_numbers(true)
                .default_value("1.0"),
        )
        .arg(Arg::new("ba").long("ba").default_value("96"))
        .arg(Arg::new("codec").long("codec").default_value("vp9"))
        .get_matches();
    let path = args.get_one::<String>("path").unwrap();
    let duration = args
        .get_one::<String>("time")
        .filter(|seconds| !seconds.is_empty())
        .map(|seconds| seconds.parse().map(Duration::from_secs))
        .transpose()?;
    let fps = args
        .get_one::<String>("fps")
        .unwrap()
        .parse::<std::num::NonZeroU64>()?;
    let quality = args.get_one::<String>("quality").unwrap().parse()?;
    let codec = args.get_one::<String>("codec").unwrap();
    let (vpx_codec, mux_codec) = match codec.to_ascii_lowercase().as_str() {
        "vp8" => (vpx_encode::VpxVideoCodecId::VP8, mux::VideoCodecId::VP8),
        "vp9" => (vpx_encode::VpxVideoCodecId::VP9, mux::VideoCodecId::VP9),
        _ => return Err("--codec must be vp8 or vp9".into()),
    };

    let d = Display::primary()?;
    let (width, height) = (d.width() as u32, d.height() as u32);

    // Setup the multiplexer.

    let out = match { OpenOptions::new().write(true).create_new(true).open(path) } {
        Ok(file) => file,
        Err(ref e) if e.kind() == io::ErrorKind::AlreadyExists => {
            if loop {
                quest::ask("Overwrite the existing file? [y/N] ");
                if let Some(b) = quest::yesno(false)? {
                    break b;
                }
            } {
                File::create(path)?
            } else {
                return Ok(());
            }
        }
        Err(e) => return Err(e.into()),
    };

    let (builder, vt) = mux::SegmentBuilder::new(mux::Writer::new(out))?
        .add_video_track(width, height, mux_codec, None)?;
    let mut webm = builder.build();

    // Setup the encoder.
    let mut vpx = vpx_encode::VpxEncoder::new(
        EncoderCfg::VPX(vpx_encode::VpxEncoderConfig {
            width,
            height,
            quality,
            codec: vpx_codec,
            keyframe_interval: None,
        }),
        false,
    )
    .unwrap();

    // Start recording.

    let start = Instant::now();
    let stop = Arc::new(AtomicBool::new(false));

    thread::spawn({
        let stop = stop.clone();
        move || {
            let _ = quest::ask("Recording! Press ⏎ to stop.");
            let _ = quest::text();
            stop.store(true, Ordering::Release);
        }
    });

    let spf = Duration::from_nanos(1_000_000_000 / fps.get());

    // Capturer object is expensive, avoiding to create it frequently.
    let mut c = Capturer::new(d).unwrap();
    let mut yuv = Vec::new();
    let mut mid_data = Vec::new();
    while !stop.load(Ordering::Acquire) {
        let now = Instant::now();
        let time = now - start;

        if Some(true) == duration.map(|d| time > d) {
            break;
        }

        if let Ok(frame) = c.frame(Duration::from_millis(0)) {
            let ms = time.as_secs() * 1000 + time.subsec_millis() as u64;
            frame.to(vpx.yuvfmt(), &mut yuv, &mut mid_data).unwrap();
            for frame in vpx.encode(ms as i64, &yuv, STRIDE_ALIGN).unwrap() {
                webm.add_frame(vt, frame.data, frame.pts as u64 * 1_000_000, frame.key)?;
            }
        }

        let dt = now.elapsed();
        if dt < spf {
            thread::sleep(spf - dt);
        }
    }

    // End things.

    webm.finalize(None)
        .map_err(|_| "Could not finalize WebM recording")?;

    Ok(())
}
