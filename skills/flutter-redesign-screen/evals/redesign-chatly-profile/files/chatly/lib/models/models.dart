class User {
  final String id;
  final String name;
  final String handle;
  final String? avatar;
  final String bio;
  final bool isOnline;
  final int posts;
  final int followers;
  final int following;

  const User({
    required this.id,
    required this.name,
    required this.handle,
    this.avatar,
    this.bio = '',
    this.isOnline = false,
    this.posts = 0,
    this.followers = 0,
    this.following = 0,
  });

  String get firstName => name.split(' ').first;
}

class Chat {
  final String id;
  final String name;
  final String? avatar;
  final bool isGroup;
  final List<String> memberIds;
  final String lastMessage;
  final String? lastSender;
  final bool lastMessageFromMe;
  final bool isRead;
  final String time;
  final int unreadCount;
  final bool isMuted;
  final bool isPinned;
  final bool isTyping;

  const Chat({
    required this.id,
    required this.name,
    this.avatar,
    this.isGroup = false,
    required this.memberIds,
    required this.lastMessage,
    this.lastSender,
    this.lastMessageFromMe = false,
    this.isRead = false,
    required this.time,
    this.unreadCount = 0,
    this.isMuted = false,
    this.isPinned = false,
    this.isTyping = false,
  });
}

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String text;
  final String time;
  final String day;
  final String? image;
  final bool isRead;

  const Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.text = '',
    required this.time,
    required this.day,
    this.image,
    this.isRead = true,
  });

  bool get isMe => senderId == currentUser.id;
}

class Post {
  final String id;
  final User author;
  final String image;
  final String caption;
  final int likes;
  final int comments;
  final String timeAgo;
  final String category;

  const Post({
    required this.id,
    required this.author,
    required this.image,
    required this.caption,
    required this.likes,
    required this.comments,
    required this.timeAgo,
    required this.category,
  });
}

// ---------------------------------------------------------------------------
// Users
// ---------------------------------------------------------------------------

const currentUser = User(
  id: 'u0',
  name: 'Maya Okafor',
  handle: '@mayaokafor',
  avatar: 'assets/avatars/maya.png',
  bio: 'Photographer & coffee enthusiast ☕📸 Chasing golden hour around the Bay 🌉',
  isOnline: true,
  posts: 48,
  followers: 1204,
  following: 312,
);

const kenji = User(id: 'u1', name: 'Kenji Watanabe', handle: '@kenji.w', avatar: 'assets/avatars/kenji.png', isOnline: true);
const priya = User(id: 'u2', name: 'Priya Raghunathan', handle: '@priyar', avatar: 'assets/avatars/priya.png', isOnline: true);
const mateo = User(id: 'u3', name: 'Mateo Fernández', handle: '@mateo_fdz', avatar: 'assets/avatars/mateo.png');
const amara = User(id: 'u4', name: 'Amara Nwosu', handle: '@amaranwosu', isOnline: true);
const lukas = User(id: 'u5', name: 'Lukas Becker', handle: '@lukasbecker', avatar: 'assets/avatars/lukas.png');
const sofia = User(id: 'u6', name: 'Sofía Restrepo', handle: '@sofirestrepo', avatar: 'assets/avatars/sofia.png', isOnline: true);
const tariq = User(id: 'u7', name: 'Tariq Haddad', handle: '@tariqh');
const ingrid = User(id: 'u8', name: 'Ingrid Solberg', handle: '@ingridsolberg', avatar: 'assets/avatars/ingrid.png');
const dmitri = User(id: 'u9', name: 'Dmitri Volkov', handle: '@dvolkov');
const hana = User(id: 'u10', name: 'Hana Kim', handle: '@hanakim', avatar: 'assets/avatars/hana.png', isOnline: true);
const rahul = User(id: 'u11', name: 'Rahul Menon', handle: '@rahulmenon', avatar: 'assets/avatars/rahul.png', isOnline: true);
const chloe = User(id: 'u12', name: 'Chloé Martin', handle: '@chloemartin');
const kwame = User(id: 'u13', name: 'Kwame Mensah', handle: '@kwamemensah', avatar: 'assets/avatars/kwame.png', isOnline: true);

