use nextjson::{FormatDecoder, FormatEncoder, NsonDeserialize, NsonSerialize};
use std::collections::{BTreeMap, HashMap};

// Consume the entire field even when an old file contains the wrong type.
// A malformed document still fails at skip_value().
pub(super) fn decode_default<'de, T, D>(decoder: &mut D) -> Result<T, D::Error>
where
    T: NsonDeserialize<'de> + Default,
    D: FormatDecoder<'de>,
{
    let mark = decoder.save();
    match T::nextdecode(decoder) {
        Ok(value) => Ok(value),
        Err(_) => {
            decoder.restore(mark);
            decoder.skip_value()?;
            Ok(T::default())
        }
    }
}

pub(super) fn encode_map<T: NsonSerialize, E: FormatEncoder>(
    map: &HashMap<String, T>,
    encoder: &mut E,
) -> Result<(), E::Error> {
    encoder.begin_object()?;
    for (key, value) in map {
        encoder.key(key)?;
        value.nextencode(encoder)?;
    }
    encoder.end_object()
}

pub(super) fn decode_map<'de, T: NsonDeserialize<'de>, D: FormatDecoder<'de>>(
    decoder: &mut D,
) -> Result<HashMap<String, T>, D::Error> {
    Ok(decode_default::<BTreeMap<String, T>, _>(decoder)?
        .into_iter()
        .collect())
}

pub mod byte_array {
    use super::*;
    use bytes::Bytes;

    pub fn serialize<E: FormatEncoder>(bytes: &Bytes, encoder: &mut E) -> Result<(), E::Error> {
        bytes.as_ref().nextencode(encoder)
    }

    pub fn deserialize<'de, D: FormatDecoder<'de>>(decoder: &mut D) -> Result<Bytes, D::Error> {
        Vec::<u8>::nextdecode(decoder).map(Into::into)
    }
}
