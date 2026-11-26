import 'dart:convert';

// rustbinary's RV1 map contains one string key ("id") and one string value.
const _header = [0x0b, 0x09, 2, 0x69, 0x64, 0x09];
final _invalidId = RegExp(r'[^a-zA-Z0-9_-]');

String makePeerInvitation(String id) {
  if (id.isEmpty || id.length > 253 || _invalidId.hasMatch(id)) return '';
  final length = id.length;
  return 'RV1:${base64.encode([
    ..._header,
    if (length < 251) length else ...[251, length, 0],
    ...id.codeUnits,
    0xff,
  ])}';
}

String importPeerAddress(String input) {
  // The browser transport can connect by ID. Raw TCP requires a native client.
  if (!input.startsWith('RV1:') || input.length > 516) return '';
  try {
    final token = input.substring(4);
    final bytes = base64.decode(token);
    if (base64.encode(bytes) != token) return '';
    if (bytes.length < _header.length + 3 || bytes.last != 0xff) return '';
    for (var i = 0; i < _header.length; i++) {
      if (bytes[i] != _header[i]) return '';
    }
    var offset = _header.length;
    var length = bytes[offset++];
    if (length == 251) {
      length = bytes[offset++];
      if (bytes[offset++] != 0 || length < 251) return '';
    } else if (length > 250) {
      return '';
    }
    if (length < 1 || length > 253 || offset + length + 1 != bytes.length) {
      return '';
    }
    final id = String.fromCharCodes(bytes, offset, offset + length);
    return _invalidId.hasMatch(id) ? '' : id;
  } on FormatException {
    return '';
  }
}
