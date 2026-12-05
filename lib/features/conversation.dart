import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/session.dart';
import '../core/ui.dart';

const _emoji = [
  '😀',
  '😃',
  '😄',
  '😁',
  '😆',
  '😅',
  '😂',
  '🤣',
  '😊',
  '🙂',
  '🙃',
  '😉',
  '😍',
  '🥰',
  '😘',
  '😋',
  '😛',
  '😎',
  '🥲',
  '😇',
  '🤩',
  '🥳',
  '🤗',
  '🤔',
  '😴',
  '😮',
  '😢',
  '😭',
  '😠',
  '🤯',
  '👍',
  '👏',
  '🙏',
  '❤️',
  '💚',
  '🎉',
];
const _languages = [
  'Bengali',
  'English',
  'Chinese',
  'Hindi',
  'Spanish',
  'French',
  'Russian',
  'Arabic',
  'Portuguese',
  'Urdu',
  'Swahili',
  'Tamil',
  'Turkish',
  'Marathi',
];

String galleryAsset(int index) => 'gallery-${index + 1}.jpg';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen(this.screen, {super.key});
  final Screen screen;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _compose = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();
  int? _playing;
  bool _entered = false;
  String _forwardQuery = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entered) return;
    _entered = true;
    _compose.text = context.session.draft;
    if (context.preview &&
        (widget.screen == Screen.typing ||
            widget.screen == Screen.attachment)) {
      _compose.text = 'Hello Abdullah';
    }
    if (!context.preview ||
        [Screen.typing, Screen.attachment].contains(widget.screen)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
      });
    }
  }

  @override
  void dispose() {
    _compose.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send({bool voice = false}) {
    final session = context.session;
    session.draft = _compose.text;
    session.send(voice: voice);
    _compose.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _header() {
    final session = context.session;
    final palette = context.palette;
    final who = session.contact;
    final color = palette.headerText;
    return ScreenHeader(
      '',
      leading: glyph(
        Icons.chevron_left_rounded,
        'Back',
        session.back,
        size: 24,
        width: 40,
        color: color,
      ),
      subtitle: Row(
        children: [
          Avatar(who, size: 40, online: who.online),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(
                  who.name,
                  size: 16,
                  color: color,
                  weight: FontWeight.w600,
                  maxLines: 1,
                ),
                label(
                  who.online ? 'Online' : 'Active 3m ago',
                  size: 12,
                  color: color.withValues(alpha: .72),
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
      trailing: [
        glyph(
          Icons.call_outlined,
          'Audio call',
          () => session.call(who),
          width: 35,
          color: color == ink ? brand : color,
        ),
        glyph(
          Icons.videocam_outlined,
          'Video call',
          () => session.call(who, video: true),
          width: 35,
          color: color == ink ? brand : color,
        ),
      ],
    );
  }

  Widget _translation() {
    final session = context.session;
    final palette = context.palette;
    return SizedBox(
      height: 70,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => session.update(
                  () => session.translate = !session.translate,
                ),
                child: label(
                  session.translate
                      ? '${session.language} Translating'
                      : 'Translation off',
                  size: 18,
                  weight: FontWeight.w600,
                  maxLines: 1,
                ),
              ),
            ),
            InkWell(
              onTap: () => session.go(Screen.language),
              borderRadius: BorderRadius.circular(32),
              child: Container(
                padding: const EdgeInsets.only(left: 8, top: 7, bottom: 7),
                child: Row(
                  children: [
                    label(
                      'To ${session.language}',
                      size: 14,
                      color: palette.text,
                      maxLines: 1,
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.expand_more_rounded,
                      color: palette.muted,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _voice(int index, Message message) {
    final palette = context.palette;
    final color = message.mine ? Colors.white : palette.text;
    final playing = _playing == index;
    return InkWell(
      onTap: () => setState(() => _playing = playing ? null : index),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            playing
                ? Icons.pause_circle_filled
                : Icons.play_circle_fill_rounded,
            size: 24,
            color: color,
          ),
          const SizedBox(width: 9),
          Row(
            children: List.generate(
              27,
              (i) => Container(
                height: 2,
                width: 2,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .75),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          label(message.text, size: 10, color: color),
        ],
      ),
    );
  }

  Widget _bubble(int index, Message message) {
    final palette = context.palette;
    final session = context.session;
    final width = MediaQuery.sizeOf(context).width;
    final maxWidth = (width > 440 ? 440 : width) * .72;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, message.mine ? 30 : 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: message.mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!message.mine) ...[
            Avatar(session.contact, size: 24),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: message.mine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onLongPress: () {
                    session.messageIndex = index;
                    session.go(Screen.editMessage);
                  },
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: message.mine ? greenGradient : null,
                        color: message.mine ? null : palette.soft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: message.image == null ? 16 : 4,
                        vertical: message.image == null ? 8 : 0,
                      ),
                      child: message.image != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: AspectRatio(
                                aspectRatio: 1.6,
                                child: DesignImage(message.image!),
                              ),
                            )
                          : message.voice
                          ? _voice(index, message)
                          : label(
                              message.text,
                              color: message.mine ? Colors.white : palette.text,
                            ),
                    ),
                  ),
                ),
                if (!message.mine && session.translate)
                  Padding(
                    padding: const EdgeInsets.only(left: 13, top: 4),
                    child: label(
                      'Urdu to ${session.language}',
                      size: 10,
                      color: palette.muted,
                    ),
                  ),
                if (message.reaction != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: label(message.reaction!, size: 19),
                  ),
              ],
            ),
          ),
          if (message.mine)
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 5, top: 11),
              child: Icon(
                Icons.check_circle_rounded,
                color: message.voice ? palette.line : brand,
                size: 13,
              ),
            ),
        ],
      ),
    );
  }

  Widget _thread() {
    final session = context.session;
    final messages = session.messages;
    final isMedia = [
      Screen.mediaMessage,
      Screen.language,
      Screen.typing,
      Screen.attachment,
    ].contains(widget.screen);
    final display = isMedia && context.preview && messages.length == 5
        ? [
            ...messages.take(3),
            const Message('', mine: true, image: 'chat-video.jpg'),
            ...messages.skip(3),
          ]
        : messages;
    return Scrollbar(
      controller: _scroll,
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.only(top: 24, bottom: 17),
        children: [
          for (var i = 0; i < display.length; i++) _bubble(i, display[i]),
          if (context.preview && !isMedia)
            Padding(
              padding: const EdgeInsets.only(right: 53, bottom: 2),
              child: label('😀', size: 27, align: TextAlign.end),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: label(
              '20 December 2020',
              size: 10,
              color: context.palette.muted,
              align: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _composer() {
    final session = context.session;
    final palette = context.palette;
    return SafeArea(
      top: false,
      child: Container(
        color: palette.surface,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
        child: Row(
          children: [
            glyph(
              Icons.mic_none_rounded,
              'Send demo voice message',
              () => _send(voice: true),
              color: brand,
              size: 17,
              width: 27,
            ),
            Expanded(
              child: Field(
                'Type message',
                controller: _compose,
                focusNode: _focus,
                height: 44,
                onChanged: (text) => session.draft = text,
                onSubmitted: (_) => _send(),
                prefix: glyph(
                  Icons.emoji_emotions_outlined,
                  'Emoji',
                  () {
                    _focus.unfocus();
                    session.go(Screen.emoji);
                  },
                  color: palette.muted,
                  size: 18,
                  width: 32,
                ),
                suffix: ListenableBuilder(
                  listenable: _compose,
                  builder: (context, child) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      glyph(
                        Icons.attach_file_rounded,
                        'Attachments',
                        () {
                          _focus.unfocus();
                          session.go(Screen.attachment);
                        },
                        color: palette.muted,
                        size: 18,
                        width: 27,
                      ),
                      if (_compose.text.trim().isEmpty || context.preview)
                        glyph(
                          Icons.photo_camera_outlined,
                          'Open camera',
                          () => session.go(Screen.camera),
                          color: palette.muted,
                          size: 18,
                          width: 30,
                        )
                      else
                        glyph(
                          Icons.send_rounded,
                          'Send message',
                          () => _send(),
                          color: brand,
                          size: 19,
                          width: 34,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _attachments() {
    final session = context.session;
    final palette = context.palette;
    return Material(
      color: palette.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children:
              [
                    (
                      Icons.insert_drive_file_outlined,
                      'Document',
                      () {
                        session.draft = 'Demo document.pdf';
                        session.send();
                        session.back();
                      },
                    ),
                    (
                      Icons.collections_outlined,
                      'Gallery',
                      () {
                        session.gallerySelection.clear();
                        session.go(Screen.gallery);
                      },
                    ),
                    (
                      Icons.mic_none,
                      'Audio',
                      () {
                        session.send(voice: true);
                        session.back();
                      },
                    ),
                    (
                      Icons.videocam_outlined,
                      'Video',
                      () => session.go(Screen.camera),
                    ),
                  ]
                  .map(
                    (action) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RoundAction(
                          action.$1,
                          action.$2,
                          action.$3,
                          size: 32,
                          gradient: true,
                        ),
                        const SizedBox(height: 6),
                        label(action.$2, size: 11, color: palette.muted),
                      ],
                    ),
                  )
                  .toList(),
        ),
      ),
    );
  }

  Widget _emojiPanel() => Container(
    color: context.palette.soft,
    padding: const EdgeInsets.fromLTRB(24, 15, 24, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label('Smileys & People', size: 13, weight: FontWeight.w600),
        const SizedBox(height: 10),
        for (var i = 0; i < _emoji.length; i += 9)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _emoji
                .skip(i)
                .take(9)
                .map(
                  (emoji) => InkWell(
                    onTap: () {
                      final session = context.session;
                      session.draft = _compose.text + emoji;
                      _compose.text = session.draft;
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: label(emoji, size: 23),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    ),
  );

  Widget _panel(String title, Widget child, {Widget? right}) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                glyph(
                  Icons.close,
                  'Close',
                  context.session.back,
                  color: palette.muted,
                ),
                Expanded(
                  child: label(
                    title,
                    size: 17,
                    weight: FontWeight.w600,
                    align: TextAlign.center,
                  ),
                ),
                right ?? const SizedBox(width: 40),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _overlay(Widget child, {double height = .58}) => Positioned.fill(
    child: Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: context.session.back,
            child: const ColoredBox(color: Color(0x650b0b1e)),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            widthFactor: 1,
            heightFactor: height,
            child: child,
          ),
        ),
      ],
    ),
  );

  Widget _language() {
    final session = context.session;
    final palette = context.palette;
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: session.back,
              behavior: HitTestBehavior.opaque,
            ),
          ),
          Positioned(
            top: 175,
            right: 24,
            bottom: 106,
            width: 128,
            child: Material(
              color: palette.surface,
              elevation: 7,
              shadowColor: const Color(0x22001528),
              child: Scrollbar(
                child: ListView(
                  primary: true,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  children: [
                    for (final name in _languages)
                      InkWell(
                        onTap: () {
                          session.update(() => session.language = name);
                          session.back();
                        },
                        child: Container(
                          height: 36,
                          alignment: Alignment.centerLeft,
                          margin: const EdgeInsets.only(right: 24),
                          padding: const EdgeInsets.only(left: 16),
                          decoration: BoxDecoration(
                            gradient: name == session.language
                                ? greenGradient
                                : null,
                            border: Border(
                              bottom: BorderSide(color: palette.line),
                            ),
                          ),
                          child: label(
                            name,
                            size: 12,
                            color: name == session.language
                                ? Colors.white
                                : palette.muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gallery() {
    final session = context.session;
    final picked = session.gallerySelection;
    return _panel(
      'All Photos',
      LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth - 48;
          final left = (width - 8) * .49;
          final right = width - left - 8;

          Widget photo(int index, double width, double height) {
            final selected = picked.contains(index);
            return InkWell(
              onTap: () {
                session.update(() {
                  if (!picked.add(index)) picked.remove(index);
                });
              },
              child: SizedBox(
                width: width,
                height: height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: DesignImage(
                        galleryAsset(index),
                        fallback: ColoredBox(color: context.palette.soft),
                      ),
                    ),
                    if (selected)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: const Icon(
                            Icons.check_circle,
                            color: brand,
                            size: 22,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      photo(0, left, 226),
                      const SizedBox(height: 8),
                      photo(3, left, 155),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      photo(1, right, 109),
                      const SizedBox(height: 8),
                      photo(2, right, 109),
                      const SizedBox(height: 8),
                      photo(4, right, 155),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var index = 5; index < 8; index++)
                    photo(index, (width - 16) / 3, 104),
                ],
              ),
            ],
          );
        },
      ),
      right: glyph(
        Icons.send_rounded,
        'Send selected photos',
        picked.isEmpty
            ? null
            : () {
                final oldDraft = session.draft;
                for (final index in picked) {
                  session.draft = '';
                  session.send(image: galleryAsset(index));
                }
                session.draft = oldDraft;
                picked.clear();
                session.back();
                if (session.screen == Screen.attachment) session.back();
              },
        color: brand,
      ),
    );
  }

  Widget _messageActions() {
    final session = context.session;
    final index = session.messageIndex ?? 1;
    final item = session.messages[index];
    return Material(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _emoji
                    .take(7)
                    .map(
                      (emoji) => InkWell(
                        onTap: () {
                          session.update(
                            () => session.messages[index] = item.update(
                              reaction: emoji,
                            ),
                          );
                          session.back();
                        },
                        child: label(emoji, size: 25),
                      ),
                    )
                    .toList(),
              ),
            ),
            for (final action in [
              (
                Icons.forward_rounded,
                'Forward',
                () => session.go(Screen.forward),
              ),
              (
                Icons.copy_outlined,
                'Copy',
                () {
                  Clipboard.setData(ClipboardData(text: item.text));
                  session.back();
                  context.notice('Message copied');
                },
              ),
              (
                Icons.edit_outlined,
                'Edit',
                () async {
                  var updated = item.text;
                  final text = await showDialog<String>(
                    context: context,
                    builder: (modal) => AlertDialog(
                      title: const Text('Edit message'),
                      content: TextFormField(
                        initialValue: item.text,
                        onChanged: (value) => updated = value,
                        autofocus: true,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(modal),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(modal, updated.trim()),
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  );
                  if (!mounted || text == null || text.isEmpty) return;
                  session.update(
                    () => session.messages[index] = item.update(text: text),
                  );
                  session.back();
                },
              ),
              (
                Icons.delete_outline_rounded,
                'Remove',
                () {
                  session.update(() => session.messages.removeAt(index));
                  session.back();
                },
              ),
            ])
              if ((action.$2 != 'Edit' && action.$2 != 'Remove') ||
                  item.mine && item.image == null)
                ListTile(
                  leading: Icon(action.$1),
                  title: Text(action.$2),
                  onTap: action.$3,
                ),
          ],
        ),
      ),
    );
  }

  Widget _forward() {
    final session = context.session;
    final palette = context.palette;
    final message = session.selectedMessage ?? session.messages[1];
    final recipients = [
      jenny,
      esther,
      ralph,
      jacob,
      leslie,
      albert,
      wade,
      cody,
    ];
    return ColoredBox(
      color: palette.surface,
      child: Column(
        children: [
          ScreenHeader(
            'Send to',
            trailing: [
              glyph(
                Icons.close_rounded,
                'Close forwarding',
                session.back,
                color: palette.headerText,
                width: 28,
              ),
            ],
            bottom: Padding(
              padding: const EdgeInsets.fromLTRB(24, 2, 24, 16),
              child: Field(
                'Search',
                height: 44,
                onChanged: (value) => setState(() => _forwardQuery = value),
                prefix: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: palette.muted,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
              children: [
                for (int i = 0; i < recipients.length; i++) ...[
                  if (_forwardQuery.isEmpty && (i == 0 || i == 3))
                    Padding(
                      padding: const EdgeInsets.only(top: 14, bottom: 10),
                      child: label(
                        i == 0 ? 'Recents' : 'Connections',
                        size: 15,
                        color: palette.muted,
                      ),
                    ),
                  if (recipients[i].name.toLowerCase().contains(
                    _forwardQuery.trim().toLowerCase(),
                  ))
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 6),
                      leading: Avatar(
                        recipients[i],
                        size: 48,
                        online: i == 1 || i == 4,
                      ),
                      title: label(
                        context.preview ? 'Jenny Wilson' : recipients[i].name,
                        size: 15,
                        weight: FontWeight.w500,
                      ),
                      trailing: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: palette.soft,
                          foregroundColor: palette.muted,
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () {
                          final who = recipients[i];
                          session.update(
                            () => session
                                .messagesFor(who)
                                .add(
                                  Message(
                                    message.text,
                                    mine: true,
                                    image: message.image,
                                    voice: message.voice,
                                  ),
                                ),
                          );
                          session.back();
                          if (session.screen == Screen.editMessage) {
                            session.back();
                          }
                          context.notice('Forwarded to ${who.name}');
                        },
                        child: const Text('Send'),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = widget.screen;
    if (screen == Screen.camera) return const CameraScreen();
    if (screen == Screen.forward) return _forward();
    return Stack(
      children: [
        Column(
          children: [
            _header(),
            _translation(),
            Expanded(child: _thread()),
            _composer(),
            if (screen == Screen.attachment) _attachments(),
            if (screen == Screen.emoji) _emojiPanel(),
            if (context.preview &&
                (screen == Screen.typing || screen == Screen.attachment))
              const DesignKeyboard(),
          ],
        ),
        if (screen == Screen.language) _language(),
        if (screen == Screen.gallery || screen == Screen.gallerySelected)
          _overlay(_gallery(), height: .67),
        if (screen == Screen.editMessage)
          Positioned.fill(
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: context.session.back,
                    child: const ColoredBox(color: Color(0x701d1d35)),
                  ),
                ),
                Align(
                  alignment: const Alignment(0, .28),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _messageActions(),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  bool flash = false;
  bool reversed = false;

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: ink,
          child: Transform.flip(
            flipX: reversed,
            child: const DesignImage(
              'camera.jpg',
              alignment: Alignment(.25, 0),
            ),
          ),
        ),
        Column(
          children: [
            const StatusSpace(color: Colors.white),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  glyph(
                    Icons.close_rounded,
                    'Close camera',
                    session.back,
                    color: Colors.white,
                  ),
                  glyph(
                    flash ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    'Flash',
                    () => setState(() => flash = !flash),
                    color: Colors.white,
                  ),
                ],
              ),
            ),
            const Spacer(),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    glyph(
                      Icons.photo_library_outlined,
                      'Gallery',
                      () => session.go(Screen.gallery),
                      color: Colors.white,
                    ),
                    RoundAction(
                      Icons.camera_alt_rounded,
                      'Send demo photo',
                      () {
                        session.send(image: 'camera.jpg');
                        session.back();
                        if (session.screen == Screen.attachment) session.back();
                      },
                      size: 64,
                      color: Colors.white,
                      foreground: ink,
                    ),
                    glyph(
                      Icons.cameraswitch_outlined,
                      'Switch preview',
                      () => setState(() => reversed = !reversed),
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
