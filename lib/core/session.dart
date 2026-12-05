import 'package:flutter/foundation.dart';

enum Appearance {
  light('Light · white header'),
  lightGreen('Light · green header'),
  lightInk('Light · dark header'),
  dark('Dark · dark header'),
  darkGreen('Dark · green header');

  const Appearance(this.title);
  final String title;
  bool get darkSurface => this == dark || this == darkGreen;
  bool get greenHeader => this == lightGreen || this == darkGreen;
  bool get inkHeader => this == dark || this == lightInk;
}

enum Screen {
  splash,
  welcome,
  entry,
  signIn,
  signUp,
  verifySignup,
  verified,
  forgot,
  verifyReset,
  changePassword,
  addPhoto,
  chats,
  active,
  selectPeople,
  chatSearch,
  chatKeyboard,
  chatResults,
  message,
  mediaMessage,
  typing,
  attachment,
  camera,
  emoji,
  editMessage,
  forward,
  gallery,
  gallerySelected,
  language,
  ringing,
  audio,
  video,
  groupVideo,
  people,
  peopleSearch,
  peopleKeyboard,
  peopleResults,
  calls,
  callSearch,
  callResults,
  addPeople,
  addPeopleNumber,
  profile,
  editProfile,
  settings,
  privacy,
  blocked,
  help,
  about;

  bool get isAccount => index <= addPhoto.index;
  bool get isConversation => index >= message.index && index <= language.index;
  bool get isCall => index >= ringing.index && index <= groupVideo.index;
}

class Contact {
  const Contact(
    this.name,
    this.phone, {
    this.preview = '',
    this.time = '3m ago',
    this.online = false,
    this.photo = '',
  });

  final String name, phone, preview, time, photo;
  final bool online;
  String get initials => name.split(' ').take(2).map((part) => part[0]).join();
}

const jenny = Contact(
  'Jenny Wilson',
  '(239) 555-0108',
  preview: 'Hope you are doing well...',
  online: true,
  photo: 'jenny.png',
);
const esther = Contact(
  'Esther Howard',
  '(316) 555-0116',
  preview: 'Hello Abdullah! I am...',
  time: '8m ago',
  photo: 'esther.png',
);
const ralph = Contact(
  'Ralph Edwards',
  '(316) 555-0116',
  preview: 'Do you have update...',
  time: '5d ago',
  photo: 'ralph.png',
);
const jacob = Contact(
  'Jacob Jones',
  '(603) 555-0123',
  preview: 'You’re welcome :)',
  time: '4d ago',
  online: true,
  photo: 'jacob.png',
);
const albert = Contact(
  'Albert Flores',
  '(704) 555-0103',
  preview: 'Thanks',
  time: '2d ago',
  photo: 'albert.png',
);
const wade = Contact(
  'Wade Warren',
  '(480) 555-0103',
  preview: 'How can I help you...',
  time: '3d ago',
  photo: 'wade.png',
);
const leslie = Contact(
  'Leslie Alexander',
  '(480) 555-0103',
  photo: 'leslie.png',
);
const kristin = Contact(
  'Kristin Watson',
  '(603) 555-0123',
  preview: 'Thanks',
  online: true,
  photo: 'kristin.png',
);
const guy = Contact('Guy Hawkins', '(704) 555-0127', photo: 'guy.png');
const cody = Contact('Cody Fisher', '(603) 555-0123', photo: 'cody.png');
const theresa = Contact('Theresa Webb', '(406) 555-0120', photo: 'theresa.png');
const savannah = Contact(
  'Savannah Nguyen',
  '(316) 555-0116',
  photo: 'savannah.png',
);
const floyd = Contact('Floyd Miles', '(406) 555-0120', photo: 'floyd.png');
const darlen = Contact(
  'Darlene Robert',
  '(704) 555-0127',
  photo: 'darlene.png',
);
const bessie = Contact('Bessie Cooper', '(316) 555-0116', photo: 'bessie.png');
const robert = Contact(
  'Robert Fox',
  '(603) 555-0123',
  preview: 'Do you have update...',
  online: true,
  photo: 'robert.png',
);
const jerome = Contact('Jerome Bell', '(316) 555-0116', photo: 'jerome.png');
const courtney = Contact(
  'Courtney Henry',
  '(406) 555-0120',
  photo: 'courtney.png',
);
const annette = Contact(
  'Annette Black',
  '(239) 555-0108',
  photo: 'annette.png',
);

