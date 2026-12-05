import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/ui.dart';

const _chatPages = {
  Screen.chats,
  Screen.active,
  Screen.selectPeople,
  Screen.chatSearch,
  Screen.chatKeyboard,
  Screen.chatResults,
};
const _callPages = {Screen.calls, Screen.callSearch, Screen.callResults};
const _invitePages = {Screen.addPeople, Screen.addPeopleNumber};
const _resultPages = {
  Screen.chatResults,
  Screen.peopleResults,
  Screen.callResults,
};
const _keyboardPages = {
  Screen.chatKeyboard,
  Screen.chatResults,
  Screen.peopleKeyboard,
  Screen.peopleResults,
  Screen.callSearch,
  Screen.callResults,
  Screen.addPeople,
  Screen.addPeopleNumber,
};

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen(this.screen, {super.key});
  final Screen screen;

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  late final TextEditingController _query;
  Set<Contact> get _selected => context.session.selectedPeople;

  bool get chats => _chatPages.contains(widget.screen);
  bool get calls => _callPages.contains(widget.screen);
  bool get invite => _invitePages.contains(widget.screen);
  bool get select => widget.screen == Screen.selectPeople;
  bool get browse => [
    Screen.chats,
    Screen.active,
    Screen.people,
    Screen.calls,
  ].contains(widget.screen);
  bool get active => widget.screen == Screen.active;
  String get title => chats
      ? 'Chats'
      : calls
      ? 'Calls'
      : invite
      ? 'Add People'
      : 'People';

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(
      text: switch (widget.screen) {
        Screen.chatKeyboard || Screen.peopleKeyboard => 'Flo',
        Screen.chatResults || Screen.peopleResults => 'Robert',
        Screen.callResults => 'Robert',
        Screen.addPeopleNumber => '(406) 555-0120',
        _ => '',
      },
    )..addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Contact> get _matches {
    final query = _query.text.toLowerCase().trim();
    final candidates = calls
        ? [...callHistory, robert, theresa, bessie, jerome]
        : [
            ...recentChats,
            ...activeChats,
            ...addressBook,
            bessie,
            ...context.session.addedContacts,
          ];
    return candidates.toSet().where((person) {
      final lower = person.name.toLowerCase();
      if (lower.contains(query) || person.phone.contains(query)) return true;
      final digits = query.replaceAll(RegExp(r'\D'), '');
      return digits.length >= 3 &&
          person.phone.replaceAll(RegExp(r'\D'), '').contains(digits);
    }).toList();
  }

  void _selectPerson(Contact person) {
    final session = context.session;
    if (select) {
      setState(() {
        if (!_selected.add(person)) _selected.remove(person);
      });
    } else if (invite) {
      session.update(() => session.addedContacts.add(person));
      context.notice('${person.name} added');
    } else if (calls) {
      session.call(person);
    } else {
      session.openChat(person);
    }
  }

  Widget _person(
    Contact person, {
    int? index,
    bool compact = false,
    bool contactOnly = false,
  }) {
    final palette = context.palette;
    final session = context.session;
    final message = session.messagesFor(person);
    final preview =
        message.isNotEmpty &&
            message.last.mine &&
            message.length > conversationSeed(person).length
        ? (message.last.image != null
              ? 'Photo'
              : message.last.voice
              ? 'Voice message'
              : message.last.text)
        : person.preview;
    final subtitle = calls
        ? (index == null
              ? person.time
              : const [
                  '3m ago',
                  '8m ago',
                  '2d ago',
                  '3d ago',
                  '4d ago',
                  '5d ago',
                  '3m ago',
                ][index % 7])
        : chats && !contactOnly
        ? preview
        : person.phone;
    final size = compact ? 48.0 : 56.0;
    return InkWell(
      onTap: () => _selectPerson(person),
      onLongPress: chats && browse
          ? () {
              session.selectedPeople
                ..clear()
                ..add(person);
              session.go(Screen.selectPeople);
            }
          : null,
      child: ColoredBox(
        color: select && _selected.contains(person)
            ? palette.soft
            : Colors.transparent,
        child: SizedBox(
          height: compact ? 72 : 92,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Avatar(
                  person,
                  size: size,
                  photo:
                      browse &&
                          index != null &&
                          calls &&
                          index >= session.customCallHistory.length
                      ? 'call-${(index - session.customCallHistory.length) % 7 + 1}.png'
                      : browse && !chats && !calls && person == jacob
                      ? 'people-jacob.png'
                      : null,
                  online:
                      !compact &&
                      (active ||
                          person.online ||
                          (!chats && !calls && index != 1 && index != 4)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (session.mutedChats.contains(person))
                        const Icon(
                          Icons.notifications_off_outlined,
                          size: 13,
                          color: brand,
                        ),
                      label(
                        person.name,
                        size: compact ? 15 : 16,
                        weight: FontWeight.w500,
                        maxLines: 1,
                      ),
                      if (!compact || contactOnly) ...[
                        SizedBox(height: compact ? 4 : 7),
                        Row(
                          children: [
                            if (calls)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Icon(
                                  index != null && index.isOdd
                                      ? Icons.call_made_rounded
                                      : Icons.call_received_rounded,
                                  color: index != null && index % 3 == 0
                                      ? Colors.redAccent
                                      : brand,
                                  size: 14,
                                ),
                              ),
                            Expanded(
                              child: label(
                                subtitle,
                                color: palette.muted,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (chats && !compact)
                  Align(
                    alignment: const Alignment(0, -.35),
                    child: label(person.time, color: palette.muted),
                  )
                else if (calls)
                  glyph(
                    index != null && index.isOdd
                        ? Icons.videocam_outlined
                        : Icons.call_outlined,
                    'Call ${person.name}',
                    () => session.call(
                      person,
                      video: index != null && index.isOdd,
                    ),
                    color: brand,
                    size: 21,
                  )
                else if (invite)
                  glyph(
                    Icons.person_add_alt_1_rounded,
                    'Add ${person.name}',
                    () => _selectPerson(person),
                    color: brand,
                    size: 21,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _selectionActions() {
    final session = context.session;
    final actions = [
      (
        Icons.delete_outline,
        'Delete',
        () => session.hiddenChats.addAll(_selected),
      ),
      (
        Icons.notifications_off_outlined,
        'Mute',
        () => session.mutedChats.addAll(_selected),
      ),
      (
        Icons.remove_circle_outline,
        'Block',
        () {
          session.blocked.addAll(
            _selected.where((person) => !session.blocked.contains(person)),
          );
          session.hiddenChats.addAll(_selected);
        },
      ),
      (
        Icons.person_off_outlined,
        'Ignore',
        () => session.hiddenChats.addAll(_selected),
      ),
    ];
    return ColoredBox(
      color: context.palette.soft,
      child: SizedBox(
        height: 72,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (icon, title, run) in actions)
                InkWell(
                  onTap: _selected.isEmpty
                      ? null
                      : () {
                          session.update(() {
                            run();
                            _selected.clear();
                          });
                          session.back();
                        },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 9,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: brand, size: 19),
                        const SizedBox(height: 6),
                        label(title, size: 12, color: context.palette.muted),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chatTabs() {
    final session = context.session;
    final palette = context.palette;
    return SizedBox(
      height: 62,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
        child: Row(
          children: [(false, 'Recent Message'), (true, 'Active')].map((option) {
            final (isActive, text) = option;
            final selected = active == isActive;
            final greenHeader = session.appearance.greenHeader;
            final inkHeader = session.appearance.inkHeader;
            final fill = greenHeader ? Colors.white : brand;
            final selectedText = greenHeader ? ink : Colors.white;
            final outline = greenHeader ? Colors.white : Colors.transparent;
            return Flexible(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => session.go(
                    isActive ? Screen.active : Screen.chats,
                    replace: true,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: selected
                          ? fill
                          : greenHeader
                          ? null
                          : inkHeader
                          ? const Color(0xff303046)
                          : palette.soft,
                      gradient: selected && !greenHeader ? greenGradient : null,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: outline),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Center(
                      widthFactor: 1,
                      child: label(
                        text,
                        size: 12,
                        maxLines: 1,
                        color: selected
                            ? selectedText
                            : greenHeader
                            ? Colors.white
                            : inkHeader
                            ? const Color(0xffb2b2bf)
                            : palette.muted,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _searchField() {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 2, 24, 16),
      child: Field(
        invite ? 'Search phone' : 'Search',
        height: 44,
        controller: _query,
        keyboard: invite ? TextInputType.phone : TextInputType.text,
        autofocus:
            !context.preview &&
            [
              Screen.chatKeyboard,
              Screen.peopleKeyboard,
              Screen.callSearch,
              Screen.addPeople,
              Screen.addPeopleNumber,
            ].contains(widget.screen),
        prefix: Icon(
          invite ? Icons.call_outlined : Icons.search_rounded,
          size: 20,
          color: palette.muted,
        ),
        suffix: _query.text.isEmpty
            ? null
            : glyph(
                Icons.close,
                'Clear search',
                _query.clear,
                size: 17,
                color: palette.muted,
              ),
        onSubmitted: (_) => FocusScope.of(context).unfocus(),
      ),
    );
  }

  Widget _overlap() {
    final contacts = [jenny, bessie, theresa, wade, albert, jacob];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: SizedBox(
        height: 56,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final step = (constraints.maxWidth - 56) / contacts.length;
            return Stack(
              children: [
                for (var i = 0; i < contacts.length; i++)
                  Positioned(
                    left: i * step,
                    child: GestureDetector(
                      onTap: () => _selectPerson(contacts[i]),
                      child: Avatar(contacts[i], size: 54),
                    ),
                  ),
                Positioned(
                  right: 0,
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: context.palette.soft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: label('30+', color: brand),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 14, 24, 6),
    child: label(title, size: 15, weight: FontWeight.w600),
  );

  Widget _searchResults() {
    final matches = _matches;
    if (invite) {
      return ListView(
        padding: EdgeInsets.zero,
        children: [
          if (_query.text.isNotEmpty && matches.isEmpty && !context.preview)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(_query.text),
              subtitle: const Text('Add as a local contact'),
              trailing: const Icon(
                Icons.person_add_alt_1_rounded,
                color: brand,
              ),
              onTap: () => _selectPerson(Contact(_query.text, _query.text)),
            ),
          if (_query.text.isEmpty) ...[_section('Recent Added'), _overlap()],
          if (context.preview && widget.screen == Screen.addPeopleNumber) ...[
            _section('Search Result'),
            _person(bessie, contactOnly: true),
          ],
          _section('Add from phone contacts'),
          for (final person
              in matches.isEmpty || context.preview ? suggestions : matches)
            _person(person, contactOnly: true),
        ],
      );
    }
    if (_query.text.trim().isEmpty) {
      final list = calls ? [jerome, bessie, theresa] : suggestions;
      return ListView(
        padding: EdgeInsets.zero,
        children: [
          if (!calls) ...[_section('Recent search'), _overlap()],
          _section(
            calls
                ? 'Recent search'
                : chats
                ? 'Suggested'
                : 'Phone contacts',
          ),
          for (final person in list)
            _person(person, compact: !calls, contactOnly: !chats && !calls),
          if (chats)
            for (final person in [jenny, bessie, theresa])
              _person(person, compact: true),
        ],
      );
    }
    final list =
        matches.isEmpty &&
            context.preview &&
            _resultPages.contains(widget.screen)
        ? [robert]
        : matches;
    if (list.isEmpty) {
      return Center(
        child: label('No matching contacts', color: context.palette.muted),
      );
    }
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _section(chats || calls ? 'Search Result' : 'Phone contacts'),
        for (final person in list)
          _person(person, compact: !calls, contactOnly: !chats && !calls),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final palette = context.palette;
    final foreground = palette.headerText;
    final searchTarget = chats
        ? Screen.chatSearch
        : calls
        ? Screen.callSearch
        : Screen.peopleSearch;
    final navIndex = chats
        ? 0
        : calls
        ? 2
        : 1;
    final list = chats
        ? (active
                  ? activeChats
                  : select && context.preview
                  ? [jenny, esther, albert, ralph, jacob, wade]
                  : recentChats)
              .where((person) => !session.hiddenChats.contains(person))
              .toList()
        : calls
        ? [...session.customCallHistory, ...callHistory]
        : [...addressBook, ...session.addedContacts];
    final search = !browse && !select;
    final showNav =
        browse ||
        select ||
        (!calls &&
            !chats &&
            !invite &&
            !_keyboardPages.contains(widget.screen));
    final heading = select ? 'Selected ${_selected.length}' : title;

    void keyboardKey(String text) {
      final value = _query.text;
      if (text == '⌫') {
        if (value.isNotEmpty) {
          _query.text = value.substring(0, value.length - 1);
        }
      } else if (text != 'Go' && text != '⇧' && text != '123') {
        _query.text += text == 'space' ? ' ' : text.toLowerCase();
      }
    }

    return Column(
      children: [
        ScreenHeader(
          heading,
          leading: browse || search
              ? null
              : glyph(
                  Icons.chevron_left_rounded,
                  'Back',
                  session.back,
                  color: foreground,
                  size: 25,
                ),
          trailing: [
            if (browse)
              glyph(
                Icons.search,
                'Search $title',
                () => session.go(searchTarget),
                color: foreground,
                width: 28,
              ),
            if (search)
              glyph(
                Icons.close,
                'Close search',
                session.back,
                color: foreground,
                width: 28,
              ),
          ],
          bottom: select
              ? _selectionActions()
              : browse && chats
              ? _chatTabs()
              : search
              ? _searchField()
              : null,
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: browse || select
                    ? ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: list.length,
                        itemBuilder: (context, index) =>
                            _person(list[index], index: index),
                      )
                    : _searchResults(),
              ),
              if (browse || select)
                Positioned(
                  right: 24,
                  bottom: 20,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x26087949),
                          blurRadius: 28,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: RoundAction(
                      calls
                          ? Icons.videocam_rounded
                          : Icons.person_add_alt_1_rounded,
                      calls ? 'Start a call' : 'Add people',
                      () => session.go(
                        calls ? Screen.callSearch : Screen.addPeople,
                      ),
                      gradient: true,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (context.preview && _keyboardPages.contains(widget.screen))
          DesignKeyboard(
            number: widget.screen == Screen.addPeopleNumber,
            onKey: keyboardKey,
          )
        else if (showNav)
          NavBar(navIndex),
      ],
    );
  }
}
