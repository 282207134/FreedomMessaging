import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen(this.screen, {super.key});
  final Screen screen;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _changes = <String, String>{};

  Widget _profilePhoto({bool edit = false}) {
    final session = context.session;
    return Padding(
      padding: const EdgeInsets.only(top: 34, bottom: 41),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: context.palette.soft,
                      spreadRadius: 16,
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: Avatar(annette, size: 100, photo: session.profilePhoto),
              ),
              if (edit)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: RoundAction(
                    Icons.camera_alt_outlined,
                    'Change profile photo',
                    () => chooseSamplePhoto(context),
                    size: 28,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          label(session.name, size: 18, weight: FontWeight.w600),
        ],
      ),
    );
  }

  Widget _dataRow(String title, String value, {VoidCallback? onTap}) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.line)),
        ),
        child: Row(
          children: [
            Expanded(child: label(title, size: 15, color: palette.muted)),
            Flexible(
              child: label(
                value,
                size: 15,
                color: palette.text,
                weight: FontWeight.w500,
                align: TextAlign.right,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 12),
              Icon(Icons.chevron_right, size: 19, color: palette.muted),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _profile() {
    final session = context.session;
    return [
      _profilePhoto(),
      _dataRow('User ID', '@annette.me'),
      _dataRow('Location', session.address),
      _dataRow('Phone', session.phone),
      _dataRow('Email Address', session.email),
      const SizedBox(height: 22),
      Align(
        alignment: Alignment.centerRight,
        child: ActionButton(
          'Edit profile',
          () => session.go(Screen.editProfile),
          small: true,
          height: 34,
        ),
      ),
    ];
  }

  List<Widget> _edit() {
    final session = context.session;
    final palette = context.palette;
    return [
      _profilePhoto(edit: true),
      for (final (key, text, type) in [
        ('Name', session.name, TextInputType.name),
        ('Email', session.email, TextInputType.emailAddress),
        ('Phone', session.phone, TextInputType.phone),
        ('Address', session.address, TextInputType.streetAddress),
        ('Old Password', '', TextInputType.visiblePassword),
        ('New Password', '', TextInputType.visiblePassword),
      ])
        SizedBox(
          height: 68,
          child: Row(
            children: [
              Expanded(flex: 4, child: label(key, weight: FontWeight.w500)),
              Expanded(
                flex: 5,
                child: Field(
                  key,
                  initial: text,
                  keyboard: type,
                  obscure: key.endsWith('Password'),
                  onChanged: (text) => _changes[key] = text,
                  height: 42,
                  fill: palette.soft,
                ),
              ),
            ],
          ),
        ),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(onPressed: session.back, child: const Text('Cancel')),
          const SizedBox(width: 12),
          ActionButton(
            'Save Update',
            () {
              final name = _changes['Name']?.trim();
              final email = _changes['Email']?.trim();
              final nextPassword = _changes['New Password'];
              if (name == '' ||
                  email != null && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
                context.notice('Enter a name and a valid email address.');
                return;
              }
              if (nextPassword != null &&
                  nextPassword.isNotEmpty &&
                  (nextPassword.length < 6 ||
                      (_changes['Old Password'] ?? '').isEmpty)) {
                context.notice(
                  'Enter your old password and at least six new characters.',
                );
                return;
              }
              session.update(() {
                session.name = name ?? session.name;
                session.email = email ?? session.email;
                session.address =
                    _changes['Address']?.trim() ?? session.address;
                session.phone = _changes['Phone']?.trim() ?? session.phone;
              });
              session.back();
            },
            small: true,
            height: 36,
          ),
        ],
      ),
    ];
  }

  Widget _setting(
    IconData icon,
    String title,
    VoidCallback action, {
    Widget? trailing,
  }) {
    final palette = context.palette;
    return SizedBox(
      height: 64,
      child: InkWell(
        onTap: action,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.soft,
              ),
              child: Icon(icon, color: brand, size: 19),
            ),
            const SizedBox(width: 16),
            Expanded(child: label(title, size: 16)),
            trailing ?? Icon(Icons.chevron_right, color: palette.muted),
          ],
        ),
      ),
    );
  }

  Widget _toggle(bool value, ValueChanged<bool> update) => Transform.scale(
    scale: .78,
    alignment: Alignment.centerRight,
    child: Switch(value: value, onChanged: update, activeTrackColor: brand),
  );

  Future<void> _appearance() async {
    final session = context.session;
    final selected = await showModalBottomSheet<Appearance>(
      context: context,
      builder: (modal) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label('Appearance', size: 20, weight: FontWeight.w700),
              const SizedBox(height: 10),
              for (final theme in Appearance.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(theme.title),
                  trailing: theme == session.appearance
                      ? const Icon(Icons.check, color: brand)
                      : null,
                  onTap: () => Navigator.pop(modal, theme),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    session.update(() => session.appearance = selected);
  }

  List<Widget> _settings() {
    final session = context.session;
    void darken(bool dark) => session.update(() {
      final green = session.appearance.greenHeader;
      session.appearance = dark
          ? (green ? Appearance.darkGreen : Appearance.dark)
          : (green ? Appearance.lightGreen : Appearance.light);
    });

    void chatHead(bool value) =>
        session.update(() => session.showChatHead = value);
    void activity(bool value) =>
        session.update(() => session.activeStatus = value);

    return [
      const SizedBox(height: 27),
      _setting(
        Icons.dark_mode_outlined,
        'Dark mood',
        _appearance,
        trailing: _toggle(session.appearance.darkSurface, darken),
      ),
      _setting(
        Icons.chat_bubble_outline,
        'Show chat head',
        () => chatHead(!session.showChatHead),
        trailing: _toggle(session.showChatHead, chatHead),
      ),
      _setting(
        Icons.online_prediction_rounded,
        'Active status',
        () => activity(!session.activeStatus),
        trailing: _toggle(session.activeStatus, activity),
      ),
      _setting(
        Icons.lock_outline_rounded,
        'Privacy policy',
        () => session.go(Screen.privacy),
      ),
      _setting(
        Icons.help_outline_rounded,
        'Help',
        () => session.go(Screen.help),
      ),
      _setting(Icons.info_outline, 'About us', () => session.go(Screen.about)),
      _setting(Icons.logout_rounded, 'Log out', () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (modal) => AlertDialog(
            title: const Text('Log out?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(modal, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(modal, true),
                child: const Text('Log out'),
              ),
            ],
          ),
        );
        if (mounted && confirm == true) session.go(Screen.entry, reset: true);
      }),
    ];
  }

  List<Widget> _privacy() {
    final session = context.session;
    return [
      const SizedBox(height: 25),
      label('Who can see my Info', size: 18, weight: FontWeight.w500),
      const SizedBox(height: 12),
      Text(
        'If you don’t share your last seen, you won’t be able to see other people’s last seen',
        style: TextStyle(
          fontSize: 14,
          height: 1.7,
          color: context.palette.muted,
        ),
      ),
      const SizedBox(height: 24),
      for (final item in session.privacy.entries)
        _dataRow(
          item.key,
          item.value,
          onTap: () async {
            final audience = await showDialog<String>(
              context: context,
              builder: (modal) => SimpleDialog(
                title: Text(item.key),
                children: [
                  for (final option in ['Everyone', 'My contact', 'Nobody'])
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(modal, option),
                      child: Text(option),
                    ),
                ],
              ),
            );
            if (mounted && audience != null) {
              session.update(() => session.privacy[item.key] = audience);
            }
          },
        ),
      _dataRow(
        'Blocked persons',
        '${session.blocked.length} Persons',
        onTap: () => session.go(Screen.blocked),
      ),
    ];
  }

  List<Widget> _blocked() {
    final session = context.session;
    return [
      const SizedBox(height: 16),
      if (session.blocked.isEmpty)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text('No blocked people'),
        ),
      for (final who in session.blocked)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Avatar(who, size: 48),
              const SizedBox(width: 16),
              Expanded(child: label(who.name, size: 15)),
              ActionButton(
                'Unblock',
                () => session.update(() => session.blocked.remove(who)),
                outline: true,
                small: true,
                height: 32,
              ),
            ],
          ),
        ),
    ];
  }

  List<Widget> _help() => [
    const SizedBox(height: 42),
    label('FAQ', size: 18, weight: FontWeight.w500),
    const SizedBox(height: 24),
    for (final (question, answer) in const [
      (
        'How to use freedom app?',
        'Open Chats, People, Calls or Profile at the bottom of the app.',
      ),
      (
        'How to change my password?',
        'Open Profile, then Edit Profile to try the local password form.',
      ),
      (
        'How to select voice language?',
        'Use the language selector inside a conversation or call.',
      ),
      ('Can I log out of freedom?', 'Open Profile → Settings → Log out.'),
      (
        'Auto translate is working?',
        'The language selector and translation labels are available for this demo.',
      ),
      (
        'Is it translating voice in this app?',
        'Voice and translation controls show the design with sample content.',
      ),
      (
        'How to add people in freedom?',
        'Open People and tap the green add button.',
      ),
      (
        'Can I add any person from contacts?',
        'Choose a person from the sample address book or type a number.',
      ),
      (
        'How will I do black mood screens?',
        'Switch on Dark mood in Settings. Tap the row to choose a header color.',
      ),
    ].reversed)
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Material(
          borderRadius: BorderRadius.circular(22),
          color: context.palette.soft,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => showDialog<void>(
              context: context,
              builder: (modal) => AlertDialog(
                title: Text(question),
                content: Text(answer),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(modal),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
            child: SizedBox(
              height: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: label(question, size: 14, maxLines: 1)),
                    const Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
  ];

  List<Widget> _about() => [
    const SizedBox(height: 34),
    label('Know about freedom app', size: 18, weight: FontWeight.w500),
    const SizedBox(height: 20),
    ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 2,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DesignImage('about.jpg'),
            Center(
              child: RoundAction(
                Icons.play_arrow_rounded,
                'About Freedom',
                () => showDialog<void>(
                  context: context,
                  builder: (modal) => AlertDialog(
                    title: const Text('About Freedom'),
                    content: const Text(
                      'Find people, start a chat and choose the language you want to see.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(modal),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
                size: 40,
                gradient: true,
              ),
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 24),
    Text(
      'Freedom brings conversations, contacts and calls together. Start a conversation '
      'from Chats or People, then share text, reactions and photos. The language selector '
      'keeps your current language visible while you browse the conversation.',
      style: TextStyle(fontSize: 14, height: 1.7, color: context.palette.muted),
    ),
    const SizedBox(height: 23),
    label('Chatting', size: 18, weight: FontWeight.w500),
    const SizedBox(height: 12),
    Text(
      'Find a person from your list or search by name. Open a conversation to send '
      'a message, share a photo or read previous messages.\n\n'
      'You can also preview an audio call or a group video call from the conversation.',
      style: TextStyle(fontSize: 14, height: 1.7, color: context.palette.muted),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final palette = context.palette;
    final screen = widget.screen;
    final (title, content) = switch (screen) {
      Screen.profile => ('Profile', _profile()),
      Screen.editProfile => ('Edit Profile', _edit()),
      Screen.settings => ('Settings', _settings()),
      Screen.privacy => ('Privacy', _privacy()),
      Screen.blocked => ('Blocked', _blocked()),
      Screen.help => ('Help', _help()),
      _ => ('About us', _about()),
    };
    return Column(
      children: [
        ScreenHeader(
          title,
          leading: screen == Screen.profile
              ? null
              : glyph(
                  Icons.chevron_left_rounded,
                  'Back',
                  session.back,
                  color: palette.headerText,
                  size: 25,
                ),
          trailing: screen == Screen.profile
              ? [
                  glyph(
                    Icons.settings_outlined,
                    'Settings',
                    () => session.go(Screen.settings),
                    color: palette.headerText,
                    width: 28,
                  ),
                ]
              : const [],
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            children: content,
          ),
        ),
        if (screen != Screen.editProfile) const NavBar(3),
      ],
    );
  }
}
