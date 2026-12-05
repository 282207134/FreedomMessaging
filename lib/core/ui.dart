import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'session.dart';

const brand = Color(0xff00bf6d);
const ink = Color(0xff1d1d35);
const greenGradient = LinearGradient(colors: [brand, Color(0xff6bce32)]);

class Palette {
  const Palette(this.appearance);
  final Appearance appearance;
  bool get dark => appearance.darkSurface;
  Color get surface => dark ? ink : Colors.white;
  Color get text => dark ? const Color(0xfff5fcf9) : ink;
  Color get muted => dark ? const Color(0xffb2b2bf) : const Color(0xff6e6e7e);
  Color get soft => dark ? const Color(0xff292941) : const Color(0xfff2faf7);
  Color get line => dark ? const Color(0xff33334b) : const Color(0xffeef2f0);
  Color get header => appearance.inkHeader ? ink : surface;
  Color get headerText =>
      appearance.inkHeader || appearance.greenHeader ? Colors.white : ink;
  BoxDecoration get headerDecoration => BoxDecoration(
    color: appearance.greenHeader ? null : header,
    gradient: appearance.greenHeader ? greenGradient : null,
    boxShadow: const [
      BoxShadow(color: Color(0x06006342), blurRadius: 24, offset: Offset(0, 6)),
    ],
  );
}

class FreedomScope extends InheritedNotifier<Session> {
  const FreedomScope({
    super.key,
    required Session session,
    required super.child,
    this.preview = false,
  }) : super(notifier: session);

  final bool preview;
  static FreedomScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FreedomScope>()!;

  static Session session(BuildContext context) => of(context).notifier!;
}

extension FreedomContext on BuildContext {
  Session get session => FreedomScope.session(this);
  Palette get palette => Palette(session.appearance);
  bool get preview => FreedomScope.of(this).preview;

  void notice(String message) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
}

Widget label(
  String text, {
  double size = 14,
  Color? color,
  FontWeight weight = FontWeight.w400,
  TextAlign? align,
  int? maxLines,
}) => Text(
  text,
  textAlign: align,
  maxLines: maxLines,
  overflow: maxLines == null ? null : TextOverflow.ellipsis,
  style: TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.35,
  ),
);

class DesignImage extends StatelessWidget {
  const DesignImage(
    this.name, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.fallback = const SizedBox.shrink(),
  });
  final String name;
  final double? width, height;
  final BoxFit fit;
  final Alignment alignment;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final path = 'assets/pixso/$name';
    if (name.endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        placeholderBuilder: (_) => fallback,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar(
    this.contact, {
    super.key,
    this.size = 56,
    this.online = false,
    this.photo,
  });
  final Contact contact;
  final double size;
  final bool online;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fallback = Center(
      child: label(
        contact.initials,
        size: size * .3,
        color: palette.muted,
        weight: FontWeight.w600,
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: ColoredBox(
                color: palette.soft,
                child: (photo ?? contact.photo).isEmpty
                    ? fallback
                    : DesignImage(
                        photo ?? contact.photo,
                        width: size,
                        height: size,
                        fallback: fallback,
                      ),
              ),
            ),
          ),
          if (online)
            Positioned(
              bottom: 0,
              right: -1,
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  color: const Color(0xff29c454),
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.surface, width: 3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> chooseSamplePhoto(BuildContext context) async {
  final session = context.session;
  final photo = await showModalBottomSheet<String>(
    context: context,
    builder: (modal) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final person in [annette, esther, albert, cody, guy])
              InkWell(
                onTap: () => Navigator.pop(modal, person.photo),
                child: Avatar(person),
              ),
          ],
        ),
      ),
    ),
  );
  if (context.mounted && photo != null) {
    session.update(() => session.profilePhoto = photo);
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.title,
    this.onPressed, {
    super.key,
    this.outline = false,
    this.height = 52,
    this.small = false,
    this.gradient = greenGradient,
  });
  final String title;
  final VoidCallback? onPressed;
  final bool outline, small;
  final double height;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: outline ? null : gradient,
      borderRadius: BorderRadius.circular(40),
      border: outline ? Border.all(color: brand) : null,
      boxShadow: outline || small
          ? null
          : const [
              BoxShadow(
                color: Color(0x19087949),
                offset: Offset(0, 16),
                blurRadius: 40,
              ),
            ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(40),
        onTap: onPressed,
        child: Container(
          alignment: Alignment.center,
          constraints: BoxConstraints(
            minHeight: height,
            minWidth: small ? 60 : 0,
          ),
          padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20),
          child: label(
            title,
            size: small ? 12 : 16,
            weight: FontWeight.w500,
            color: outline ? brand : Colors.white,
          ),
        ),
      ),
    ),
  );
}

