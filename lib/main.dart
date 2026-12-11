import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:watermark_kit/watermark_kit.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
const String supabaseUrl =
    'https://zvrbkmvoyofnasqssnhu.supabase.co';

const String supabaseKey =
    'sb_publishable_GgUFgvk2DLQx_w2Jzbbkpw_kcix85oQ';


const Color incoBg = Color(0xFF050505);
const Color incoPanel = Color(0xFF151515);
const Color incoBlue = Color(0xFFFF2633);
const Color incoWhite = Color(0xFFFFFFFF);
const Color incoMuted = Color(0xFFAAAAAA);
const Color incoBorder = Color(0xFF303030);


const int maxMediaSize = 30 * 1024 * 1024;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );

  runApp(const IncoApp());
}

final supabase = Supabase.instance.client;

class IncoRemoteConfig {
  final Map<String, dynamic> features;
  final String announcement;

  const IncoRemoteConfig({
    this.features = const {
      'home': true,
      'community': true,
      'daily': true,
      'messages': true,
      'profile': true,
    },
    this.announcement = '',
  });

  factory IncoRemoteConfig.fromRow(Map<String, dynamic> row) {
    final rawFeatures = row['features'];

    final features = rawFeatures is Map
        ? Map<String, dynamic>.from(rawFeatures)
        : <String, dynamic>{};

    return IncoRemoteConfig(
      features: {
        'home': features['home'] ?? true,
        'community': features['community'] ?? true,
        'daily': features['daily'] ?? true,
        'messages': features['messages'] ?? true,
        'profile': features['profile'] ?? true,
      },
      announcement: (row['announcement'] ?? '').toString(),
    );
  }

  bool isEnabled(String key) => features[key] != false;
}

class IncoApp extends StatelessWidget {
  const IncoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'INCO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: incoBg,
        colorScheme: const ColorScheme.dark(
  primary: incoBlue,
  secondary: Color(0xFFFF5962),
  surface: incoPanel,
),
          
         
       
        appBarTheme: const AppBarTheme(
          backgroundColor: incoBg,
          foregroundColor: incoWhite,
          elevation: 0,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final user = supabase.auth.currentUser;

        if (user != null) {
          return IncoShell(user: user);
        }

        return const WelcomePage();
      },
    );
  }
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;
  bool hidePassword = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final name = nameController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showMessage('Enter your email and password.');
      return;
    }

    if (!isLogin && name.isEmpty) {
      showMessage('Enter your name.');
      return;
    }

    if (password.length < 6) {
      showMessage('Password must be at least 6 characters.');
      return;
    }

    setState(() => isLoading = true);

    try {
      if (isLogin) {
        await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );
      } else {
        final response = await supabase.auth.signUp(
          email: email,
          password: password,
          data: {'full_name': name},
        );

        if (response.session == null && mounted) {
          showMessage(
            'Account created. Check your email to confirm your account, then log in.',
          );
        }
      }
    } on AuthException catch (error) {
      if (mounted) showMessage(error.message);
    } catch (error) {
      if (mounted) showMessage('Something went wrong: $error');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 30),
                  const Icon(
                    Icons.shield_rounded,
                    size: 66,
                    color: incoBlue,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'INCO',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: incoWhite,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your browser and community in one place',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: incoMuted),
                  ),
                  const SizedBox(height: 36),
                  Text(
                    isLogin ? 'Welcome back' : 'Create your INCO account',
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!isLogin) ...[
                    _field(
                      controller: nameController,
                      label: 'Your name',
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 14),
                  ],
                  _field(
                    controller: emailController,
                    label: 'Email address',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    style: const TextStyle(color: incoWhite),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => hidePassword = !hidePassword);
                        },
                        icon: Icon(
                          hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      filled: true,
                      fillColor: incoPanel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: isLoading ? null : submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: incoBlue,
                        foregroundColor: Colors.white,
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : Text(
                              isLogin ? 'LOG IN' : 'CREATE ACCOUNT',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  
const SizedBox(height: 18),
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            setState(() => isLogin = !isLogin);
                          },
                    child: Text(
                      isLogin
                          ? 'New to INCO? Create an account'
                          : 'Already have an account? Log in',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: incoWhite),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: incoPanel,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}                                             
class IncoShell extends StatefulWidget {
  final User user;

  const IncoShell({super.key, required this.user});

  @override
  State<IncoShell> createState() => _IncoShellState();
}

class _IncoShellState extends State<IncoShell> {
  int selectedIndex = 0;
  bool loadingConfig = true;
  int feedRefreshKey = 0;

  IncoRemoteConfig config = const IncoRemoteConfig();

  @override
  void initState() {
    super.initState();
    loadRemoteConfig();
  }

  Future<void> loadRemoteConfig() async {
    try {
      final result = await supabase
          .from('inco_app_config')
          .select('features, announcement')
          .eq('id', 1)
          .maybeSingle();

      if (result != null) {
        config = IncoRemoteConfig.fromRow(result);
      }
    } catch (error) {
      debugPrint('INCO config error: $error');
    }

    if (mounted) {
      setState(() {
        loadingConfig = false;
        selectedIndex = 0;
      });
    }
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  Future<void> openCreatePost() async {
    final published = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: incoPanel,
      builder: (context) => CreatePostSheet(user: widget.user),
    );

    if (published == true && mounted) {
      setState(() => feedRefreshKey++);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your post has been published!'),
        ),
      );
    }
  }

  
  Widget pageFor(String key) {
    switch (key) {
      case 'home':
        return FeedPage(
          key: ValueKey('home_$feedRefreshKey'),
          title: 'Home',
          user: widget.user,
        );

      case 'community':
        return FeedPage(
          key: ValueKey('community_$feedRefreshKey'),
          title: 'Community',
          user: widget.user,
        );

      case 'inco_video':
        return IncoVideoFeedPage(
          user: widget.user,
          onExitVideo: () {
            if (mounted) {
              setState(() => selectedIndex = 0);
            }
          },
        );

      case 'daily':
        return DailyPage(user: widget.user);

      case 'messages':
        return MessagesPage(user: widget.user);

      case 'profile':
        return ProfilePage(
          user: widget.user,
          onSignOut: signOut,
        );

      default:
        return const SimplePage(
          title: 'INCO',
          message: 'Welcome to INCO.',
          icon: Icons.shield_rounded,
        );
    }
}
IconData navIconFor(String key) {
    switch (key) {
      case 'home':
        return Icons.home_rounded;
      case 'community':
        return Icons.groups_rounded;
      case 'inco_video':
        return Icons.play_circle_fill_rounded;
      case 'daily':
        return Icons.wb_sunny_rounded;
      case 'messages':
        return Icons.chat_bubble_rounded;
      case 'profile':
        return Icons.person_rounded;
      default:
        return Icons.home_rounded;
    }
  }

  String navLabelFor(String key) {
    switch (key) {
      case 'home':
        return 'Home';
      case 'community':
        return 'Groups';
      case 'inco_video':
        return 'Video';
      case 'daily':
        return 'Daily';
      case 'messages':
        return 'Chat';
      case 'profile':
        return 'Me';
      default:
        return 'Home';
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableTabs = [
      'home',
      'community',
      'inco_video',
      'daily',
      'messages',
      'profile',
    ].where((key) {
      if (key == 'inco_video') return true;
      return config.isEnabled(key);
    }).toList();

    if (availableTabs.isEmpty) {
      availableTabs.add('home');
    }

    if (selectedIndex >= availableTabs.length) {
      selectedIndex = 0;
    }

    final announcement = config.announcement.trim();
// VIDEO MUST USE ITS OWN FULL SCREEN
final selectedKey = availableTabs[selectedIndex];

if (selectedKey == 'inco_video') {
  return WillPopScope(
    onWillPop: () async {
      setState(() {
        selectedIndex = 0;
      });
      return false;
    },
    child: Scaffold(
      backgroundColor: Colors.black,
      body: pageFor('inco_video'),
    ),
  );
}

 return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shield_rounded, color: incoBlue),
            SizedBox(width: 8),
            Text(
              'INCO',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Create a post',
            onPressed: openCreatePost,
            icon: const Icon(Icons.add_box_outlined),
          ),
          IconButton(
            tooltip: 'Refresh INCO settings',
            onPressed: loadingConfig ? null : loadRemoteConfig,
            icon: loadingConfig
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openCreatePost,
        backgroundColor: incoBlue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          if (announcement.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: incoBlue.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: incoBlue.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.campaign_outlined, color: incoBlue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      announcement,
                      style: const TextStyle(color: incoWhite),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: selectedIndex,
              children: availableTabs.map(pageFor).toList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(
            horizontal: 3,
            vertical: 5,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF101010),
            border: Border(
              top: BorderSide(
                color: Color(0xFF303030),
                width: 0.7,
              ),
            ),
          ),
          child: Row(
            children: List.generate(availableTabs.length, (index) {
              final key = availableTabs[index];
              final selected = selectedIndex == index;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() => selectedIndex = index);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? incoBlue.withValues(alpha: 0.16)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          navIconFor(key),
                          size: 23,
                          color: selected ? incoBlue : Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 3),
                                            Text(
                        navLabelFor(key),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: selected ? incoBlue : Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          ),
        ),
      ),
    );
  }
}
                                             
                                                                                            
class MessagesPage extends StatefulWidget {
                          
