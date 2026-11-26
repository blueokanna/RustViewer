use nextjson::{DecodeSlot, FormatDecoder, FormatEncoder, NsonDeserialize, NsonSerialize, Token};
use std::collections::{BTreeMap, HashMap};

// Older senders may add fields to an adjacent-tag envelope, omit an Option's
// null content, or explicitly supply null for a unit variant. Keep duplicate
// tags and duplicate payload fields intact for the typed decoder to reject.
pub(crate) fn decode_tagged<'de, T: NsonDeserialize<'de>, D: FormatDecoder<'de>>(
    decoder: &mut D,
) -> Result<T, D::Error> {
    let start = decoder.save();
    let first_error = match T::nextdecode(decoder) {
        Ok(message) => return Ok(message),
        Err(error) => error,
    };
    decoder.restore(start);
    let mut fields = nextjson::private::read_object_map(decoder)?;
    fields.retain(|(key, _)| key == "t" || key == "c");
    if fields.iter().filter(|(key, _)| key == "t").count() != 1 || fields.len() > 2 {
        return Err(first_error);
    }
    let decode = |fields| {
        let tokens = nextjson::private::tokens_to_object(fields);
        T::nextdecode(&mut nextjson::private::from_tokens(tokens))
    };
    if let Ok(message) = decode(fields.clone()) {
        return Ok(message);
    }
    match fields.iter().position(|(key, _)| key == "c") {
        Some(i) if matches!(fields[i].1.as_slice(), [Token::Null]) => {
            fields.remove(i);
        }
        None => fields.push(("c".into(), vec![Token::Null])),
        _ => return Err(first_error),
    }
    decode(fields).map_err(|_| first_error)
}

pub(super) fn message(bytes: &[u8]) -> nextjson::Result<super::Data> {
    nextjson::from_slice::<Tagged<super::Data>>(bytes).map(|v| v.0)
}

// Serde's external representation uses a string for a unit key and an object
// for Layout(char) and Raw(u16). These spellings appear in saved IPC frames.
#[cfg(not(any(target_os = "android", target_os = "ios")))]
pub(super) mod input_button {
    use super::*;
    use nextjson::Value;

    pub fn serialize<T: NsonSerialize, E: FormatEncoder>(
        button: &T,
        encoder: &mut E,
    ) -> Result<(), E::Error> {
        let value = nextjson::to_value(button)?;
        if let Some((name, Value::Null)) = value.as_object().and_then(|m| m.iter().next()) {
            return encoder.write_str(name);
        }
        value.nextencode(encoder)
    }

    pub fn deserialize<'de, T: for<'a> NsonDeserialize<'a>, D: FormatDecoder<'de>>(
        decoder: &mut D,
    ) -> Result<T, D::Error> {
        if matches!(decoder.peek_token()?, Token::Str(_)) {
            let name = decoder.string()?.into_owned();
            let mut map = nextjson::Map::new();
            map.insert(name, Value::Null);
            return nextjson::from_value(Value::Object(map)).map_err(Into::into);
        }
        T::nextdecode(decoder)
    }
}

struct Tagged<T>(T);

impl<'de, T: NsonDeserialize<'de>> NsonDeserialize<'de> for Tagged<T> {
    fn nextdecode_into<D: FormatDecoder<'de>>(
        decoder: &mut D,
        out: &mut DecodeSlot<Self>,
    ) -> Result<(), D::Error> {
        out.write(Self(decode_tagged(decoder)?));
        Ok(())
    }
}

pub(super) fn options_encode<E: FormatEncoder>(
    options: &Option<HashMap<String, String>>,
    encoder: &mut E,
) -> Result<(), E::Error> {
    match options {
        None => encoder.write_null(),
        Some(map) => {
            encoder.begin_object()?;
            for (key, value) in map {
                encoder.key(key)?;
                encoder.write_str(value)?;
            }
            encoder.end_object()
        }
    }
}

pub(super) fn options_decode<'de, D: FormatDecoder<'de>>(
    decoder: &mut D,
) -> Result<Option<HashMap<String, String>>, D::Error> {
    Ok(Option::<BTreeMap<String, String>>::nextdecode(decoder)?
        .map(|map| map.into_iter().collect()))
}

pub(super) fn hwids_encode<E: FormatEncoder>(
    ids: &[bytes::Bytes],
    encoder: &mut E,
) -> Result<(), E::Error> {
    encoder.begin_array()?;
    for id in ids {
        encoder.separator()?;
        id.as_ref().nextencode(encoder)?;
    }
    encoder.end_array()
}

pub(super) fn hwids_decode<'de, D: FormatDecoder<'de>>(
    decoder: &mut D,
) -> Result<Vec<bytes::Bytes>, D::Error> {
    Ok(Vec::<Vec<u8>>::nextdecode(decoder)?
        .into_iter()
        .map(Into::into)
        .collect())
}

pub(super) fn privacy_decode<'de, D: FormatDecoder<'de>>(
    decoder: &mut D,
) -> Result<(i32, super::PrivacyModeState, String), D::Error> {
    let (id, Tagged(state), text) = NsonDeserialize::nextdecode(decoder)?;
    Ok((id, state, text))
}

#[cfg(not(any(target_os = "android", target_os = "ios")))]
pub(super) fn whiteboard_decode<'de, D: FormatDecoder<'de>>(
    decoder: &mut D,
) -> Result<(String, crate::whiteboard::CustomEvent), D::Error> {
    let (id, Tagged(event)) = NsonDeserialize::nextdecode(decoder)?;
    Ok((id, event))
}
