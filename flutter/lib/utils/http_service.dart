import 'package:rustviewer/native/bridge/flutter_ffi.dart'
    if (dart.library.html) 'package:rustviewer/web/bridge.dart'
    as bind;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:rustviewer/consts.dart';
import 'package:http/http.dart' as http;
import 'package:rustviewer/common.dart';
export 'package:http/http.dart' show Response;

enum HttpMethod { get, post, put, delete }

class HttpService {
  Future<http.Response> sendRequest(
    Uri url,
    HttpMethod method, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    headers ??= {'Content-Type': 'application/json'};

    // Native clients default to Rust. An explicit opt-out applies without a proxy.
    var useFlutterHttp = (isWeb || kIsWeb);
    if (!useFlutterHttp) {
      final enableFlutterHttpOnRust = mainGetLocalBoolOptionSync(
        kOptionEnableFlutterHttpOnRust,
      );
      useFlutterHttp =
          !(enableFlutterHttpOnRust || await bind.mainGetProxyStatus());
    }

    if (useFlutterHttp) {
      return _sendFlutterRequest(url, method, headers: headers, body: body);
    }

    final responseJson = await bind.mainHttpRequest(
      url: url.toString(),
      method: method.name,
      body: body,
      header: jsonEncode(headers),
    );
    return _parseHttpResponse(responseJson);
  }

  // Native requests enforce their deadline in the core.
  static const _requestTimeout = Duration(seconds: 30);

  Future<http.Response> _sendFlutterRequest(
    Uri url,
    HttpMethod method, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final client = http.Client();
    try {
      final request = switch (method) {
        HttpMethod.get => client.get(url, headers: headers),
        HttpMethod.post => client.post(url, headers: headers, body: body),
        HttpMethod.put => client.put(url, headers: headers, body: body),
        HttpMethod.delete => client.delete(url, headers: headers, body: body),
      };
      return await request.timeout(_requestTimeout);
    } finally {
      client.close();
    }
  }

  http.Response _parseHttpResponse(String responseJson) {
    try {
      var parsedJson = jsonDecode(responseJson);
      String body = parsedJson['body'];
      Map<String, String> headers = {};
      for (var key in parsedJson['headers'].keys) {
        headers[key] = parsedJson['headers'][key];
      }
      int statusCode = parsedJson['status_code'];
      return http.Response.bytes(
        utf8.encode(body),
        statusCode,
        headers: headers,
      );
    } catch (_) {
      throw const FormatException(
        'Invalid HTTP response from the native client',
      );
    }
  }
}

Future<http.Response> get(Uri url, {Map<String, String>? headers}) async {
  return await HttpService().sendRequest(url, HttpMethod.get, headers: headers);
}

Future<http.Response> post(
  Uri url, {
  Map<String, String>? headers,
  Object? body,
  Encoding? encoding,
}) async {
  return await HttpService().sendRequest(
    url,
    HttpMethod.post,
    body: body,
    headers: headers,
  );
}

Future<http.Response> put(
  Uri url, {
  Map<String, String>? headers,
  Object? body,
  Encoding? encoding,
}) async {
  return await HttpService().sendRequest(
    url,
    HttpMethod.put,
    body: body,
    headers: headers,
  );
}

Future<http.Response> delete(
  Uri url, {
  Map<String, String>? headers,
  Object? body,
  Encoding? encoding,
}) async {
  return await HttpService().sendRequest(
    url,
    HttpMethod.delete,
    body: body,
    headers: headers,
  );
}
