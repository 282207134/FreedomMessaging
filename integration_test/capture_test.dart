import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freedom_messaging/app.dart';
import 'package:freedom_messaging/core/session.dart';
import 'package:integration_test/integration_test.dart';

const stableColors = {Appearance.light, Appearance.dark};

Session sample(Screen screen, Appearance appearance) {
  final session = Session(first: screen, appearance: appearance);
  if (screen.isConversation) {
    session.contact = const Contact(
      'Kristin Watson',
      '(603) 555-0123',
      photo: 'jenny.png',
    );
    if ({
      Screen.mediaMessage,
      Screen.language,
      Screen.attachment,
      Screen.typing,
    }.contains(screen)) {
      session.contact = const Contact(
        'Kristin Watson',
        '(603) 555-0123',
        photo: 'jenny.png',
        online: true,
      );
      session.messages
        ..clear()
        ..addAll(conversationSeed(kristin));
    }
  }
  if (screen == Screen.selectPeople) session.selectedPeople.add(albert);
  if (screen == Screen.ringing) session.contact = ralph;
  if (screen == Screen.audio) session.contact = leslie;
  if (screen == Screen.gallerySelected) session.gallerySelection.addAll([0, 4]);
  if (screen == Screen.editMessage || screen == Screen.forward) {
    session.messageIndex = 5;
  }
  return session;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Render and export all 192 Pixso frames on Android', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(750, 1624);
    tester.view.devicePixelRatio = 2;
    tester.view.padding = const FakeViewPadding();
    tester.view.viewPadding = const FakeViewPadding();
    tester.view.viewInsets = const FakeViewPadding();
    addTearDown(tester.view.reset);

    final frames = <String, String>{};
    final captureKey = GlobalKey();
    var count = 0;
    for (final appearance in Appearance.values) {
      for (final screen in Screen.values) {
        if ((screen.isAccount || screen.isCall || screen == Screen.camera) &&
            !stableColors.contains(appearance)) {
          continue;
        }
        final session = sample(screen, appearance);
        await tester.pumpWidget(
          FreedomApp(
            key: ObjectKey(session),
            session: session,
            preview: true,
            captureKey: captureKey,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${appearance.name}/${screen.name}',
        );
        final boundary =
            captureKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        expect(image.width, 375);
        expect(image.height, 812);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        frames['${appearance.name}/${screen.name}'] = base64Encode(
          png!.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
        );
        count++;
      }
    }
    debugPrint('Exported $count application screenshots');
    expect(count, 192);
    binding.reportData = {'frames': frames};
  }, timeout: const Timeout(Duration(minutes: 12)));
}