const sampleUsers = [
  kenji,
  priya,
  mateo,
  amara,
  lukas,
  sofia,
  tariq,
  ingrid,
  dmitri,
  hana,
  rahul,
  chloe,
  kwame,
];

// ---------------------------------------------------------------------------
// Chats
// ---------------------------------------------------------------------------

const sampleChats = [
  Chat(
    id: 'c1',
    name: 'Kenji Watanabe',
    avatar: 'assets/avatars/kenji.png',
    memberIds: ['u0', 'u1'],
    lastMessage: 'Are we still on for ramen tonight? 🍜',
    time: '9:41 AM',
    unreadCount: 2,
    isPinned: true,
  ),
  Chat(
    id: 'c2',
    name: 'Weekend Hiking Crew 🏔️ Mt. Tam Sunrise Trip',
    isGroup: true,
    memberIds: ['u0', 'u3', 'u5', 'u8'],
    lastSender: 'Ingrid',
    lastMessage:
        "Okay so I checked the forecast and Saturday looks foggy until about 10, but if we start from Pantoll we should be above the marine layer by sunrise. Who's driving? I can fit 4 + gear",
    time: '9:12 AM',
    unreadCount: 128,
    isMuted: true,
  ),
  Chat(
    id: 'c3',
    name: 'Priya Raghunathan',
    avatar: 'assets/avatars/priya.png',
    memberIds: ['u0', 'u2'],
    lastMessage: 'lol yes, send me the photos when you get a chance',
    time: '8:57 AM',
    isTyping: true,
  ),
  Chat(
    id: 'c4',
    name: 'Amara Nwosu',
    memberIds: ['u0', 'u4'],
    lastMessage: "Happy birthday!! 🎉 Hope you have the best day, we need to celebrate properly when I'm back from Lagos",
    time: 'Yesterday',
    unreadCount: 1,
  ),
  Chat(
    id: 'c5',
    name: 'Mateo Fernández',
    avatar: 'assets/avatars/mateo.png',
    memberIds: ['u0', 'u3'],
    lastMessage: 'Sent you the slides, let me know what you think',
    lastMessageFromMe: true,
    isRead: true,
    time: 'Yesterday',
  ),
  Chat(
    id: 'c6',
    name: 'Design Team',
    isGroup: true,
    memberIds: ['u0', 'u10', 'u11', 'u12'],
    lastSender: 'Hana',
    lastMessage: 'Pushed the new onboarding screens to Figma 👀',
    time: 'Yesterday',
    unreadCount: 3,
  ),
  Chat(
    id: 'c7',
    name: 'Sofía Restrepo',
    avatar: 'assets/avatars/sofia.png',
    memberIds: ['u0', 'u6'],
    lastMessage: 'jajaja no way 😂',
    time: 'Mon',
    isMuted: true,
  ),
  Chat(
    id: 'c8',
    name: 'Lukas Becker',
    avatar: 'assets/avatars/lukas.png',
    memberIds: ['u0', 'u5'],
    lastMessage: 'Danke! See you at the station',
    time: 'Mon',
  ),
  Chat(
    id: 'c9',
    name: 'Tariq Haddad',
    memberIds: ['u0', 'u7'],
    lastMessage:
        'Can you send me the address for Saturday? I lost the invite and my phone wiped half my messages after the update last night, sorry!!',
    time: 'Sun',
  ),
  Chat(
    id: 'c10',
    name: 'Ingrid Solberg',
    avatar: 'assets/avatars/ingrid.png',
    memberIds: ['u0', 'u8'],
    lastMessage: 'Photos from Lofoten are up! The one with the red cabins is for you',
    time: 'Sat',
  ),
  Chat(
    id: 'c11',
    name: 'Book Club 📚',
    isGroup: true,
    memberIds: ['u0', 'u9', 'u12', 'u13'],
    lastSender: 'Dmitri',
    lastMessage: 'Chapter 12 was wild',
    time: '12/02',
    isMuted: true,
  ),
  Chat(
    id: 'c12',
    name: 'Kwame Mensah',
    avatar: 'assets/avatars/kwame.png',
    memberIds: ['u0', 'u13'],
    lastMessage: '👍',
    time: '11/28',
  ),
];