const recentChats = [jenny, esther, ralph, jacob, albert, wade, ralph];
const activeChats = [albert, esther, kristin, jerome, courtney, robert, ralph];
const addressBook = [
  jenny,
  savannah,
  theresa,
  jacob,
  cody,
  guy,
  leslie,
  floyd,
  albert,
];
const callHistory = [darlen, floyd, darlen, floyd, floyd, darlen, floyd];
const suggestions = [jenny, albert, cody, guy, floyd];

class Message {
  const Message(
    this.text, {
    this.mine = false,
    this.voice = false,
    this.image,
    this.reaction,
  });
  final String text;
  final bool mine, voice;
  final String? image, reaction;

  Message update({String? text, String? reaction}) => Message(
    text ?? this.text,
    mine: mine,
    voice: voice,
    image: image,
    reaction: reaction ?? this.reaction,
  );
}

List<Message> conversationSeed(Contact contact) => contact == kristin
    ? const [
        Message('Hi Sajol,'),
        Message('Hello, How are you?', mine: true),
        Message('0.37', mine: true, voice: true),
        Message('Sure, you can ask me'),
        Message('Are you happy to use this app?', mine: true),
      ]
    : const [
        Message('Hi Victor, I am Jacob.'),
        Message('Hello Jacob, I know you', mine: true),
        Message('We talked on Linkedin', mine: true),
        Message('0.37', mine: true, voice: true),
        Message('Sure, you can ask me'),
        Message('Yeah, I have some question', mine: true),
      ];

class Session extends ChangeNotifier {
  Session({
    Screen first = Screen.splash,
    this.appearance = Appearance.lightGreen,
  }) : _history = [first];

  final List<Screen> _history;
  Screen get screen => _history.last;
  bool get canBack => _history.length > 1;
  Appearance appearance;
  Contact contact = jacob;
  String name = annette.name,
      phone = annette.phone,
      email = 'annette@gmail.com';
  String address = 'New York, NYC', language = 'English';
  String? profilePhoto;
  bool showChatHead = true, activeStatus = false, translate = true;
  final blocked = <Contact>[
    jenny,
    esther,
    floyd,
    jacob,
    guy,
    cody,
    wade,
    bessie,
  ];
  final privacy = <String, String>{
    'Last seen': 'Everyone',
    'Profile photo': 'Everyone',
    'About': 'Everyone',
    'Status': 'My contact',
  };
  final _conversations = <Contact, List<Message>>{};
  final addedContacts = <Contact>{};
  final customCallHistory = <Contact>[];
  final selectedPeople = <Contact>{};
  final hiddenChats = <Contact>{};
  final mutedChats = <Contact>{};
  final gallerySelection = <int>{};
  String draft = '';
  int? messageIndex;
  int revision = 0;

  List<Message> messagesFor(Contact who) =>
      _conversations.putIfAbsent(who, () => List.of(conversationSeed(who)));
  List<Message> get messages => messagesFor(contact);
  Message? get selectedMessage {
    final index = messageIndex;
    return index != null && index >= 0 && index < messages.length
        ? messages[index]
        : null;
  }

  void go(Screen target, {bool replace = false, bool reset = false}) {
    if (target == screen && !reset) return;
    if (reset) {
      _history.clear();
    } else if (replace) {
      _history.removeLast();
    }
    _history.add(target);
    revision++;
    notifyListeners();
  }

  void back() {
    if (!canBack) return;
    _history.removeLast();
    revision++;
    notifyListeners();
  }

  void openChat(Contact who) {
    if (contact != who) draft = '';
    contact = who;
    messageIndex = null;
    go(Screen.message);
  }

  void call(Contact who, {bool video = false}) {
    contact = who;
    customCallHistory.insert(0, who);
    go(video ? Screen.video : Screen.ringing);
  }

  void send({String? image, bool voice = false}) {
    final text = draft.trim();
    if (text.isEmpty && image == null && !voice) return;
    messages.add(
      Message(voice ? '0.01' : text, mine: true, image: image, voice: voice),
    );
    draft = '';
    notifyListeners();
  }

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }
}
