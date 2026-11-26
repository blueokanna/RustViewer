import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';
import 'package:rustviewer/utils/http_service.dart' as api;

void main() {
  final core = Platform.environment['RUSTVIEWER_TEST_CORE'];
  test(
    'concurrent requests to one URL receive their own responses',
    () async {
      await RustViewerCore.init(externalLibrary: ExternalLibrary.open(core!));
      addTearDown(RustViewerCore.dispose);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final uri = Uri.http('127.0.0.1:${server.port}', '/same');
      final arrivals = StreamIterator(server);
      addTearDown(arrivals.cancel);

      Future<HttpResponse> accept(String id) async {
        expect(
          await arrivals.moveNext().timeout(const Duration(seconds: 5)),
          true,
        );
        final request = arrivals.current;
        expect(request.headers.value('x-request-id'), id);
        expect(request.uri.path, uri.path);
        return request.response..headers.contentType = ContentType.json;
      }

      Future<api.Response> get(String id) => HttpOverrides.runZoned(
        () => api.get(uri, headers: {'x-request-id': id}),
        createHttpClient: (_) =>
            throw StateError('Expected the native HTTP client'),
      );

      final first = get('first');
      final firstSocket = await accept('first');
      final second = get('second');
      final secondSocket = await accept('second');
      secondSocket.statusCode = HttpStatus.accepted;
      secondSocket.write(jsonEncode('第二个'));
      await secondSocket.close();
      final secondResult = await second;
      expect(secondResult.statusCode, HttpStatus.accepted);
      expect(jsonDecode(secondResult.body), '第二个');

      firstSocket.write(jsonEncode('第一个'));
      await firstSocket.close();
      final firstResult = await first;
      expect(firstResult.statusCode, HttpStatus.ok);
      expect(jsonDecode(firstResult.body), '第一个');
    },
    skip: core == null
        ? 'Set RUSTVIEWER_TEST_CORE to the native library path.'
        : false,
  );
}