// ---------------------------------------------------------------------------
// Messages
// ---------------------------------------------------------------------------

const sampleMessages = [
  // Kenji (c1) — yesterday
  Message(id: 'm1', chatId: 'c1', senderId: 'u1', day: 'Yesterday', time: '6:42 PM', text: 'Hey! Did you end up going to that new ramen place on Valencia?'),
  Message(id: 'm2', chatId: 'c1', senderId: 'u0', day: 'Yesterday', time: '6:50 PM', text: 'Not yet 😩 work has been insane this week'),
  Message(id: 'm3', chatId: 'c1', senderId: 'u0', day: 'Yesterday', time: '6:50 PM', text: 'Why, is it good?'),
  Message(id: 'm4', chatId: 'c1', senderId: 'u1', day: 'Yesterday', time: '6:53 PM', text: "It's SO good. The tonkotsu broth simmers for like 18 hours"),
  Message(id: 'm5', chatId: 'c1', senderId: 'u1', day: 'Yesterday', time: '6:53 PM', text: 'And they do this black garlic oil thing on top'),
  Message(id: 'm6', chatId: 'c1', senderId: 'u1', day: 'Yesterday', time: '6:54 PM', text: 'Also the line moves fast if you get there before 7'),
  Message(id: 'm7', chatId: 'c1', senderId: 'u0', day: 'Yesterday', time: '7:02 PM', text: "Okay you've convinced me. Tomorrow?"),
  Message(
    id: 'm8',
    chatId: 'c1',
    senderId: 'u1',
    day: 'Yesterday',
    time: '7:05 PM',
    text: "Tomorrow works! I'm done around 6. Should we invite Priya? She's been asking about it since she saw my story",
  ),
  Message(id: 'm9', chatId: 'c1', senderId: 'u0', day: 'Yesterday', time: '7:06 PM', text: 'Yes!! Ask her'),
  Message(id: 'm10', chatId: 'c1', senderId: 'u1', day: 'Yesterday', time: '7:30 PM', text: "She's in 🙌"),
  Message(id: 'm11', chatId: 'c1', senderId: 'u1', day: 'Yesterday', time: '7:31 PM', image: 'assets/posts/city_dusk.jpg'),
  Message(id: 'm12', chatId: 'c1', senderId: 'u1', day: 'Yesterday', time: '7:31 PM', text: 'This is the view from their patio btw'),
  Message(id: 'm13', chatId: 'c1', senderId: 'u0', day: 'Yesterday', time: '7:40 PM', text: "Wait that's gorgeous. Is that from the rooftop?"),
  Message(id: 'm14', chatId: 'c1', senderId: 'u1', day: 'Yesterday', time: '7:41 PM', text: 'Yeah they have a little patio upstairs, but it fills up fast on weekdays'),
  Message(
    id: 'm15',
    chatId: 'c1',
    senderId: 'u0',
    day: 'Yesterday',
    time: '11:18 PM',
    text:
        "Random thought, but do you still have my tripod from the Point Reyes trip? I need it for a shoot on Thursday and I just realized I haven't seen it since we got back. No rush if it's buried somewhere, I can borrow one from the studio if I have to",
  ),
  Message(id: 'm16', chatId: 'c1', senderId: 'u1', day: 'Yesterday', time: '11:24 PM', text: "Ha, yes, it's in my closet. I'll bring it tomorrow"),
  Message(id: 'm17', chatId: 'c1', senderId: 'u0', day: 'Yesterday', time: '11:25 PM', text: "You're the best 🙏"),
  // Kenji (c1) — today
  Message(id: 'm18', chatId: 'c1', senderId: 'u1', day: 'Today', time: '8:15 AM', text: 'Morning! Booked a table for 3 at 7:15 just in case'),
  Message(id: 'm19', chatId: 'c1', senderId: 'u1', day: 'Today', time: '8:15 AM', text: "They only had the patio left, hope that's okay"),
  Message(id: 'm20', chatId: 'c1', senderId: 'u0', day: 'Today', time: '8:32 AM', text: 'Patio is perfect'),
  Message(id: 'm21', chatId: 'c1', senderId: 'u0', day: 'Today', time: '8:33 AM', text: 'Should I bring a jacket? It got cold last night'),
  Message(id: 'm22', chatId: 'c1', senderId: 'u1', day: 'Today', time: '8:40 AM', text: "Definitely. They have heaters but they're mostly decorative lol"),
  Message(id: 'm23', chatId: 'c1', senderId: 'u0', day: 'Today', time: '9:02 AM', text: 'Lol noted'),
  Message(
    id: 'm24',
    chatId: 'c1',
    senderId: 'u1',
    day: 'Today',
    time: '9:40 AM',
    isRead: false,
    text:
        "Also Priya says she might be 15 min late, she has a call that keeps getting pushed. She said to order the spicy miso for her if she isn't there yet and she'll pay whoever covers it back. Honestly I think she just wants us to taste it first 😂",
  ),
  Message(id: 'm25', chatId: 'c1', senderId: 'u1', day: 'Today', time: '9:41 AM', isRead: false, text: 'Are we still on for ramen tonight? 🍜'),

  // Hiking crew (c2)
  Message(id: 'm30', chatId: 'c2', senderId: 'u3', day: 'Today', time: '8:30 AM', text: 'Is the sunrise hike still happening this weekend?'),
  Message(id: 'm31', chatId: 'c2', senderId: 'u5', day: 'Today', time: '8:41 AM', text: "I'm in if we're back by noon, I have a thing at 2"),
  Message(id: 'm32', chatId: 'c2', senderId: 'u0', day: 'Today', time: '8:50 AM', text: "In! I'll bring the camera"),
  Message(id: 'm33', chatId: 'c2', senderId: 'u3', day: 'Today', time: '9:02 AM', text: '🙌'),
  Message(
    id: 'm34',
    chatId: 'c2',
    senderId: 'u8',
    day: 'Today',
    time: '9:12 AM',
    isRead: false,
    text:
        "Okay so I checked the forecast and Saturday looks foggy until about 10, but if we start from Pantoll we should be above the marine layer by sunrise. Who's driving? I can fit 4 + gear",
  ),

  // Mateo (c5)
  Message(
    id: 'm40',
    chatId: 'c5',
    senderId: 'u3',
    day: 'Yesterday',
    time: '2:14 PM',
    text: "Hey, could you send over the deck from Thursday's pitch? I want to borrow the layout for the gallery proposal",
  ),
  Message(id: 'm41', chatId: 'c5', senderId: 'u0', day: 'Yesterday', time: '2:30 PM', text: 'Sure! Give me a sec'),
  Message(id: 'm42', chatId: 'c5', senderId: 'u0', day: 'Yesterday', time: '2:31 PM', text: 'Sent you the slides, let me know what you think'),
];

