use super::*;
use nextjson::{NsonDeserialize, NsonSerialize, Value};
use toml_edit::{Document, Item, Table, Value as TomlValue};

// Keep the full TOML grammar for files written by previous versions and by hand.
// The same typed configuration is also exchanged as JSON between processes.
fn from_toml_value(value: &TomlValue) -> Value {
    match value {
        TomlValue::String(s) => s.value().clone().into(),
        TomlValue::Integer(i) => (*i.value()).into(),
        TomlValue::Float(f) => (*f.value()).into(),
        TomlValue::Boolean(b) => (*b.value()).into(),
        TomlValue::Array(items) => Value::Array(items.iter().map(from_toml_value).collect()),
        TomlValue::InlineTable(table) => Value::Object(
            table
                .iter()
                .map(|(key, value)| (key, from_toml_value(value)))
                .collect(),
        ),
        // No configuration field accepts a TOML datetime.
        TomlValue::Datetime(_) => Value::Null,
    }
}

fn from_toml_table(table: &Table) -> Value {
    Value::Object(
        table
            .iter()
            .map(|(key, item)| {
                let value = match item {
                    Item::None => Value::Null,
                    Item::Value(value) => from_toml_value(value),
                    Item::Table(table) => from_toml_table(table),
                    Item::ArrayOfTables(tables) => {
                        Value::Array(tables.iter().map(from_toml_table).collect())
                    }
                };
                (key, value)
            })
            .collect(),
    )
}

fn to_toml(value: Value) -> Result<Item> {
    Ok(match value {
        Value::String(s) => Item::Value(s.into()),
        Value::Bool(b) => Item::Value(b.into()),
        Value::Number(n) if n.is_f64() => Item::Value(n.as_f64().into()),
        Value::Number(n) => {
            let integer = n
                .as_i64()
                .ok_or_else(|| anyhow!("integer outside TOML range"))?;
            Item::Value(integer.into())
        }
        Value::Array(items) => {
            let items = items.into_iter().map(to_toml).collect::<Result<Vec<_>>>()?;
            if !items.is_empty() && items.iter().all(Item::is_table) {
                let tables = items.into_iter().map(|item| {
                    item.into_table()
                        .map_err(|_| anyhow!("invalid TOML table entry"))
                });
                Item::ArrayOfTables(tables.collect::<Result<_>>()?)
            } else {
                let values = items.into_iter().map(|item| {
                    item.into_value()
                        .map_err(|_| anyhow!("invalid TOML array entry"))
                });
                Item::Value(TomlValue::Array(values.collect::<Result<_>>()?))
            }
        }
        Value::Object(map) => {
            let mut table = Table::new();
            for (key, value) in map {
                // A missing Option is omitted in the historical TOML format.
                if !value.is_null() {
                    table.insert(&key, to_toml(value)?);
                }
            }
            Item::Table(table)
        }
        Value::Null => return Err(anyhow!("null in TOML array")),
    })
}

pub fn decode_toml<T: for<'de> NsonDeserialize<'de>>(text: &str) -> Result<T> {
    let document = text.parse::<Document>()?;
    nextjson::from_value(from_toml_table(document.as_table())).map_err(|err| anyhow!("{err}"))
}

pub fn encode_toml<T: NsonSerialize>(config: &T) -> Result<String> {
    let value = nextjson::to_value(config).map_err(|err| anyhow!("{err}"))?;
    let table = to_toml(value)?
        .into_table()
        .map_err(|_| anyhow!("TOML configuration must be a table"))?;
    Ok(Document::from(table).to_string())
}

pub(super) fn read_config<T: for<'de> NsonDeserialize<'de>>(path: &Path) -> Result<T> {
    decode_toml(&fs::read_to_string(path)?)
}

pub fn store_path<T: NsonSerialize>(path: PathBuf, config: T) -> Result<()> {
    let content = encode_toml(&config)?;
    replace_config(&path, content.as_bytes())
}

fn replace_config(path: &Path, content: &[u8]) -> Result<()> {
    let parent = path
        .parent()
        .ok_or_else(|| anyhow!("missing configuration directory"))?;
    fs::create_dir_all(parent)?;
    let mut file = tempfile::NamedTempFile::new_in(parent)?;
    file.write_all(content)?;
    file.as_file().sync_all()?;
    file.persist(path)?;
    Ok(())
}

pub(super) fn store_encrypted_list(path: &Path, json: &str) -> Result<()> {
    if json.len() > crate::compress::MAX_DECOMPRESSED_SIZE {
        return Err(anyhow!("device list exceeds decompression limit"));
    }
    let compressed = compress(json.as_bytes());
    if compressed.is_empty() || compressed.len() > 64 * 1024 * 1024 {
        return Err(anyhow!("cannot store compressed device list"));
    }
    let ciphertext =
        symmetric_crypt(&compressed, true).map_err(|_| anyhow!("cannot encrypt device list"))?;
    replace_config(path, &ciphertext)
}

