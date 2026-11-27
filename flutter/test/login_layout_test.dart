import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:rustviewer/common/widgets/login.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

void main() {
  final core = Platform.environment['RUSTVIEWER_TEST_CORE'];

  testWidgets('OIDC buttons use the list width and fit narrow dialogs', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await RustViewerCore.init(externalLibrary: ExternalLibrary.open(core!));
    });
    addTearDown(RustViewerCore.dispose);
    final currentProvider = ''.obs;
    addTearDown(currentProvider.close);

    Future<void> showProviders(double dialogWidth) => tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox(
                width: dialogWidth,
                child: LoginWidgetOP(
                  ops: [
                    ConfigOP(op: 'google'),
                    ConfigOP(op: 'github'),
                    ConfigOP(op: 'microsoft'),
                  ],
                  curOP: currentProvider,
                  cbLogin: (_) {},
                  startAuth: (_) async => true,
                  cancelAuth: (_) async => true,
                  canStartAuth: () => true,
                ),
              ),
            ),
          ),
        );

    final providerButtons = find.bySubtype<FilledButton>();
    await showProviders(400);
    expect(providerButtons, findsNWidgets(3));
    for (final button in providerButtons.evaluate()) {
      expect(tester.getSize(find.byWidget(button.widget)).width, greaterThan(240));
    }

    await showProviders(220);
    expect(providerButtons, findsNWidgets(3));
    for (final button in providerButtons.evaluate()) {
      expect(tester.getSize(find.byWidget(button.widget)).width, 220);
    }
    expect(tester.takeException(), isNull);
  }, skip: core == null);
}