  final User user;

  const MessagesPage({super.key, required this.user});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  bool loading = true;

  List<Map<String, dynamic>> conversations = [];

  final searchController = TextEditingController();

  String searchText = '';

  @override
  void initState() {
    super.initState();
    loadConversations();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadConversations() async {
    if (mounted) setState(() => loading = true);

    try {
      final sent = await supabase
          .from('messages')
          .select()
          .eq('sender_id', widget.user.id)
          .order('created_at', ascending: false)
          .limit(200);

      final received = await supabase
          .from('messages')
          .select()
          .eq('receiver_id', widget.user.id)
          .order('created_at', ascending: false)
          .limit(200);

      final all = <Map<String, dynamic>>[
        ...List<Map<String, dynamic>>.from(sent),
        ...List<Map<String, dynamic>>.from(received),
      ];

      all.sort((a, b) =>
          DateTime.parse(b['created_at'].toString()).compareTo(
            DateTime.parse(a['created_at'].toString()),
          ));

      final latest = <String, Map<String, dynamic>>{};
      final unread = <String, int>{};

      for (final message in all) {
        final mine = message['sender_id'] == widget.user.id;

        final peer = mine
            ? message['receiver_id'].toString()
            : message['sender_id'].toString();

        latest.putIfAbsent(peer, () => message);

        if (!mine && message['read_at'] == null) {
          unread[peer] = (unread[peer] ?? 0) + 1;
        }
      }

      final peerIds = latest.keys.toList();

      List<Map<String, dynamic>> profiles = [];

      if (peerIds.isNotEmpty) {
        final result = await supabase
            .from('profiles')
            .select('id, display_name, username, avatar_url')
            .inFilter('id', peerIds);

        profiles = List<Map<String, dynamic>>.from(result);
      }

      final profileMap = {
        for (final profile in profiles)
          profile['id'].toString(): profile
      };

      final result = <Map<String, dynamic>>[];

      for (final entry in latest.entries) {
        final profile = profileMap[entry.key] ?? {};

        result.add({
          'peer_id': entry.key,
          'message': entry.value,
          'profile': profile,
          'unread': unread[entry.key] ?? 0,
        });
      }

      if (mounted) {
        setState(() {
          conversations = result;
          loading = false;
        });
      }
    } catch (error) {
      debugPrint('INCO conversations error: $error');

      if (mounted) {
        setState(() => loading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not load conversations.'),
          ),
        );
      }
    }
  }

  Future<void> findPeople() async {
    final selected = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => FindIncoPeoplePage(user: widget.user),
      ),
    );

    if (selected != null && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => IncoChatPage(
            user: widget.user,
            peer: selected,
          ),
        ),
      );

      loadConversations();
    }
  }

  Future<void> openConversation(
    Map<String, dynamic> conversation,
  ) async {
    final profile =
        conversation['profile'] as Map<String, dynamic>;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IncoChatPage(
          user: widget.user,
          peer: {
            'id': conversation['peer_id'],
            ...profile,
          },
        ),
      ),
    );

    loadConversations();
  }

  String formatTime(dynamic value) {
    if (value == null) return '';

    final date = DateTime.parse(value.toString()).toLocal();
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    return '${date.day}/${date.month}';
  }

  Widget buildAvatar(Map<String, dynamic> profile) {
    final avatar = (profile['avatar_url'] ?? '').toString();

    return CircleAvatar(
      radius: 27,
      backgroundColor: incoBlue,
      backgroundImage:
          avatar.isNotEmpty ? NetworkImage(avatar) : null,
      child: avatar.isEmpty
          ? const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 28,
            )
          : null,
    );
  }

  
Widget conversationTile(
  Map<String, dynamic> conversation,
) {
  final profile =
      conversation['profile'] as Map<String, dynamic>;

  final message =
      conversation['message'] as Map<String, dynamic>;

  final name =
      (profile['display_name'] ?? 'INCO member').toString();

  final username =
      (profile['username'] ?? '').toString();

  final content =
      (message['content'] ?? '').toString();

  final unread = conversation['unread'] as int;

  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: const Color(0xFF151515),
      borderRadius: BorderRadius.circular(19),
      border: Border.all(
        color: unread > 0
            ? const Color(0x55FF2633)
            : const Color(0xFF303030),
      ),
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: () => openConversation(conversation),
        borderRadius: BorderRadius.circular(19),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              buildAvatar(profile),
              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    if (username.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          '@$username',
                          style: const TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 11,
                          ),
                        ),
                      ),

                    const SizedBox(height: 7),

                    Text(
                      content.isEmpty ? 'Message' : content,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: unread > 0
                            ? Colors.white
                            : const Color(0xFF999999),
                        fontSize: 12,
                        fontWeight: unread > 0
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatTime(message['created_at']),
                    style: const TextStyle(
                      color: Color(0xFF888888),
                      fontSize: 10,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (unread > 0)
                    Container(
                      constraints: const BoxConstraints(
                        minWidth: 23,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF2633),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        unread > 99 ? '99+' : '$unread',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    )
                  else
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF777777),
                      size: 14,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

    
  @override
  Widget build(BuildContext context) {
    final filtered = conversations.where((conversation) {
      final profile =
          conversation['profile'] as Map<String, dynamic>;

      final name =
          (profile['display_name'] ?? '').toString().toLowerCase();

      final username =
          (profile['username'] ?? '').toString().toLowerCase();

      return name.contains(searchText.toLowerCase()) ||
          username.contains(searchText.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: incoBg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadConversations,
          color: incoBlue,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(17, 15, 17, 25),
            children: [
              
Row(
  children: [
    Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFF2633),
            Color(0xFFB50016),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF2633).withOpacity(0.25),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
      child: const Icon(
        Icons.shield_rounded,
        color: Colors.white,
        size: 30,
      ),
    ),

    const SizedBox(width: 13),

    const Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'INCO MESSAGES',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Your world. Your conversations.',
            style: TextStyle(
              color: Color(0xFFAAAAAA),
              fontSize: 11,
            ),
          ),
        ],
      ),
    ),

    IconButton(
      onPressed: loadConversations,
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFF191919),
      ),
      icon: const Icon(
        Icons.refresh_rounded,
        color: Colors.white,
      ),
    ),
  ],
),
              
              const SizedBox(height: 23),

              const SizedBox(height: 23),

              SizedBox(
  width: double.infinity,
  height: 52,
  child: FilledButton.icon(
    onPressed: findPeople,
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xFFFF2633),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      elevation: 0,
    ),
    icon: const Icon(Icons.edit_square, size: 20),
    label: const Text(
      'New message',
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
  ),
),
             
                 
                                 
              const SizedBox(height: 20),

              TextField(
  controller: searchController,
  onChanged: (value) {
    setState(() => searchText = value);
  },
  style: const TextStyle(
    color: Colors.white,
    fontSize: 14,
  ),
  decoration: InputDecoration(
    hintText: 'Search conversations...',
    hintStyle: const TextStyle(
      color: Color(0xFF888888),
      fontSize: 13,
    ),
    prefixIcon: const Icon(
      Icons.search_rounded,
      color: Color(0xFFFF2633),
      size: 23,
    ),
    filled: true,
    fillColor: const Color(0xFF151515),
    contentPadding: const EdgeInsets.symmetric(
      vertical: 17,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: Color(0xFF303030),
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: Color(0xFF303030),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: Color(0xFFFF2633),
        width: 1.5,
      ),
    ),
  ),
),
                                                                                                        
                  
              const SizedBox(height: 24),

              const Text(
                'Messages',
                style: TextStyle(
                  color: incoWhite,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 13),

              if (loading)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: incoBlue,
                    ),
                  ),
                )
              else if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 55),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.forum_outlined,
                        size: 65,
                        color: incoBlue,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        searchText.isNotEmpty
                            ? 'No matching conversations'
                            : 'Your conversations start here',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: incoWhite,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'Connect with INCO members and start chatting.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: incoMuted),
                      ),
                    ],
                  ),
                )
                            else
                ...filtered.map(conversationTile),
            ],
          ),
        ),
      ),
    );
  }
}
              
                                           
                    