// ---------------------------------------------------------------------------
// Posts
// ---------------------------------------------------------------------------

const samplePosts = [
  Post(
    id: 'p1',
    author: ingrid,
    image: 'assets/posts/lake_reflection.jpg',
    caption: 'Lofoten mornings hit different. Not a single ripple on the water at 6am.',
    likes: 1243,
    comments: 34,
    timeAgo: '2h',
    category: 'Travel',
  ),
  Post(
    id: 'p2',
    author: kenji,
    image: 'assets/posts/city_dusk.jpg',
    caption: 'Blue hour from the rooftop patio 🌆',
    likes: 892,
    comments: 21,
    timeAgo: '4h',
    category: 'Travel',
  ),
  Post(
    id: 'p3',
    author: sofia,
    image: 'assets/posts/abstract_shapes.jpg',
    caption: 'New series: shapes I saw on my walk to the studio',
    likes: 2381,
    comments: 112,
    timeAgo: '6h',
    category: 'Art',
  ),
  Post(
    id: 'p4',
    author: hana,
    image: 'assets/posts/pizza.jpg',
    caption: 'Friday night = homemade margherita night 🍕',
    likes: 457,
    comments: 18,
    timeAgo: '9h',
    category: 'Food',
  ),
  Post(
    id: 'p5',
    author: rahul,
    image: 'assets/posts/bokeh_lights.jpg',
    caption: 'Front row last night. Still buzzing from that encore 🎶',
    likes: 15800,
    comments: 302,
    timeAgo: '1d',
    category: 'Music',
  ),
  Post(
    id: 'p6',
    author: mateo,
    image: 'assets/posts/desert_dunes.jpg',
    caption: 'Sossusvlei at sunrise, worth the 4am alarm',
    likes: 3470,
    comments: 88,
    timeAgo: '1d',
    category: 'Travel',
  ),
  Post(
    id: 'p7',
    author: lukas,
    image: 'assets/posts/snow_peaks.jpg',
    caption: 'View from the hut. Legs are destroyed.',
    likes: 612,
    comments: 9,
    timeAgo: '2d',
    category: 'Trending',
  ),
  Post(
    id: 'p8',
    author: kwame,
    image: 'assets/posts/coffee.jpg',
    caption: "Third flat white of the day, don't judge",
    likes: 98,
    comments: 4,
    timeAgo: '3d',
    category: 'Food',
  ),
];

