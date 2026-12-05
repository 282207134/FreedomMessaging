import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/session.dart';
import '../core/ui.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen(this.screen, {super.key});
  final Screen screen;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final values = <String, String>{};
  final code = List.filled(4, '');
  String? problem;
  Timer? splash;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.screen == Screen.splash && !context.preview) {
      splash ??= Timer(const Duration(milliseconds: 1050), () {
        if (mounted) context.session.go(Screen.welcome, replace: true);
      });
    }
  }

  @override
  void dispose() {
    splash?.cancel();
    super.dispose();
  }

  bool validPhone(String phone) =>
      RegExp(r'^\+?[\d ()-]+$').hasMatch(phone) &&
      phone.replaceAll(RegExp(r'\D'), '').length >= 7;

  void submit() {
    final session = context.session;
    final phone = values['Phone'] ?? '';
    final password = values['Password'] ?? values['New Password'] ?? '';
    final name = values['Full name']?.trim() ?? '';
    if ([Screen.signIn, Screen.signUp, Screen.forgot].contains(widget.screen) &&
        !validPhone(phone)) {
      setState(() => problem = 'Enter a valid phone number.');
      return;
    }
    if ([
          Screen.signIn,
          Screen.signUp,
          Screen.changePassword,
        ].contains(widget.screen) &&
        password.length < 6) {
      setState(
        () => problem = 'Use at least six characters for your password.',
      );
      return;
    }
    if (widget.screen == Screen.signUp && name.isEmpty) {
      setState(() => problem = 'Enter your full name.');
      return;
    }
    if (widget.screen == Screen.changePassword &&
        password != values['Confirm Password']) {
      setState(() => problem = 'Passwords must match.');
      return;
    }
    if (widget.screen == Screen.verifySignup ||
        widget.screen == Screen.verifyReset) {
      if (code.join() != '1234') {
        setState(() => problem = 'Enter the demo verification code 1234.');
        return;
      }
    }
    FocusScope.of(context).unfocus();
    switch (widget.screen) {
      case Screen.signIn:
        session.go(Screen.chats, reset: true);
      case Screen.signUp:
        session.name = name;
        session.phone = phone;
        session.go(Screen.verifySignup);
      case Screen.forgot:
        session.phone = phone;
        session.go(Screen.verifyReset);
      case Screen.verifySignup:
        session.go(Screen.verified);
      case Screen.verifyReset:
        session.go(Screen.changePassword);
      case Screen.verified:
        session.go(Screen.addPhoto);
      case Screen.changePassword:
        session.go(Screen.signIn, reset: true);
      case Screen.addPhoto:
        session.go(Screen.chats, reset: true);
      default:
        break;
    }
  }

  Widget logo({double height = 146, bool splash = false, bool entry = false}) =>
      DesignImage(
        splash
            ? (context.palette.dark ? 'dark-splash.svg' : 'splash.svg')
            : entry
            ? (context.palette.dark ? 'dark-entry.svg' : 'entry.svg')
            : context.palette.dark
            ? 'dark-logo.svg'
            : 'logo.svg',
        height: height,
        fit: BoxFit.contain,
        fallback: SizedBox(
          height: height,
          child: const Icon(
            Icons.mark_chat_unread_rounded,
            color: brand,
            size: 78,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final palette = context.palette;
    final screen = widget.screen;
    final foreground = palette.text;
    final isSplash = screen == Screen.splash;
    final isEntry = screen == Screen.entry;
    final isWelcome = screen == Screen.welcome;
    final children = <Widget>[];

    void place(
      double y,
      Widget child, {
      double inset = 24,
      double? fixedWidth,
    }) {
      children.add(
        Positioned(
          top: y,
          left: inset,
          right: inset,
          child: Center(
            child: fixedWidth == null
                ? SizedBox(width: double.infinity, child: child)
                : SizedBox(width: fixedWidth, child: child),
          ),
        ),
      );
    }

    void heading(double y, String title) => place(
      y,
      label(title, size: 24, weight: FontWeight.w700, align: TextAlign.center),
    );

    void input(
      double y,
      String hint, {
      bool secret = false,
      TextInputType? keyboard,
    }) => place(
      y,
      Field(
        hint,
        obscure: secret,
        keyboard: keyboard,
        onChanged: (text) => values[hint] = text,
      ),
    );

    void button(double y, String title) =>
        place(y, ActionButton(title, submit));

    void link(
      double y,
      String title,
      VoidCallback action, {
      String prefix = '',
    }) => place(
      y,
      Center(
        child: InkWell(
          onTap: action,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: Text.rich(
              TextSpan(
                text: prefix,
                style: TextStyle(color: palette.muted, fontSize: 14),
                children: [
                  TextSpan(
                    text: title,
                    style: TextStyle(
                      color: prefix.isEmpty ? palette.muted : brand,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );

    if (isSplash) {
      place(
        325,
        GestureDetector(
          onTap: () => session.go(Screen.welcome, replace: true),
          child: logo(height: 162, splash: true),
        ),
      );
    } else if (isWelcome) {
      const faces = [
        ('welcome-main.png', 156.0, 126.0, 155.0),
        ('welcome-right.png', 213.0, 340.0, 99.0),
        ('welcome-left.png', -16.0, 191.0, 118.0),
        ('welcome-left-small.png', -25.0, 370.0, 76.0),
        ('welcome-right-small.png', 329.0, 262.0, 76.0),
        ('welcome-top.png', 70.0, 126.0, 36.0),
        ('welcome-bottom.png', 106.0, 340.0, 54.0),
      ];
      for (final (name, x, y, size) in faces) {
        children.add(
          Positioned(
            top: y,
            left: x,
            width: size,
            height: size,
            child: ClipOval(
              child: DesignImage(
                name,
                fallback: ColoredBox(color: palette.soft),
              ),
            ),
          ),
        );
      }
      heading(516, 'Welcome to our freedom\nmessaging app');
      place(
        607,
        label(
          'Freedom talk any person of your mother language.',
          size: 14,
          color: palette.muted,
          align: TextAlign.center,
        ),
        inset: 58,
      );
      link(746, 'Skip  ›', () => session.go(Screen.entry));
    } else if (isEntry) {
      place(188, logo(entry: true));
      place(450, ActionButton('Sign in', () => session.go(Screen.signIn)));
      place(
        526,
        ActionButton(
          'Sign up',
          () => session.go(Screen.signUp),
          gradient: const LinearGradient(
            colors: [Color(0xffff9b00), Color(0xffffb500)],
          ),
        ),
      );
    } else if (screen == Screen.signIn) {
      place(96, logo());
      heading(268, 'Sign in');
      input(334, 'Phone', keyboard: TextInputType.phone);
      input(410, 'Password', secret: true);
      button(486, 'Sign in');
      link(558, 'Forgot Password?', () => session.go(Screen.forgot));
      link(
        594,
        'Sign Up',
        () => session.go(Screen.signUp),
        prefix: 'Don’t have an account? ',
      );
    } else if (screen == Screen.signUp) {
      place(96, logo());
      heading(268, 'Sign up');
      input(334, 'Full name');
      input(410, 'Phone', keyboard: TextInputType.phone);
      input(486, 'Password', secret: true);
      place(
        562,
        Field(
          'Country',
          suffix: glyph(Icons.expand_more, 'Choose country', () async {
            final country = await showDialog<String>(
              context: context,
              builder: (modal) => SimpleDialog(
                title: const Text('Country'),
                children:
                    [
                          'Bangladesh',
                          'United States',
                          'Japan',
                          'United Kingdom',
                          'Other',
                        ]
                        .map(
                          (value) => SimpleDialogOption(
                            onPressed: () => Navigator.pop(modal, value),
                            child: Text(value),
                          ),
                        )
                        .toList(),
              ),
            );
            if (mounted && country != null) {
              setState(() => values['Country'] = country);
            }
          }),
          key: ValueKey(values['Country']),
          initial: values['Country'],
          onChanged: (value) => values['Country'] = value,
        ),
      );
      button(638, 'Sign up');
      link(
        713,
        'Sign in',
        () => session.go(Screen.signIn),
        prefix: 'Already have an account? ',
      );
    } else if (screen == Screen.verifySignup || screen == Screen.verifyReset) {
      place(172, logo());
      heading(342, 'Verification');
      place(
        384,
        label(
          'SMS Verification code has been sent',
          size: 15,
          color: palette.muted,
          align: TextAlign.center,
        ),
      );
      place(
        434,
        label(
          context.preview ? '+880 18577 11111' : session.phone,
          size: 15,
          weight: FontWeight.w500,
          align: TextAlign.center,
        ),
      );
      place(
        501,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            code.length,
            (index) => SizedBox(
              width: 54,
              child: TextField(
                key: ValueKey('code-$index'),
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(1),
                ],
                onChanged: (text) {
                  code[index] = text;
                  if (text.isNotEmpty && index < code.length - 1) {
                    FocusScope.of(context).nextFocus();
                  }
                },
                decoration: InputDecoration(
                  hintText: '*',
                  hintStyle: TextStyle(fontSize: 23, color: palette.muted),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.line, width: 2),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      button(578, 'Next');
    } else if (screen == Screen.verified) {
      heading(346, 'Verification Successful');
      place(
        388,
        label(
          'Your verification code is successfully',
          size: 15,
          color: palette.muted,
          align: TextAlign.center,
        ),
      );
      button(454, 'Next');
    } else if (screen == Screen.forgot) {
      place(172, logo());
      heading(346, 'Forgot Password?');
      place(
        396,
        label(
          'Enter your phone number to receive a verification code.',
          size: 15,
          color: palette.muted,
          align: TextAlign.center,
        ),
        inset: 37,
      );
      input(496, 'Phone', keyboard: TextInputType.phone);
      button(572, 'Next');
    } else if (screen == Screen.changePassword) {
      place(96, logo());
      heading(268, 'Change Password');
      input(334, 'New Password', secret: true);
      input(410, 'Confirm Password', secret: true);
      button(486, 'Change Password');
      link(
        558,
        'Sign in',
        () => session.go(Screen.signIn, reset: true),
        prefix: 'Already have an account? ',
      );
    } else {
      place(
        198,
        GestureDetector(
          onTap: () => chooseSamplePhoto(context),
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Avatar(annette, size: 100, photo: session.profilePhoto),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: RoundAction(
                    Icons.add_rounded,
                    'Choose a profile photo',
                    () => chooseSamplePhoto(context),
                    size: 28,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      place(
        318,
        label(
          session.name,
          size: 18,
          weight: FontWeight.w600,
          align: TextAlign.center,
        ),
      );
      button(426, 'Next');
      place(
        502,
        label(
          'Complete your profile so that your friends can recognize you',
          size: 15,
          align: TextAlign.center,
          color: palette.muted,
        ),
        inset: 46,
      );
    }

    if (problem != null) {
      place(
        677,
        label(
          problem!,
          color: const Color(0xffd3434b),
          align: TextAlign.center,
        ),
      );
    }
    return ColoredBox(
      color: palette.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = math.max(
            constraints.maxHeight,
            isWelcome || screen == Screen.signUp ? 790.0 : 704.0,
          );
          return Stack(
            children: [
              SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: height,
                  child: Stack(clipBehavior: Clip.hardEdge, children: children),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: IgnorePointer(
                  child: StatusSpace(color: palette.dark ? Colors.white : ink),
                ),
              ),
              if (session.canBack && !context.preview && !isWelcome && !isEntry)
                Positioned(
                  top: 43,
                  left: 12,
                  child: glyph(
                    Icons.chevron_left_rounded,
                    'Back',
                    session.back,
                    color: foreground,
                    size: 25,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