class FindIncoPeoplePage extends StatefulWidget {
  final User user;

  const FindIncoPeoplePage({super.key, required this.user});

  @override
  State<FindIncoPeoplePage> createState() => _FindIncoPeoplePageState();
}

class _FindIncoPeoplePageState extends State<FindIncoPeoplePage> {
  final searchController = TextEditingController();
  bool loading = false;
  List<Map<String, dynamic>> people = [];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> searchPeople() async {
    final query = searchController.text.trim();

    if (query.isEmpty) return;

    setState(() => loading = true);

    try {
      final result = await supabase
          .from('profiles')
          .select('id, display_name, username, avatar_url')
          .neq('id', widget.user.id)
          .ilike('display_name', '%$query%')
          .limit(30);

      if (mounted) {
        setState(() {
          people = List<Map<String, dynamic>>.from(result);
          loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: incoBg,
      appBar: AppBar(title: const Text('Find INCO members')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onSubmitted: (_) => searchPeople(),
              decoration: InputDecoration(
                hintText: 'Search by display name',
                filled: true,
                fillColor: incoPanel,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: searchPeople,
                  icon: const Icon(Icons.arrow_forward),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 15),
            if (loading) const CircularProgressIndicator(),
            Expanded(
              child: ListView.builder(
                itemCount: people.length,
                itemBuilder: (context, index) {
                  final person = people[index];
                  final avatar =
                      (person['avatar_url'] ?? '').toString();

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: incoBlue,
                      backgroundImage:
                          avatar.isNotEmpty ? NetworkImage(avatar) : null,
                      child: avatar.isEmpty
                          ? const Icon(Icons.person, color: Colors.white)
                          : null,
                    ),
                    title: Text(
                      (person['display_name'] ?? 'INCO member').toString(),
                    ),
                    subtitle: Text(
                      '@${person['username'] ?? 'member'}',
                      style: const TextStyle(color: incoMuted),
                    ),
                    trailing: const Icon(
                      Icons.chat_bubble_outline,
                      color: incoBlue,
                    ),
                    onTap: () => Navigator.pop(context, person),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IncoChatPage extends StatefulWidget {
  final User user;
  final Map<String, dynamic> peer;

  const IncoChatPage({
    super.key,
    required this.user,
    required this.peer,
  });

  @override
  State<IncoChatPage> createState() => _IncoChatPageState();
}

class _IncoChatPageState extends State<IncoChatPage> {
  final messageController = TextEditingController();
  final scrollController = ScrollController();

  List<Map<String, dynamic>> messages = [];
  bool loading = true;
  bool sending = false;

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> loadMessages() async {
    try {
      final sent = await supabase
          .from('messages')
          .select()
          .eq('sender_id', widget.user.id)
          .eq('receiver_id', widget.peer['id'])
          .order('created_at');

      final received = await supabase
          .from('messages')
          .select()
          .eq('sender_id', widget.peer['id'])
          .eq('receiver_id', widget.user.id)
          .order('created_at');

      final result = <Map<String, dynamic>>[
        ...List<Map<String, dynamic>>.from(sent),
        ...List<Map<String, dynamic>>.from(received),
      ];

      result.sort((a, b) =>
          DateTime.parse(a['created_at'].toString()).compareTo(
            DateTime.parse(b['created_at'].toString()),
          ));

      for (final message in result) {
        if (message['receiver_id'] == widget.user.id &&
            message['read_at'] == null) {
          await supabase
              .from('messages')
              .update({
                'read_at': DateTime.now().toUtc().toIso8601String(),
              })
              .eq('id', message['id'])
              .eq('receiver_id', widget.user.id);
        }
      }

      if (mounted) {
        setState(() {
          messages = result;
          loading = false;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scrollController.hasClients) {
            scrollController.jumpTo(
              scrollController.position.maxScrollExtent,
            );
          }
        });
      }
    } catch (error) {
      debugPrint('INCO chat error: $error');
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load messages: $error')),
        );
      }
    }
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();

    if (text.isEmpty || sending) return;

    setState(() => sending = true);

    try {
      await supabase.from('messages').insert({
        'sender_id': widget.user.id,
        'receiver_id': widget.peer['id'],
        'content': text,
      });

      messageController.clear();
      await loadMessages();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Message could not be sent: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

Future<void> deleteMessage(
  Map<String, dynamic> message,
) async {
  if (message['sender_id'] != widget.user.id) return;

  final confirm = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: incoPanel,
      title: const Text(
        'Delete message?',
        style: TextStyle(color: Colors.white),
      ),
      content: const Text(
        'This message will be deleted from the conversation.',
        style: TextStyle(color: incoMuted),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(dialogContext, true),
          child: const Text(
            'Delete',
            style: TextStyle(color: Color(0xFFFF2633)),
          ),
        ),
      ],
    ),
  );

  if (confirm != true || !mounted) return;

  try {
    await supabase
        .from('messages')
        .delete()
        .eq('id', message['id'])
        .eq('sender_id', widget.user.id);

    await loadMessages();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Message deleted successfully.'),
      ),
    );
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not delete message. Check permissions.'),
      ),
    );
  }
}


  
  @override
  Widget build(BuildContext context) {
    final name =
        (widget.peer['display_name'] ?? 'INCO member').toString();

    return Scaffold(
      backgroundColor: incoBg,
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: incoBlue,
              backgroundImage:
                  (widget.peer['avatar_url'] ?? '').toString().isNotEmpty
                      ? NetworkImage(widget.peer['avatar_url'].toString())
                      : null,
              child: (widget.peer['avatar_url'] ?? '').toString().isEmpty
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: loadMessages,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : messages.isEmpty
                    ? const Center(
                        child: Text(
                          'Say hello and start your conversation!',
                          style: TextStyle(color: incoMuted),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(14),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message = messages[index];
                          final mine =
                              message['sender_id'] == widget.user.id;

                          return GestureDetector(
                            onLongPress: mine
                                ? () => deleteMessage(message)
                                : null,
                            child: Align(
                              alignment: mine
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width *
                                          0.78,
                                ),
                                margin:
                                    const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: mine ? incoBlue : incoPanel,
                                  borderRadius: BorderRadius.circular(16),
                                  border: mine
                                      ? null
                                      : Border.all(color: incoBorder),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      message['content'].toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      DateTime.parse(
                                        message['created_at'].toString(),
                                      )
                                          .toLocal()
                                          .toString()
                                          .substring(11, 16),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                      ),
                                    ),
                                    if (mine) ...[
                                      const SizedBox(height: 4),
                                      Icon(
                                        message['read_at'] != null
                                            ? Icons.done_all
                                            : Icons.done,
                                        size: 15,
                                        color: Colors.white70,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),

          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              decoration: const BoxDecoration(
                color: incoPanel,
                border: Border(
                  top: BorderSide(color: incoBorder),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization:
                          TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Write a message...',
                        filled: true,
                        fillColor: incoBg,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  IconButton.filled(
                    onPressed: sending ? null : sendMessage,
                    icon: sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send),
                    style: IconButton.styleFrom(
                      backgroundColor: incoBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CreatePostSheet extends StatefulWidget {
  final User user;

  const CreatePostSheet({
    super.key,
    required this.user,
  });

  @override
  State<CreatePostSheet> createState() => _CreatePostSheetState();
}                  
                                                               
class _CreatePostSheetState extends State<CreatePostSheet> {
  final contentController = TextEditingController();
  final overlayController = TextEditingController();
  final picker = ImagePicker();

  XFile? selectedFile;
  String? mediaType;
  bool uploading = false;

  String overlayPosition = 'bottom';
  String overlayColor = '#FFFFFF';
  double overlaySize = 24;

  final Map<String, Color> overlayColors = {
    'White': Colors.white,
    'Yellow': Colors.yellow,
    'Red': Colors.red,
    'Blue': Colors.blue,
    'Pink': Colors.pink,
    'Black': Colors.black,
  };

  @override
  void dispose() {
    contentController.dispose();
    overlayController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> chooseImage() async {
    try {
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (file != null && mounted) {
        setState(() {
          selectedFile = file;
          mediaType = 'image';
          overlayController.clear();
        });
      }
    } catch (error) {
      showMessage('Could not select image: $error');
    }
  }

  Future<void> chooseVideo() async {
    try {
      final file = await picker.pickVideo(
        source: ImageSource.gallery,
      );

      if (file != null && mounted) {
        setState(() {
          selectedFile = file;
          mediaType = 'video';
        });
      }
    } catch (error) {
      showMessage('Could not select video: $error');
    }
  }

  String contentTypeFor(String filename, String type) {
    final extension = filename.split('.').last.toLowerCase();

    if (type == 'image') {
      switch (extension) {
        case 'png':
          return 'image/png';
        case 'webp':
          return 'image/webp';
        case 'gif':
          return 'image/gif';
        case 'heic':
          return 'image/heic';
        default:
          return 'image/jpeg';
      }
    }

    switch (extension) {
      case 'mov':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      case 'm4v':
        return 'video/x-m4v';
      default:
        return 'video/mp4';
    }
  }

  Future<void> publishPost() async {
    final text = contentController.text.trim();
    final overlay = overlayController.text.trim();

    if (text.isEmpty && selectedFile == null) {
      showMessage('Write something or choose a photo/video first.');
      return;
    }

    setState(() => uploading = true);

    try {
      String? mediaUrl;

      if (selectedFile != null && mediaType != null) {
        final fileSize = await selectedFile!.length();

        if (fileSize > maxMediaSize) {
          throw Exception('Video or photo must be 30 MB or smaller.');
        }

        final bytes = await selectedFile!.readAsBytes();
        final timestamp = DateTime.now().millisecondsSinceEpoch;

        final safeName = selectedFile!.name.replaceAll(
          RegExp(r'[^a-zA-Z0-9._-]'),
          '_',
        );

        final path = '${widget.user.id}/${timestamp}_$safeName';

        await supabase.storage.from('inco-posts').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: contentTypeFor(selectedFile!.name, mediaType!),
            upsert: false,
          ),
        );

        mediaUrl = supabase.storage
            .from('inco-posts')
            .getPublicUrl(path);
      }

      await supabase.from('posts').insert({
        'user_id': widget.user.id,
        'content': text,
        'media_url': mediaUrl,
        'media_type': mediaType,
        'video_overlay_text': mediaType == 'video' ? overlay : null,
        'video_overlay_position':
            mediaType == 'video' ? overlayPosition : null,
        'video_overlay_color':
            mediaType == 'video' ? overlayColor : null,
                'video_overlay_size':
            mediaType == 'video' ? overlaySize.round() : null,
      });

      if (mounted) Navigator.of(context).pop(true);
            
    } catch (error) {
      if (mounted) {
        showMessage('Could not publish post: $error');
        setState(() => uploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 18, 18, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Create a post',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: incoWhite,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: uploading
                      ? null
                      : () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextField(
              controller: contentController,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              decoration: InputDecoration(
                hintText: 'Write your video caption...',
                filled: true,
                fillColor: incoBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            if (selectedFile != null) ...[
              const SizedBox(height: 12),
              Text(
                'Selected ${mediaType == 'video' ? 'video' : 'photo'}: ${selectedFile!.name}',
                style: const TextStyle(color: incoMuted),
              ),
            ],

            if (mediaType == 'video' && selectedFile != null) ...[
              const SizedBox(height: 15),
              const Text(
                'VIDEO TEXT OVERLAY',
                style: TextStyle(
                  color: incoBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: overlayController,
                maxLength: 100,
                decoration: InputDecoration(
                  hintText: 'Add text on your video...',
                  filled: true,
                  fillColor: incoBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: overlayPosition,
                decoration: const InputDecoration(
                  labelText: 'Text position',
                  filled: true,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'top',
                    child: Text('Top'),
                  ),
                  DropdownMenuItem(
                    value: 'center',
                    child: Text('Center'),
                  ),
                  DropdownMenuItem(
                    value: 'bottom',
                    child: Text('Bottom'),
                  ),
                ],
                onChanged: uploading
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => overlayPosition = value);
                        }
                      },
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: overlayColor,
                decoration: const InputDecoration(
                  labelText: 'Text colour',
                  filled: true,
                ),
                items: overlayColors.entries.map((entry) {
                  return DropdownMenuItem(
                    value: '#${entry.value.value.toRadixString(16).substring(2).toUpperCase()}',
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 9,
                          backgroundColor: entry.value,
                        ),
                        const SizedBox(width: 10),
                        Text(entry.key),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: uploading
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => overlayColor = value);
                        }
                      },
              ),

              const SizedBox(height: 12),

              Text('Text size: ${overlaySize.round()}'),

              Slider(
                value: overlaySize,
                min: 14,
                max: 40,
                divisions: 13,
                activeColor: incoBlue,
                onChanged: uploading
                    ? null
                    : (value) {
                        setState(() => overlaySize = value);
                      },
              ),

              const SizedBox(height: 8),
              const Text(
                'Preview',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: incoWhite,
                ),
              ),
              const SizedBox(height: 8),

              IncoLocalVideoPreview(
                key: ValueKey(selectedFile!.path),
                path: selectedFile!.path,
                overlayText: overlayController.text,
                position: overlayPosition,
                colorHex: overlayColor,
                fontSize: overlaySize,
              ),
            ],

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: uploading ? null : chooseImage,
                    icon: const Icon(Icons.photo_outlined),
                    label: const Text('Photo'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: uploading ? null : chooseVideo,
                    icon: const Icon(Icons.videocam_outlined),
                    label: const Text('Video'),
                  ),
                ),
              ],
            ),

            if (selectedFile != null)
              TextButton.icon(
                onPressed: uploading
                    ? null
                    : () {
                        setState(() {
                          selectedFile = null;
                          mediaType = null;
                          overlayController.clear();
                        });
                      },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove selected media'),
              ),

            const SizedBox(height: 16),

            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: uploading ? null : publishPost,
                icon: uploading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(uploading ? 'Publishing...' : 'Publish post'),
                style: FilledButton.styleFrom(
                  backgroundColor: incoBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 8),
            
            const Text(
              'Photos and videos must be 30 MB or smaller.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: incoMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}                                      
class IncoFullScreenVideoPage extends StatefulWidget {
  final String url;
  final String overlayText;
  final String position;
  final String colorHex;
  final double fontSize;
  final String caption;

  const IncoFullScreenVideoPage({
    super.key,
    required this.url,
    required this.overlayText,
    required this.position,
    required this.colorHex,
    required this.fontSize,
    required this.caption,
  });

  @override
  State<IncoFullScreenVideoPage> createState() =>
      _IncoFullScreenVideoPageState();
}

class _IncoFullScreenVideoPageState
    extends State<IncoFullScreenVideoPage> {
  late final VideoPlayerController controller;
  late final Future<void> initializeFuture;

  bool showControls = true;

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );

    controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.url),
    );

    initializeFuture = controller.initialize().then((_) async {
      await controller.setLooping(true);
      await controller.play();
    });
  }

  @override
  void dispose() {
    controller.dispose();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    super.dispose();
  }

  Alignment get textAlignment {
    switch (widget.position) {
      case 'top':
        return Alignment.topCenter;
      case 'center':
        return Alignment.center;
      default:
        return Alignment.bottomCenter;
    }
  }

  Color get overlayColor {
    try {
      final hex = widget.colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return Colors.white;
    }
  }

  void togglePlayback() {
    if (!controller.value.isInitialized) return;

    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<void>(
        future: initializeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: incoBlue,
              ),
            );
          }

          if (snapshot.hasError ||
              !controller.value.isInitialized) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off,
                    color: Colors.white,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Video could not be loaded.',
                    style: TextStyle(color: Colors.white),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go back'),
                  ),
                ],
              ),
            );
          }

          return ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, child) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() {
                    showControls = !showControls;
                  });
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: value.size.width,
                        height: value.size.height,
                        child: VideoPlayer(controller),
                      ),
                    ),

                    Align(
                      alignment: textAlignment,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          widget.overlayText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: overlayColor,
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.bold,
                            shadows: const [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 7,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    if (showControls) ...[
                      Positioned(
                        top: 38,
                        left: 15,
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),

                      Positioned(
                        top: 43,
                        right: 20,
                        child: Row(
                          children: const [
                            Icon(
                              Icons.shield_rounded,
                              color: incoBlue,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'INCO',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Center(
                        child: IconButton(
                          iconSize: 75,
                          color: Colors.white,
                          onPressed: togglePlayback,
                          icon: Icon(
                            value.isPlaying
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_fill,
                          ),
                        ),
                      ),

                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 35,
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            if (widget.caption.isNotEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  widget.caption,
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black,
                                        blurRadius: 5,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            VideoProgressIndicator(
                              controller,
                              allowScrubbing: true,
                              colors: const VideoProgressColors(
                                playedColor: incoBlue,
                                bufferedColor: Colors.white54,
                                backgroundColor: Colors.white24,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
class FeedPage extends StatefulWidget {
  final String title;
  final User user;

  const FeedPage({
    super.key,
    required this.title,
    required this.user,
  });

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  bool loading = true;
  String? errorMessage;
  List<Map<String, dynamic>> posts = [];
bool _requestInProgress = false;
  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  
Future<void> loadPosts() async {
  if (_requestInProgress) return;
  _requestInProgress = true;

  if (mounted) {
    setState(() {
      if (posts.isEmpty) loading = true;
      errorMessage = null;
    });
  }

  try {
    final result = widget.title == 'Community'
        ? await supabase
            .from('posts')
            .select(
              'id,user_id,content,media_url,media_type,'
              'video_overlay_text,video_overlay_position,'
              'video_overlay_color,video_overlay_size,created_at',
            )
            .or('media_type.is.null,media_type.neq.video')
            .order('created_at', ascending: false)
            .limit(50)
        : await supabase
            .from('posts')
            .select(
              'id,user_id,content,media_url,media_type,'
              'video_overlay_text,video_overlay_position,'
              'video_overlay_color,video_overlay_size,created_at',
            )
            .order('created_at', ascending: false)
            .limit(50);

    if (!mounted) return;

    setState(() {
      posts = List<Map<String, dynamic>>.from(result);
      loading = false;
    });
  } catch (error) {
    if (!mounted) return;

    setState(() {
      errorMessage = error.toString();
      loading = false;
    });
  } finally {
    _requestInProgress = false;
  }
}

    
     
@override
Widget build(BuildContext context) {
  return RefreshIndicator(
    onRefresh: loadPosts,
    child: ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: posts.isEmpty ? 1 : posts.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Discover what is happening on INCO.',
                style: TextStyle(color: incoMuted),
              ),
              const SizedBox(height: 20),

              if (loading && posts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (errorMessage != null && posts.isEmpty)
                _errorView()
              else if (posts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Text(
                    'No posts found yet. Be the first to share something on INCO.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: incoMuted),
                  ),
                ),
            ],
          );
        }

        final postIndex = index - 1;
        return _postCard(posts[postIndex], postIndex);
      },
    ),
  );
}
 

  Widget _errorView() {
    return Column(
      children: [
        const Icon(
          Icons.cloud_off_outlined,
          size: 42,
          color: incoMuted,
        ),
        const SizedBox(height: 12),
        const Text(
          'Could not load posts',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          errorMessage ?? 'Unknown error',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: incoMuted,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: loadPosts,
          child: const Text('Try again'),
        ),
      ],
    );
  }

  Widget _postCard(Map<String, dynamic> post, int index) {
    final content = (post['content'] ?? '').toString();
    final mediaUrl = (post['media_url'] ?? '').toString();
    final mediaType = (post['media_type'] ?? '').toString();
    final userId = (post['user_id'] ?? 'INCO user').toString();

    return Card(
      color: incoPanel,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: incoBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: incoBlue,
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'INCO member',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'User ${userId.substring(0, userId.length > 8 ? 8 : userId.length)}',
                        style: const TextStyle(
                          color: incoMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.public,
                  color: incoMuted,
                  size: 19,
                ),
              ],
            ),

            if (content.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                content,
                style: const TextStyle(
                  color: incoWhite,
                  fontSize: 15,
                ),
              ),
            ],

            if (mediaUrl.startsWith('http')) ...[
              const SizedBox(height: 12),

              if (mediaType == 'video')
                IncoVideoPlayer(
                  url: mediaUrl,
                  overlayText:
                      (post['video_overlay_text'] ?? '').toString(),
                  position:
                      (post['video_overlay_position'] ?? 'bottom').toString(),
                  colorHex:
                      (post['video_overlay_color'] ?? '#FFFFFF').toString(),
                  fontSize:
                      (post['video_overlay_size'] as num?)?.toDouble() ?? 24,
                  caption: content,
                )
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    mediaUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Padding(
                        padding: EdgeInsets.all(18),
                        child: Text(
                          'Image could not be displayed.',
                          style: TextStyle(color: incoMuted),
                        ),
                      );
                    },
                  ),
                ),
            ],

            const SizedBox(height: 12),
            const Divider(color: incoBorder),

            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _PostAction(
                  icon: Icons.favorite_border,
                  label: 'Like',
                ),
                _PostAction(
                  icon: Icons.mode_comment_outlined,
                  label: 'Comment',
                ),
                _PostAction(
                  icon: Icons.share_outlined,
                  label: 'Share',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
} 

class IncoVideoPlayer extends StatefulWidget {
  final String url;
  final String overlayText;
  final String position;
  final String colorHex;
  final double fontSize;
  final String caption;
  final bool fullScreen;
  final bool isActive;

  const IncoVideoPlayer({
    super.key,
    required this.url,
    this.overlayText = '',
    this.position = 'bottom',
    this.colorHex = '#FFFFFF',
    this.fontSize = 24,
    this.caption = '',
    this.fullScreen = false,
    this.isActive = true,
  });

  @override
  State<IncoVideoPlayer> createState() =>
      _IncoVideoPlayerState();
}

class _IncoVideoPlayerState extends State<IncoVideoPlayer> {
  late VideoPlayerController _controller;
  late Future<void> _initializeFuture;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() {
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.url),
    );

    _initializeFuture = _controller.initialize().then((_) async {
      await _controller.setLooping(true);

      if (widget.isActive) {
        await _controller.play();
      }

      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(IncoVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isActive != widget.isActive &&
        _controller.value.isInitialized) {
      if (widget.isActive) {
        _controller.play();
      } else {
        _controller.pause();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Alignment get _alignment {
    switch (widget.position) {
      case 'top':
        return Alignment.topCenter;
      case 'center':
        return Alignment.center;
      default:
        return Alignment.bottomCenter;
    }
  }

  Color get _overlayColor {
    try {
      final hex = widget.colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return Colors.white;
    }
  }

  Widget _buildVideoContent() {
    return Stack(
      fit: StackFit.expand,
      children: [
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller.value.size.width,
            height: _controller.value.size.height,
            child: VideoPlayer(_controller),
          ),
        ),
        Align(
          alignment: _alignment,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Text(
              widget.overlayText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _overlayColor,
                fontSize: widget.fontSize,
                fontWeight: FontWeight.bold,
                shadows: const [
                  Shadow(
                    color: Colors.black,
                    blurRadius: 5,
                  ),
                ],
              ),
            ),
          ),
        ),
        const Positioned(
          top: 12,
          left: 12,
          child: Text(
            '🛡️ INCO',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        widget.fullScreen ? 0 : 12,
      ),
      child: Container(
        width: double.infinity,
        color: Colors.black,
        child: FutureBuilder<void>(
          future: _initializeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const SizedBox(
                height: 250,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError ||
                !_controller.value.isInitialized) {
              return const SizedBox(
                height: 220,
                child: Center(
                  child: Text(
                    'Video could not be loaded.',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
            }

            return GestureDetector(
              onTap: () {
                if (_controller.value.isPlaying) {
                  _controller.pause();
                } else {
                  _controller.play();
                }
                setState(() {});
              },
              child: widget.fullScreen
                  ? SizedBox.expand(
                      child: _buildVideoContent(),
                    )
                  : AspectRatio(
                      aspectRatio:
                          _controller.value.aspectRatio,
                      child: _buildVideoContent(),
                    ),
            );
          },
        ),
      ),
    );
  }
}
                  
class IncoLocalVideoPreview extends StatefulWidget {
  final String path;
  final String overlayText;
  final String position;
  final String colorHex;
  final double fontSize;

  const IncoLocalVideoPreview({
    super.key,
    required this.path,
    this.overlayText = '',
    this.position = 'bottom',
    this.colorHex = '#FFFFFF',
    this.fontSize = 24,
  });

  @override
  State<IncoLocalVideoPreview> createState() =>
      _IncoLocalVideoPreviewState();
}

class _IncoLocalVideoPreviewState
    extends State<IncoLocalVideoPreview> {
  late VideoPlayerController controller;
  late Future<void> initializeFuture;

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.file(
      File(widget.path),
    );

    initializeFuture = controller.initialize().then((_) async {
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.play();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Alignment get previewAlignment {
    switch (widget.position) {
      case 'top':
        return Alignment.topCenter;
      case 'center':
        return Alignment.center;
      default:
        return Alignment.bottomCenter;
    }
  }

  Color get previewColor {
    try {
      final hex = widget.colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        color: Colors.black,
        child: FutureBuilder<void>(
          future: initializeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const SizedBox(
                height: 230,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError ||
                !controller.value.isInitialized) {
              return const SizedBox(
                height: 230,
                child: Center(
                  child: Text(
                    'Video preview unavailable',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
            }

            return GestureDetector(
              onTap: () {
                if (controller.value.isPlaying) {
                  controller.pause();
                } else {
                  controller.play();
                }
                setState(() {});
              },
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    VideoPlayer(controller),

                    Align(
                      alignment: previewAlignment,
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Text(
                          widget.overlayText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: previewColor,
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.bold,
                            shadows: const [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 5,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const Positioned(
                      top: 12,
                      left: 12,
                      child: Text(
                        '🛡️ INCO',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
        
class _PostAction extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PostAction({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: incoMuted, size: 19),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: incoMuted,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
        
class SimplePage extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const SimplePage({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 55, color: incoBlue),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: incoMuted),
            ),
          ],
        ),
      ),
    );
  }
}
          
        
class DailyPage extends StatefulWidget {
  final User user;

  const DailyPage({super.key, required this.user});

  @override
  State<DailyPage> createState() => _DailyPageState();
}

class _DailyPageState extends State<DailyPage> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  bool submitting = false;
List<Map<String, dynamic>> communityPolls = [];
bool loadingCommunityPolls = false;

  String? errorMessage;
  String? myVote;

  Map<String, dynamic>? question;
  List<Map<String, dynamic>> options = [];
  Map<String, int> voteCounts = {};

  int get totalVotes =>
      voteCounts.values.fold(0, (sum, count) => sum + count);

  @override
  void initState() {
    super.initState();
    loadDaily();
  }

  Future<void> loadDaily() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });
    loadCommunityPolls();
    try {
      final result = await supabase
          .from('daily_questions')
          .select('id, question, category, active_date')
          .eq('is_active', true)
          .order('active_date', ascending: false)
          .limit(1)
          .maybeSingle();

      if (result == null) {
  if (!mounted) return;

  setState(() {
 
          question = null;
          options = [];
          loading = false;
        });
        return;
      }

      final questionId = result['id'].toString();

      final optionResults = await supabase
          .from('daily_options')
          .select('id, option_text, position')
          .eq('question_id', questionId)
          .order('position');

      final voteResults = await supabase
          .from('daily_votes')
          .select('option_id')
          .eq('question_id', questionId);

      final myVoteResult = await supabase
          .from('daily_votes')
          .select('option_id')
          .eq('question_id', questionId)
          .eq('user_id', widget.user.id)
          .maybeSingle();

      final newCounts = <String, int>{};

      for (final vote in voteResults) {
        final optionId = vote['option_id'].toString();
        newCounts[optionId] = (newCounts[optionId] ?? 0) + 1;
      }

      if (!mounted) return;

      setState(() {
        question = Map<String, dynamic>.from(result);
        options = List<Map<String, dynamic>>.from(optionResults);
        voteCounts = newCounts;
        myVote = myVoteResult?['option_id']?.toString();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        loading = false;
      });
    }
  }

  Future<void> submitVote(String optionId) async {
    if (myVote != null || submitting || question == null) return;

    setState(() {
      submitting = true;
    });

    try {
      await supabase.from('daily_votes').insert({
        'question_id': question!['id'],
        'option_id': optionId,
        'user_id': widget.user.id,
      });

      await loadDaily();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your vote could not be submitted. Please try again.'),
        ),
      );
    }

    if (mounted) {
      setState(() {
        submitting = false;
      });
    }
  }
Future<void> loadCommunityPolls() async {
  if (mounted) {
    setState(() {
      loadingCommunityPolls = true;
    });
  }

  try {
    final result = await supabase
        .from('community_polls')
        .select('''
          id,
          creator_id,
          question,
          category,
          image_url,
          created_at,
          expires_at,
          community_poll_options (
            id,
            option_text,
            position
          ),
          community_poll_votes (
            option_id,
            user_id
          )
        ''')
        .eq('is_active', true)
        .order('created_at', ascending: false)
        .limit(20);

    final now = DateTime.now().toUtc();

    final polls = List<Map<String, dynamic>>.from(result)
        .where((poll) {
          final expiry = poll['expires_at'];

          if (expiry == null) return true;

          return DateTime.parse(expiry.toString()).isAfter(now);
        })
        .toList();

    if (!mounted) return;

    setState(() {
      communityPolls = polls;
      loadingCommunityPolls = false;
    });
  } catch (e) {
    if (!mounted) return;

    setState(() {
      loadingCommunityPolls = false;
    });

    debugPrint('Community polls error: $e');
  }
}


Future<void> submitCommunityVote(
  String pollId,
  String optionId,
) async {
  try {
   final existingVote = await supabase
    .from('community_poll_votes')
    .select('poll_id')
    .eq('poll_id', pollId)
    .eq('user_id', widget.user.id)
    .maybeSingle();
       
 

    if (existingVote != null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already voted in this poll.'),
        ),
      );
      return;
    }

    await supabase.from('community_poll_votes').insert({
      'poll_id': pollId,
      'option_id': optionId,
      'user_id': widget.user.id,
    });

    await loadCommunityPolls();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your vote has been submitted!'),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not submit your vote. Please try again.'),
      ),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: SafeArea(
        child: loading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFFF2633),
                ),
              )
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            color: Colors.white54,
                            size: 42,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Could not load INCO Daily',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: loadDaily,
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
              
                       
                        
                
                        color: const Color(0xFFFF2633),
                        onRefresh: loadDaily,
                        child: ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            const Text(
                              '☀️ INCO DAILY',
                              style: TextStyle(
                                color: Color(0xFFFF2633),
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'One question. One global community.',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 20),


SizedBox(
  width: double.infinity,
  height: 52,
  child: ElevatedButton.icon(
    onPressed: () async {
      final published = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => CreateCommunityPollPage(
            user: widget.user,
          ),
        ),
      );

      if (published == true && mounted) {
        await loadCommunityPolls();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your poll has been published!'),
          ),
        );
      }
    },
    icon: const Icon(Icons.add_circle_outline),
    label: const Text(
      'Create a Poll',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFFF2633),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  ),
),

const SizedBox(height: 25),
     


if (question != null) ...[
  Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFF151515),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: const Color(0xFF303030),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'QUESTION OF THE DAY',
          style: TextStyle(
            color: Color(0xFFFF5962),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          question!['question'].toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          question!['category'].toString(),
          style: const TextStyle(
            color: Colors.white54,
          ),
        ),
      ],
    ),
  ),
  const SizedBox(height: 22),
],