pub(super) fn read_encrypted_list<T: for<'de> NsonDeserialize<'de>>(path: &Path) -> Result<T> {
    let ciphertext = fs::read(path)?;
    let compressed =
        symmetric_crypt(&ciphertext, false).map_err(|_| anyhow!("cannot decrypt device list"))?;
    let json = decompress(&compressed);
    nextjson::from_slice(&json).map_err(|err| anyhow!("{err}"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn legacy_toml_tables_and_mixed_arrays_round_trip() {
        let text = r#"
"quoted.key" = '1.0.0+68'
values = [true, 0xFF, { label = "one" }]

[options]
token = "line\n\"quoted\""

[[peers]]
id = '42'
[peers.metadata]
labels = ['local', 'office']

[[peers]]
id = '7'
"#;
        let decoded = decode_toml::<Value>(text).unwrap();
        assert_eq!(decoded["quoted.key"].as_str(), Some("1.0.0+68"));
        assert_eq!(decoded["values"][1].as_i64(), Some(255));
        assert_eq!(
            decoded["options"]["token"].as_str(),
            Some("line\n\"quoted\"")
        );
        assert_eq!(
            decoded["peers"][0]["metadata"]["labels"][1].as_str(),
            Some("office")
        );
        let encoded = encode_toml(&decoded).unwrap();
        assert!(encoded.contains("[[peers]]"));
        assert_eq!(decode_toml::<Value>(&encoded).unwrap(), decoded);
    }

    #[test]
    fn trusted_device_hardware_id_uses_legacy_byte_array() {
        let json = r#"[{"hwid":[0,128,255],"time":1700000000000,"id":"42","name":"office","platform":"Linux","unknown":true}]"#;
        let devices: Vec<TrustedDevice> = nextjson::from_str(json).unwrap();
        assert_eq!(devices[0].hwid.as_ref(), &[0, 128, 255]);
        let encoded = nextjson::to_value(&devices).unwrap();
        assert_eq!(encoded[0]["hwid"], nextjson::json!([0, 128, 255]));
        assert_eq!(encoded[0]["time"].as_i64(), Some(1700000000000));
    }

    #[cfg(windows)]
    #[test]
    fn failed_replace_preserves_locked_config_and_removes_temp_file() {
        use std::os::windows::fs::OpenOptionsExt;

        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("settings.toml");
        fs::write(&path, "version = 1\n").unwrap();
        let reader = fs::OpenOptions::new().read(true).share_mode(1).open(&path).unwrap();
        assert!(store_path(path.clone(), nextjson::json!({"version": 2})).is_err());
        drop(reader);
        assert_eq!(fs::read_to_string(path).unwrap(), "version = 1\n");
        assert_eq!(fs::read_dir(dir.path()).unwrap().count(), 1);
    }

    #[test]
    fn reads_existing_encrypted_address_book_and_group() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("list");
        let old = br#"{"ab_entries":[{"name":"My address book","peers":[{"id":"42","alias":"office","unknown":true}]}]}"#;
        fs::write(&path, symmetric_crypt(&compress(old), true).unwrap()).unwrap();
        let book: Ab = read_encrypted_list(&path).unwrap();
        assert_eq!(book.ab_entries[0].peers[0].id, "42");
        store_encrypted_list(&path, r#"{"users":[],"peers":[{"id":"7"}]}"#).unwrap();
        let group: Group = read_encrypted_list(&path).unwrap();
        assert_eq!(group.peers[0].id, "7");
    }

    #[test]
    fn failed_encoding_keeps_existing_config_and_success_replaces_it() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("options.toml");
        fs::write(&path, "language = 'zh-cn'\n").unwrap();
        let invalid = nextjson::json!({"too_large": u64::MAX});
        assert!(store_path(path.clone(), invalid).is_err());
        assert_eq!(fs::read_to_string(&path).unwrap(), "language = 'zh-cn'\n");
        store_path(path.clone(), nextjson::json!({"language": "en"})).unwrap();
        assert_eq!(
            read_config::<Value>(&path).unwrap()["language"].as_str(),
            Some("en")
        );
        assert_eq!(fs::read_dir(dir.path()).unwrap().count(), 1);
        #[cfg(unix)]
        {
            use std::os::unix::fs::PermissionsExt;
            assert_eq!(
                fs::metadata(path).unwrap().permissions().mode() & 0o777,
                0o600
            );
        }
    }
}
