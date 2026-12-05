import 'package:flutter/material.dart';

import 'core/session.dart';
import 'core/ui.dart';
import 'features/account.dart';
import 'features/call.dart';
import 'features/conversation.dart';
import 'features/directory.dart';
import 'features/profile.dart';

class FreedomApp extends StatefulWidget {
  const FreedomApp({
    super.key,
    this.session,
    this.preview = false,
    this.captureKey,
  });

  final Session? session;
  final bool preview;
  final GlobalKey? captureKey;

  @override
  State<FreedomApp> createState() => _FreedomAppState();
}

class _FreedomAppState extends State<FreedomApp> {
  late final Session _session = widget.session ?? Session();

  @override
  void dispose() {
    if (widget.session == null) _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _session,
    builder: (context, _) {
      final palette = Palette(_session.appearance);
      return FreedomScope(
        session: _session,
        preview: widget.preview,
        child: MaterialApp(
          title: 'Freedom Messaging',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: palette.dark ? Brightness.dark : Brightness.light,
            fontFamily: 'Inter',
            colorScheme: ColorScheme.fromSeed(
              seedColor: brand,
              brightness: palette.dark ? Brightness.dark : Brightness.light,
              surface: palette.surface,
              onSurface: palette.text,
            ),
            scaffoldBackgroundColor: palette.surface,
            dividerColor: palette.line,
          ),
          home: PopScope(
            canPop: !_session.canBack,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && _session.canBack) _session.back();
            },
            child: Scaffold(
              resizeToAvoidBottomInset: !widget.preview,
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: RepaintBoundary(
                    key: widget.captureKey,
                    child: Material(
                      color: palette.surface,
                      child: SizedBox.expand(
                        child: KeyedSubtree(
                          key: ValueKey(_session.revision),
                          child: _screen(_session.screen),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _screen(Screen screen) {
    if (screen.isAccount) return AccountScreen(screen);
    if (screen.isCall) return CallScreen(screen);
    if (screen.isConversation) return ConversationScreen(screen);
    if (screen.index >= Screen.profile.index) return ProfileScreen(screen);
    return DirectoryScreen(screen);
  }
}