const SizedBox(height: 22),



if (loadingCommunityPolls)
  const Center(
    child: CircularProgressIndicator(
      color: Color(0xFFFF2633),
    ),
  )
else if (communityPolls.isEmpty)
  const Text(
    'No community polls yet. Be the first to create one!',
    style: TextStyle(color: Colors.white60),
  )
else
  ...communityPolls.map((poll) {
    final pollOptions =
        List<Map<String, dynamic>>.from(
      poll['community_poll_options'] ?? [],
    );

    final pollVotes =
        List<Map<String, dynamic>>.from(
      poll['community_poll_votes'] ?? [],
    );
final myPollVote = pollVotes.where(
  (vote) => vote['user_id'].toString() == widget.user.id,
).toList();

final hasVoted = myPollVote.isNotEmpty;

final selectedOptionId = hasVoted
    ? myPollVote.first['option_id'].toString()
    : null;
    final pollId = poll['id'].toString();

    final total = pollVotes.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF303030)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            poll['category']?.toString() ?? 'General',
            style: const TextStyle(
              color: Color(0xFFFF5962),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            poll['question']?.toString() ?? '',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (poll['image_url'] != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                poll['image_url'].toString(),
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 14),
          
          ...pollOptions.map((option) {
            final optionId = option['id'].toString();

            final count = pollVotes
                .where((vote) =>
                    vote['option_id'].toString() == optionId)
                .length;

            final percentage = total == 0
                ? 0
                : (count * 100 / total).round();

            return GestureDetector(
              onTap: hasVoted
                  ? null
                  : () => submitCommunityVote(pollId, optionId),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF222222),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selectedOptionId == optionId
                        ? const Color(0xFFFF2633)
                        : const Color(0xFF303030),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        option['option_text'].toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    if (hasVoted)
                      Text(
                        '$percentage%',
                        style: const TextStyle(
                          color: Color(0xFFFF5962),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    if (selectedOptionId == optionId)
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFFFF2633),
                      ),
                  ],
                ),
              ),
            );
          }),

           
          Text(
            '$total votes',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }),
   
 if (question != null) ...[
  Text(
    myVote == null
        ? 'Choose your answer'
        : '🌍 Global results',
    style: const TextStyle(
      color: Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  ),

  const SizedBox(height: 14),

  ...options.map((option) {
    final id = option['id'].toString();
    final count = voteCounts[id] ?? 0;
    final percentage = totalVotes == 0
        ? 0
        : (count * 100 / totalVotes).round();

    final selected = myVote == id;

    return GestureDetector(
      onTap: myVote == null && !submitting
          ? () => submitVote(id)
          : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF151515),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected
                ? const Color(0xFFFF2633)
                : const Color(0xFF303030),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    option['option_text'].toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFFFF2633),
                  ),
                if (myVote != null)
                  Text(
                    '$percentage%',
                    style: const TextStyle(
                      color: Color(0xFFFF5962),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            if (myVote != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: totalVotes == 0
                      ? 0
                      : count / totalVotes,
                  minHeight: 8,
                  backgroundColor: const Color(0xFF303030),
                  color: const Color(0xFFFF2633),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$count votes',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }),

  if (submitting)
    const Center(
      child: CircularProgressIndicator(
        color: Color(0xFFFF2633),
      ),
    ),

  
  if (myVote != null) ...[
    const SizedBox(height: 12),
    Text(
      'You have voted. Total votes: $totalVotes',
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white60),
    ),
  ] else ...[
    const SizedBox(height: 8),
    const Text(
      'You can vote once for each daily question.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Colors.white54,
        fontSize: 12,
                                           
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    ),
  ),
),                                                           
                                                                                                                                                                                                                                                                                                                                                                                          
class ProfilePage extends StatelessWidget {
  final User user;
  final Future<void> Function() onSignOut;

  const ProfilePage({
    super.key,
    required this.user,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final name =
        user.userMetadata?['full_name']?.toString() ?? 'INCO member';

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SizedBox(height: 25),
        const CircleAvatar(
          radius: 42,
          backgroundColor: incoBlue,
          child: Icon(Icons.person, size: 45, color: Colors.white),
        ),
        const SizedBox(height: 15),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          user.email ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(color: incoMuted),
        ),
        const SizedBox(height: 30),
        const Divider(color: incoBorder),
        const ListTile(
          leading: Icon(Icons.verified_user_outlined),
          title: Text('Account'),
          subtitle: Text('Your signed-in INCO account'),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () async {
            await onSignOut();
          },
          icon: const Icon(Icons.logout),
          label: const Text('Log out'),
                    style: FilledButton.styleFrom(
            backgroundColor: incoBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(15),
          ),
        ),
      ],
    );
  }
}
                                   
class IncoVideoFeedPage extends StatefulWidget {
  final User user;
  final VoidCallback onExitVideo;

  const IncoVideoFeedPage({
    super.key,
    required this.user,
    required this.onExitVideo,
  });

  @override
  State<IncoVideoFeedPage> createState() =>
      _IncoVideoFeedPageState();
}

class _IncoVideoFeedPageState
    extends State<IncoVideoFeedPage> {
  final supabase = Supabase.instance.client;
  bool savingVideo = false;
  bool loading = true;
  String? errorMessage;
  List<Map<String, dynamic>> videos = [];
  late PageController pageController;
  int currentIndex = 0;

  @override
void initState() {
  super.initState();

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
  );

  pageController = PageController();
  loadVideos();
}
  


Future<void> saveVideo(String url) async {
  if (savingVideo) return;

  setState(() => savingVideo = true);

  File? inputFile;
  File? outputFile;

  try {
    // Download a temporary copy of the original video.
    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception('Could not download video');
    }

    final tempDir = await getTemporaryDirectory();

    final fileName =
        'inco_video_${DateTime.now().microsecondsSinceEpoch}.mp4';

    inputFile = File('${tempDir.path}/$fileName');

    await inputFile.writeAsBytes(
      response.bodyBytes,
      flush: true,
    );

    // Add the INCO watermark to the temporary copy.
    final watermarkKit = WatermarkKit();

    final task = await watermarkKit.composeVideo(
      inputVideoPath: inputFile.path,
      text: '🛡 INCO',
      anchor: 'bottomRight',
      margin: 0.04,
      marginUnit: 'percent',
      widthPercent: 0.20,
      opacity: 0.75,
      codec: 'h264',
    );

    final result = await task.done;

    outputFile = File(result.path);
if (!await outputFile.exists()) {
  throw Exception('Watermarked video was not created');
}

    // Save the branded copy to the phone Gallery.
    final success = await GallerySaver.saveVideo(
      outputFile.path,
      albumName: 'INCO',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success == true
              ? 'Your INCO-branded video was saved!'
              : 'Could not save video. Try again.',
        ),
      ),
    );
  } catch (error) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Video save failed: $error'),
        ),
      );
    }
  } finally {
    // Clean up temporary files after saving.
    try {
      if (inputFile != null && await inputFile.exists()) {
        await inputFile.delete();
      }

      if (outputFile != null && await outputFile.exists()) {
        await outputFile.delete();
      }
    } catch (_) {}

    if (mounted) {
      setState(() => savingVideo = false);
    }
  }
}        

  Future<void> loadVideos() async {
    if (mounted) {
      setState(() {
        loading = true;
        errorMessage = null;
      });
    }

    try {
      final result = await supabase
          .from('posts')
          .select()
          .eq('media_type', 'video')
          .order('created_at', ascending: false)
          .limit(50);

      videos = List<Map<String, dynamic>>.from(result)
          .where((post) =>
              (post['media_url'] ?? '')
                  .toString()
                  .startsWith('http'))
          .toList();
    } catch (error) {
      errorMessage = error.toString();
    }

    if (mounted) {
      setState(() {
        loading = false;
        currentIndex = 0;
      });
    }
  }

  @override
  void dispose() {
    pageController.dispose();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: loading
          ? const Center(
              child: CircularProgressIndicator(
                color: incoBlue,
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Could not load videos.\n$errorMessage',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              : videos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.play_circle_outline,
                            color: Colors.white,
                            size: 65,
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'No videos yet',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Be the first to share a video!',
                            style: TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 20),
                          IconButton(
                            onPressed: loadVideos,
                            icon: const Icon(
                              Icons.refresh,
                              color: incoBlue,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Stack(
                      children: [
                        PageView.builder(
                          controller: pageController,
                          scrollDirection: Axis.vertical,
                          itemCount: videos.length,
                          onPageChanged: (index) {
                            setState(() {
                              currentIndex = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            final post = videos[index];
                            final content =
                                (post['content'] ?? '')
                                    .toString();

                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                IncoVideoPlayer(
                                  key: ValueKey(
                                    post['id'] ?? index,
                                  ),
                                  url: post['media_url']
                                      .toString(),
                                  overlayText: (
                                    post['video_overlay_text'] ??
                                    ''
                                  ).toString(),
                                  position: (
                                    post['video_overlay_position'] ??
                                    'bottom'
                                  ).toString(),
                                  colorHex: (
                                    post['video_overlay_color'] ??
                                    '#FFFFFF'
                                  ).toString(),
                                  fontSize: (
                                    post['video_overlay_size']
                                    as num?
                                  )?.toDouble() ?? 24,
                                  caption: content,
                                  isActive:
                                      index == currentIndex,
                                  fullScreen: true,
                                ),

                               

// TOP HEADER
Positioned(
  top: 12,
  left: 16,
  right: 16,
  child: SafeArea(
    child: Row(
      children: [
        IconButton(
          onPressed: widget.onExitVideo,
          icon: const Icon(
            Icons.home_rounded,
            color: Colors.white,
            size: 27,
          ),
          tooltip: 'Back to Home',
        ),
        const Text(
          '🛡️ INCO',
          style: TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('INCO LIVE is coming next.'),
              ),
            );
          },
          icon: const Icon(
            Icons.sensors_rounded,
            color: Colors.white,
          ),
          label: const Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: TextButton.styleFrom(
            backgroundColor: incoBlue,
          ),
        ),
      ],
    ),
  ),
),

// RIGHT SIDE ACTIONS



                  
                         // ACTIONS
                                Positioned(
                                  right: 10,
                                  bottom: 105,
                                  child: Column(
                                    children: [
                                      _VideoFeedAction(
                                        icon: Icons.favorite,
                                        label: 'Like',
                                        onTap: () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Like feature is next.',
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 22),
                                      _VideoFeedAction(
                                        icon: Icons.comment,
                                        label: 'Comment',
                                        onTap: () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Comments are coming next.',
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 22),
                                      _VideoFeedAction(
                                        icon: Icons.share,
                                        label: 'Share',
                                        onTap: () {
                                          Clipboard.setData(
                                            ClipboardData(
                                              text: post['media_url']
                                                  .toString(),
                                            ),
                                          );
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Video link copied.',
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 22),
                                      _VideoFeedAction(
                                        icon: Icons.download_rounded,
                                        label: 'Save',
                                        onTap: () => saveVideo(
                                          post['media_url'].toString(),
                                        ),
                                      ),
                                      const SizedBox(height: 22),
                                                                            _VideoFeedAction(
                                        icon: Icons.card_giftcard,
                                        label: 'Gift',
                                        onTap: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'INCO Gifts are coming next.',
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                  
                                                                                                                                                                                                                                                                                              
                                                                // CREATOR AND CAPTION
                                Positioned(
                                  left: 16,
                                  right: 75,
                                  bottom: 28,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'INCO creator',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      if (content.isNotEmpty) ...[
                                        const SizedBox(height: 7),
                                        Text(
                                          content,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
    );
  }
}
                                                                                                                                          
class _VideoFeedAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _VideoFeedAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 31,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}


class CreateCommunityPollPage extends StatefulWidget {
  final User user;

  const CreateCommunityPollPage({
    super.key,
    required this.user,
  });

  @override
  State<CreateCommunityPollPage> createState() =>
      _CreateCommunityPollPageState();
}

class _CreateCommunityPollPageState
    extends State<CreateCommunityPollPage> {
  final supabase = Supabase.instance.client;
  final picker = ImagePicker();

  final questionController = TextEditingController();

  final List<TextEditingController> optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  XFile? selectedImage;

  String category = 'General';
  int expiryDays = 3;

  bool publishing = false;

  final categories = [
    'General',
    'Culture',
    'Technology',
    'Education',
    'Entertainment',
    'Business',
    'Sports',
    'Travel',
    'Lifestyle',
  ];

  Future<void> pickPollImage() async {
    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (image != null && mounted) {
        setState(() {
          selectedImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not select image. Try again.'),
        ),
      );
    }
  }

  void addOption() {
    if (optionControllers.length >= 6) return;

    setState(() {
      optionControllers.add(TextEditingController());
    });
  }

  void removeOption(int index) {
    if (optionControllers.length <= 2) return;

    setState(() {
      final controller = optionControllers.removeAt(index);
      controller.dispose();
    });
  }

  Future<String?> uploadPollImage() async {
    if (selectedImage == null) return null;

    final file = File(selectedImage!.path);

    final extension = selectedImage!.path
        .split('.')
        .last
        .toLowerCase();

    final contentType = extension == 'png'
        ? 'image/png'
        : extension == 'webp'
            ? 'image/webp'
            : 'image/jpeg';

    final path =
        '${widget.user.id}/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await supabase.storage
        .from('inco-poll-images')
        .upload(
          path,
          file,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: false,
          ),
        );

    return supabase.storage
        .from('inco-poll-images')
        .getPublicUrl(path);
  }

  Future<void> publishPoll() async {
    final questionText = questionController.text.trim();

    final answers = optionControllers
        .map((controller) => controller.text.trim())
        .where((answer) => answer.isNotEmpty)
        .toList();

    if (questionText.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write a longer poll question.'),
        ),
      );
      return;
    }

    if (answers.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least two answer options.'),
        ),
      );
      return;
    }

    if (answers.length > 6) return;

    setState(() => publishing = true);

    String? imageUrl;

    try {
      imageUrl = await uploadPollImage();

      final poll = await supabase
          .from('community_polls')
          .insert({
            'creator_id': widget.user.id,
            'question': questionText,
            'category': category,
            'image_url': imageUrl,
            'expires_at': DateTime.now()
                .add(Duration(days: expiryDays))
                .toUtc()
                .toIso8601String(),
          })
          .select('id')
          .single();

      final pollId = poll['id'];

      await supabase
          .from('community_poll_options')
          .insert([
            for (int i = 0; i < answers.length; i++)
              {
                'poll_id': pollId,
                'option_text': answers[i],
                'position': i,
              }
          ]);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your poll has been published!'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not publish poll: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => publishing = false);
      }
    }
  }

  @override
  void dispose() {
    questionController.dispose();

    for (final controller in optionControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFFF2633);
    const panel = Color(0xFF151515);

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      appBar: AppBar(
        backgroundColor: const Color(0xFF050505),
        foregroundColor: Colors.white,
        title: const Text(
          'Create Poll',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Ask the world.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Share a question and discover what people think.',
              style: TextStyle(color: Colors.white60),
            ),

            const SizedBox(height: 24),

            GestureDetector(
              onTap: pickPollImage,
              child: Container(
                height: 175,
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white12),
                ),
                child: selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            color: red,
                            size: 42,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Add a poll photo',
                            style: TextStyle(color: Colors.white),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Optional · Maximum 5 MB',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          File(selectedImage!.path),
                          width: double.infinity,
                          height: 175,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),

            if (selectedImage != null)
              TextButton.icon(
                onPressed: () {
                  setState(() => selectedImage = null);
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove photo'),
                style: TextButton.styleFrom(
                  foregroundColor: red,
                ),
              ),

            const SizedBox(height: 22),

            const Text(
              'Your question',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),

            TextField(
              controller: questionController,
              maxLength: 250,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'What would you like to ask the world?',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Answer options',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${optionControllers.length}/6',
                  style: const TextStyle(color: Colors.white54),
                ),
              ],
            ),

            const SizedBox(height: 10),

            ...List.generate(optionControllers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: optionControllers[index],
                        maxLength: 100,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Option ${index + 1}',
                          hintStyle: const TextStyle(
                            color: Colors.white38,
                          ),
                          filled: true,
                          fillColor: panel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    if (optionControllers.length > 2)
                      IconButton(
                        onPressed: () => removeOption(index),
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: red,
                        ),
                      ),
                  ],
                ),
              );
            }),

            if (optionControllers.length < 6)
              TextButton.icon(
                onPressed: addOption,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Add another option'),
                style: TextButton.styleFrom(
                  foregroundColor: red,
                ),
              ),

            const SizedBox(height: 18),

            const Text(
              'Category',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),

            DropdownButtonFormField<String>(
              value: category,
              dropdownColor: panel,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: categories.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => category = value);
                }
              },
            ),

            const SizedBox(height: 20),

            const Text(
              'Poll duration',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),

            DropdownButtonFormField<int>(
              value: expiryDays,
              dropdownColor: panel,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 1,
                  child: Text('1 day'),
                ),
                DropdownMenuItem(
                  value: 3,
                  child: Text('3 days'),
                ),
                DropdownMenuItem(
                  value: 7,
                  child: Text('7 days'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => expiryDays = value);
                }
              },
            ),

            const SizedBox(height: 28),

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: publishing ? null : publishPoll,
                style: ElevatedButton.styleFrom(
                  backgroundColor: red,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.red.shade900,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: publishing
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Publish Poll',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