const myPosts = [
  Post(
    id: 'p9',
    author: currentUser,
    image: 'assets/posts/mountains_sunset.jpg',
    caption: 'Last light over the Marin Headlands',
    likes: 245,
    comments: 12,
    timeAgo: '2d',
    category: 'Travel',
  ),
  Post(
    id: 'p10',
    author: currentUser,
    image: 'assets/posts/sea_horizon.jpg',
    caption: 'Ocean Beach, 7:42 am',
    likes: 188,
    comments: 7,
    timeAgo: '4d',
    category: 'Travel',
  ),
  Post(
    id: 'p11',
    author: currentUser,
    image: 'assets/posts/forest.jpg',
    caption: 'Muir Woods in the fog. Shot on film, scanned at home.',
    likes: 321,
    comments: 15,
    timeAgo: '1w',
    category: 'Art',
  ),
  Post(
    id: 'p12',
    author: currentUser,
    image: 'assets/posts/moon_hills.jpg',
    caption: 'Full moon over Mt. Diablo',
    likes: 1047,
    comments: 41,
    timeAgo: '1w',
    category: 'Trending',
  ),
  Post(
    id: 'p13',
    author: currentUser,
    image: 'assets/posts/green_hills.jpg',
    caption: 'Spring in Sonoma came early this year',
    likes: 152,
    comments: 3,
    timeAgo: '2w',
    category: 'Travel',
  ),
  Post(
    id: 'p14',
    author: currentUser,
    image: 'assets/posts/beach_aerial.jpg',
    caption: 'Drone test shot from Stinson',
    likes: 209,
    comments: 9,
    timeAgo: '3w',
    category: 'Travel',
  ),
];

// ---------------------------------------------------------------------------
// "API"
// ---------------------------------------------------------------------------

Future<List<Chat>> fetchChats() async {
  await Future.delayed(const Duration(milliseconds: 400));
  return sampleChats;
}

Future<List<Message>> fetchMessages(String chatId) async {
  await Future.delayed(const Duration(milliseconds: 300));
  return sampleMessages.where((m) => m.chatId == chatId).toList();
}

Future<List<Post>> fetchPosts() async {
  await Future.delayed(const Duration(milliseconds: 500));
  return samplePosts;
}

Future<User> fetchProfile() async {
  await Future.delayed(const Duration(milliseconds: 300));
  return currentUser;
}