Widget glyph(
  IconData icon,
  String hint,
  VoidCallback? press, {
  Color? color,
  double size = 22,
  double width = 40,
}) => SizedBox(
  width: width,
  height: 44,
  child: IconButton(
    tooltip: hint,
    onPressed: press,
    color: color,
    padding: EdgeInsets.zero,
    iconSize: size,
    icon: Icon(icon),
  ),
);

class RoundAction extends StatelessWidget {
  const RoundAction(
    this.icon,
    this.hint,
    this.onTap, {
    super.key,
    this.color = brand,
    this.foreground = Colors.white,
    this.size = 48,
    this.gradient = false,
  });
  final IconData icon;
  final String hint;
  final VoidCallback onTap;
  final Color color, foreground;
  final double size;
  final bool gradient;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: hint,
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: gradient ? null : color,
          gradient: gradient ? greenGradient : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Icon(icon, color: foreground, size: size * .45),
          ),
        ),
      ),
    ),
  );
}

class StatusSpace extends StatelessWidget {
  const StatusSpace({super.key, this.color = ink, this.height = 43});
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (context.preview) {
      return SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(left: 30, right: 15),
          child: Row(
            children: [
              label('9:41', color: color, weight: FontWeight.w600),
              const Spacer(),
              Icon(Icons.signal_cellular_alt_rounded, size: 15, color: color),
              const SizedBox(width: 3),
              Icon(Icons.wifi_rounded, size: 15, color: color),
              const SizedBox(width: 4),
              Icon(Icons.battery_full_rounded, size: 21, color: color),
            ],
          ),
        ),
      );
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: color == Colors.white
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: SizedBox(
        height: math.max(height, MediaQuery.paddingOf(context).top),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader(
    this.title, {
    super.key,
    this.leading,
    this.trailing = const [],
    this.bottom,
    this.subtitle,
    this.foreground,
    this.statusOnly = false,
  });
  final String title;
  final Widget? leading, bottom, subtitle;
  final List<Widget> trailing;
  final Color? foreground;
  final bool statusOnly;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = foreground ?? palette.headerText;
    return DecoratedBox(
      decoration: palette.headerDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusSpace(color: color),
          if (!statusOnly)
            Padding(
              padding: EdgeInsets.only(
                left: leading == null ? 24 : 12,
                right: 20,
              ),
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    ?leading,
                    Expanded(
                      child: subtitle == null
                          ? label(
                              title,
                              size: 20,
                              color: color,
                              weight: FontWeight.w700,
                              maxLines: 1,
                            )
                          : subtitle!,
                    ),
                    ...trailing,
                  ],
                ),
              ),
            ),
          ?bottom,
          if (bottom == null && !statusOnly) const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class NavBar extends StatelessWidget {
  const NavBar(this.index, {super.key});
  final int index;

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final palette = context.palette;
    const screens = [Screen.chats, Screen.people, Screen.calls, Screen.profile];
    const titles = ['Chats', 'People', 'Calls', 'Profile'];
    const icons = [
      Icons.chat_bubble_rounded,
      Icons.group_rounded,
      Icons.call_rounded,
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0b127754),
            blurRadius: 22,
            offset: Offset(0, -7),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: List.generate(
                screens.length,
                (i) => Expanded(
                  child: InkWell(
                    onTap: () => session.go(screens[i], reset: true),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (i == 3)
                          Avatar(annette, size: 28, photo: session.profilePhoto)
                        else
                          SizedBox(
                            height: 28,
                            child: Center(
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    icons[i],
                                    size: 22,
                                    color: i == index
                                        ? brand
                                        : const Color(0xffb4b4bd),
                                  ),
                                  if (i == 0)
                                    Positioned(
                                      right: -6,
                                      top: -2,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: const Color(0xffff4848),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: palette.surface,
                                          ),
                                        ),
                                        child: label(
                                          '3',
                                          size: 8,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 4),
                        label(
                          titles[i],
                          size: 12,
                          color: i == index ? palette.text : palette.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Field extends StatelessWidget {
  const Field(
    this.hint, {
    super.key,
    this.controller,
    this.initial,
    this.onChanged,
    this.onSubmitted,
    this.keyboard,
    this.error,
    this.obscure = false,
    this.prefix,
    this.suffix,
    this.focusNode,
    this.autofocus = false,
    this.fill,
    this.height = 52,
  });
  final String hint;
  final TextEditingController? controller;
  final String? initial, error;
  final ValueChanged<String>? onChanged, onSubmitted;
  final TextInputType? keyboard;
  final bool obscure, autofocus;
  final Widget? prefix, suffix;
  final FocusNode? focusNode;
  final Color? fill;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final control = TextFormField(
      controller: controller,
      initialValue: controller == null ? initial : null,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      keyboardType: keyboard,
      obscureText: obscure,
      focusNode: focusNode,
      autofocus: autofocus,
      style: TextStyle(color: palette.text, fontSize: 15),
      validator: error == null
          ? null
          : (value) => (value ?? '').trim().isEmpty ? error : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: palette.muted, fontSize: 15),
        filled: true,
        fillColor: fill ?? palette.soft,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: (height - 22) / 2,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide.none,
        ),
        constraints: BoxConstraints(minHeight: height),
        isDense: true,
        prefixIcon: prefix,
        suffixIcon: suffix,
      ),
    );
    return control;
  }
}

class DesignKeyboard extends StatelessWidget {
  const DesignKeyboard({super.key, this.onKey, this.number = false});
  final ValueChanged<String>? onKey;
  final bool number;

  @override
  Widget build(BuildContext context) {
    final dark = context.palette.dark;
    final rows = number
        ? const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['+', '0', '⌫'],
          ]
        : const [
            ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
            ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
            ['⇧', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', '⌫'],
            ['123', 'space', 'Go'],
          ];
    return ColoredBox(
      color: dark ? const Color(0xff3c3c42) : const Color(0xffd2d5dd),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(3, 8, 3, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...rows.map(
              (row) => SizedBox(
                height: 54,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: row
                      .map(
                        (key) => Flexible(
                          flex: key == 'space' ? 5 : 1,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 3,
                            ),
                            child: Material(
                              color: key == 'Go'
                                  ? const Color(0xff1879fb)
                                  : dark
                                  ? const Color(0xff65656b)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(5),
                              child: InkWell(
                                onTap: onKey == null ? null : () => onKey!(key),
                                child: Center(
                                  child: label(
                                    key,
                                    size: number
                                        ? 23
                                        : key.length > 1
                                        ? 13
                                        : 19,
                                    color: dark || key == 'Go'
                                        ? Colors.white
                                        : ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            if (!number)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      Icons.emoji_emotions_outlined,
                      color: dark ? Colors.white70 : ink,
                      size: 25,
                    ),
                    Icon(
                      Icons.mic_none_rounded,
                      color: dark ? Colors.white70 : ink,
                      size: 25,
                    ),
                  ],
                ),
              )
            else
              const SizedBox(height: 44),
          ],
        ),
      ),
    );
  }
}
