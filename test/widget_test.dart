import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freedom_messaging/app.dart';
import 'package:freedom_messaging/core/session.dart';

void main() {
  testWidgets('sign in, find a contact and send a message', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.reset);
    final session = Session(first: Screen.signIn);
    await tester.pumpWidget(FreedomApp(session: session));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '09012345678');
    await tester.enterText(fields.at(1), 'password');
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    expect(session.screen, Screen.chats);

    await tester.tap(find.byTooltip('Search Chats'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Jacob');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jacob Jones'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'See you soon!');
    await tester.pump();
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(session.contact, jacob);
    expect(session.messages.last.text, 'See you soon!');
    expect(find.text('See you soon!'), findsOneWidget);
  });

  testWidgets('change appearance and update privacy', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.reset);
    final session = Session(first: Screen.profile);
    await tester.pumpWidget(FreedomApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark mood'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Appearance.dark.title));
    await tester.pumpAndSettle();
    expect(session.appearance, Appearance.dark);

    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last seen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nobody'));
    await tester.pumpAndSettle();
    expect(session.privacy['Last seen'], 'Nobody');
  });
}
