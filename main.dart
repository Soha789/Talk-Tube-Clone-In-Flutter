import 'package:flutter/material.dart';

void main() {
  runApp(const LiveTalkApp());
}

class LiveTalkApp extends StatelessWidget {
  const LiveTalkApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LiveTalk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true, // FIX
        colorSchemeSeed: Colors.indigo,
      ),
      home: const LoginScreen(),
    );
  }
}

// ---------------- MODELS ----------------

class AppUser {
  final String id;
  final String name;

  AppUser({required this.id, required this.name});
}

class Room {
  final String id;
  final String name;
  final bool isPrivate;

  Room({
    required this.id,
    required this.name,
    this.isPrivate = false,
  });
}

class ChatMessage {
  final String id;
  final String senderName;
  final String text;
  final DateTime time;

  ChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.time,
  });
}

// ---------------- AUTH SERVICE ----------------

class AuthService {
  AuthService._internal();
  static final AuthService _instance = AuthService._internal();

  factory AuthService() => _instance;

  AppUser? currentUser;

  Future<AppUser> signInAnonymously(String name) async {
    await Future.delayed(const Duration(milliseconds: 300));
    currentUser = AppUser(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
    );
    return currentUser!;
  }

  void signOut() => currentUser = null;
}

// ---------------- LOGIN SCREEN ----------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _name = TextEditingController();
  bool loading = false;
  final AuthService auth = AuthService();

  void _login() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Enter your name")));
      return;
    }

    setState(() => loading = true);

    await auth.signInAnonymously(_name.text.trim());

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Card(
          elevation: 3,
          margin: const EdgeInsets.all(24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_tethering, size: 60, color: theme.primaryColor),
                const SizedBox(height: 16),
                Text(
                  "LiveTalk",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Real-time voice & video rooms",
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: "Display Name",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading ? null : _login,
                    child: loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text("Continue"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- HOME SCREEN ----------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService auth = AuthService();

  List<Room> rooms = [
    Room(id: "1", name: "Public Lounge"),
    Room(id: "2", name: "Study Group"),
    Room(id: "3", name: "Team Standup", isPrivate: true),
  ];

  void _openCreateRoom() {
    TextEditingController name = TextEditingController();
    bool isPrivate = false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setStateDialog) {
        return AlertDialog(
          title: const Text("Create Room"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: "Room Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: isPrivate,
                    onChanged: (v) {
                      setStateDialog(() => isPrivate = v!);
                    },
                  ),
                  const Text("Private Room"),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;

                setState(() {
                  rooms.add(
                    Room(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name.text.trim(),
                      isPrivate: isPrivate,
                    ),
                  );
                });

                Navigator.pop(context);
              },
              child: const Text("Create"),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("LiveTalk Rooms"),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Center(child: Text(user.name)),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              auth.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateRoom,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: rooms.length,
        itemBuilder: (_, i) {
          final room = rooms[i];
          return Card(
            child: ListTile(
              leading: Icon(
                room.isPrivate ? Icons.lock : Icons.public,
                color: room.isPrivate ? Colors.red : Colors.green,
              ),
              title: Text(room.name),
              subtitle: Text(room.isPrivate ? "Private Room" : "Public Room"),
              trailing: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RoomScreen(room: room),
                    ),
                  );
                },
                child: const Text("Join"),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------- ROOM SCREEN ----------------

class RoomScreen extends StatefulWidget {
  final Room room;

  const RoomScreen({Key? key, required this.room}) : super(key: key);

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  final AuthService auth = AuthService();

  bool live = false;
  bool mic = true;
  bool cam = true;

  final List<ChatMessage> messages = [];
  final TextEditingController chat = TextEditingController();
  final ScrollController scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    messages.add(ChatMessage(
      id: "sys",
      senderName: "System",
      text: "Welcome to ${widget.room.name}",
      time: DateTime.now(),
    ));
  }

  void sendMessage() {
    if (chat.text.trim().isEmpty) return;

    final user = auth.currentUser!;
    messages.add(ChatMessage(
      id: DateTime.now().toString(),
      senderName: user.name,
      text: chat.text.trim(),
      time: DateTime.now(),
    ));

    chat.clear();
    setState(() {});

    Future.delayed(const Duration(milliseconds: 100), () {
      if (scroll.hasClients) {
        scroll.jumpTo(scroll.position.maxScrollExtent + 60);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.room.name),
      ),
      body: Column(
        children: [
          // ----------- VIDEO SECTION -----------
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _tile("You", cam),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _tile("Guest", live),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 34,
                      icon: Icon(live ? Icons.stop : Icons.play_arrow),
                      onPressed: () => setState(() => live = !live),
                    ),
                    IconButton(
                      iconSize: 30,
                      icon: Icon(mic ? Icons.mic : Icons.mic_off),
                      onPressed: () => setState(() => mic = !mic),
                    ),
                    IconButton(
                      iconSize: 30,
                      icon: Icon(cam ? Icons.videocam : Icons.videocam_off),
                      onPressed: () => setState(() => cam = !cam),
                    ),
                  ],
                )
              ],
            ),
          ),

          // ----------- CHAT SECTION -----------
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: ListView.builder(
                      controller: scroll,
                      itemCount: messages.length,
                      itemBuilder: (_, i) {
                        final m = messages[i];
                        final isMe = m.senderName == auth.currentUser?.name;

                        return Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? Colors.indigo.shade100
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(m.text),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: chat,
                        decoration: const InputDecoration(
                          hintText: "Message...",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: sendMessage,
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _tile(String label, bool on) {
    return Container(
      decoration: BoxDecoration(
        color: on ? Colors.black : Colors.grey.shade800,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
