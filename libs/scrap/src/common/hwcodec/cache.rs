use super::{CodecInfo, DataFormat};
use hwcodec::ffmpeg::AVHWDeviceType;
use nextjson::{FormatDecoder, FormatEncoder, FormatError, NsonDeserialize, NsonSerialize};

// The hardware library's public enums use these string names in the cache and IPC.
macro_rules! enum_names {
    ($module:ident, $ty:ident, $($name:ident),+ $(,)?) => {
        mod $module {
            use super::*;

            pub(super) fn serialize<E: FormatEncoder>(value: &$ty, encoder: &mut E) -> Result<(), E::Error> {
                encoder.write_str(match value { $($ty::$name => stringify!($name)),+ })
            }

            pub(super) fn deserialize<'de, D: FormatDecoder<'de>>(decoder: &mut D) -> Result<$ty, D::Error> {
                match decoder.string()?.as_ref() {
                    $(stringify!($name) => Ok($ty::$name)),+,
                    _ => Err(D::Error::custom(concat!("unknown ", stringify!($ty)))),
                }
            }
        }
    };
}

enum_names!(format_name, DataFormat, H264, H265, VP8, VP9, AV1);
enum_names!(
    device_name,
    AVHWDeviceType,
    AV_HWDEVICE_TYPE_NONE,
    AV_HWDEVICE_TYPE_VDPAU,
    AV_HWDEVICE_TYPE_CUDA,
    AV_HWDEVICE_TYPE_VAAPI,
    AV_HWDEVICE_TYPE_DXVA2,
    AV_HWDEVICE_TYPE_QSV,
    AV_HWDEVICE_TYPE_VIDEOTOOLBOX,
    AV_HWDEVICE_TYPE_D3D11VA,
    AV_HWDEVICE_TYPE_DRM,
    AV_HWDEVICE_TYPE_OPENCL,
    AV_HWDEVICE_TYPE_MEDIACODEC,
    AV_HWDEVICE_TYPE_VULKAN,
);

#[derive(NsonSerialize, NsonDeserialize)]
struct RamCodec {
    name: String,
    #[njson(with = "format_name")]
    format: DataFormat,
    priority: i32,
    #[njson(with = "device_name")]
    hwdevice: AVHWDeviceType,
}

impl From<CodecInfo> for RamCodec {
    fn from(codec: CodecInfo) -> Self {
        Self {
            name: codec.name,
            format: codec.format,
            priority: codec.priority,
            hwdevice: codec.hwdevice,
        }
    }
}

impl From<RamCodec> for CodecInfo {
    fn from(codec: RamCodec) -> Self {
        Self {
            name: codec.name,
            format: codec.format,
            priority: codec.priority,
            hwdevice: codec.hwdevice,
            mc_name: None,
        }
    }
}

#[cfg(feature = "vram")]
use hwcodec::{
    common::Driver,
    vram::{DecodeContext, FeatureContext},
};
#[cfg(feature = "vram")]
enum_names!(driver_name, Driver, NV, AMF, MFX, FFMPEG);

#[cfg(feature = "vram")]
#[derive(NsonSerialize, NsonDeserialize)]
struct VramCodec {
    #[njson(with = "driver_name")]
    driver: Driver,
    #[njson(with = "driver_name")]
    vendor: Driver,
    luid: i64,
    #[njson(with = "format_name")]
    data_format: DataFormat,
}

#[cfg(feature = "vram")]
impl From<FeatureContext> for VramCodec {
    fn from(c: FeatureContext) -> Self {
        Self {
            driver: c.driver,
            vendor: c.vendor,
            luid: c.luid,
            data_format: c.data_format,
        }
    }
}

#[cfg(feature = "vram")]
impl From<VramCodec> for FeatureContext {
    fn from(c: VramCodec) -> Self {
        Self {
            driver: c.driver,
            vendor: c.vendor,
            luid: c.luid,
            data_format: c.data_format,
        }
    }
}

#[cfg(feature = "vram")]
impl From<DecodeContext> for VramCodec {
    fn from(c: DecodeContext) -> Self {
        Self {
            driver: c.driver,
            vendor: c.vendor,
            luid: c.luid,
            data_format: c.data_format,
        }
    }
}

#[cfg(feature = "vram")]
impl From<VramCodec> for DecodeContext {
    fn from(c: VramCodec) -> Self {
        Self {
            driver: c.driver,
            vendor: c.vendor,
            luid: c.luid,
            data_format: c.data_format,
            device: None,
        }
    }
}

macro_rules! codec_list {
    ($module:ident, $codec:ty, $record:ty) => {
        pub(super) mod $module {
            use super::*;

            pub fn serialize<E: FormatEncoder>(
                codecs: &[$codec],
                encoder: &mut E,
            ) -> Result<(), E::Error> {
                encoder.begin_array()?;
                for codec in codecs {
                    encoder.separator()?;
                    <$record>::from(codec.clone()).nextencode(encoder)?;
                }
                encoder.end_array()
            }

            pub fn deserialize<'de, D: FormatDecoder<'de>>(
                decoder: &mut D,
            ) -> Result<Vec<$codec>, D::Error> {
                Ok(Vec::<$record>::nextdecode(decoder)?
                    .into_iter()
                    .map(Into::into)
                    .collect())
            }
        }
    };
}

codec_list!(ram, CodecInfo, RamCodec);
#[cfg(feature = "vram")]
codec_list!(vram_encode, FeatureContext, VramCodec);
#[cfg(feature = "vram")]
codec_list!(vram_decode, DecodeContext, VramCodec);

#[cfg(test)]
mod tests {
    use super::super::HwCodecConfig;
    use nextjson::Value;

    #[test]
    fn historical_inventory_preserves_hardware_names_and_signature() {
        let json = r#"{"signature":18446744073709551615,"ram_encode":[{"name":"h264_nvenc","format":"H264","priority":1,"hwdevice":"AV_HWDEVICE_TYPE_CUDA"}],"vram_decode":[{"vendor":"NV","driver":"FFMPEG","luid":-41,"data_format":"H265"}]}"#;
        let config: HwCodecConfig = nextjson::from_str(json).unwrap();
        assert_eq!(config.signature, u64::MAX);
        assert!(config.ram_decode.is_empty());
        let actual = nextjson::to_value(&config).unwrap();
        let old: Value = nextjson::from_str(json).unwrap();
        assert_eq!(actual["ram_encode"], old["ram_encode"]);
        #[cfg(feature = "vram")]
        {
            let output = &actual["vram_decode"][0];
            for key in ["driver", "vendor", "luid", "data_format"] {
                assert_eq!(output[key], old["vram_decode"][0][key]);
            }
            assert!(output.get("device").is_none());
        }
    }
}
