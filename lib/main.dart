import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color incoBg = Color(0xFF080D18);
const Color incoPanel = Color(0xFF101A2C);
const Color incoBlue = Color(0xFF1678DB);
const Color incoWhite = Color(0xFFEDF3FF);
const Color incoMuted = Color(0xFF9EB0C9);
const Color incoBorder = Color(0xFF263B5C);

const String supabaseUrl =
    'https://zvrbkmvoyofnasqssnhu.supabase.co';

const String supabaseKey =
    'sb_publishable_GgUFgvk2DLQx_w2Jzbbkpw_kcix85oQ';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );
await testSupabaseConnection();
  runApp(const IncoApp());
}

final supabase = Supabase.instance.client;
Future<void> testSupabaseConnection() async {
  try {
    await supabase.auth.getSession();
    debugPrint('INCO SUPABASE CONNECTION OK');
  } catch (error) {
    debugPrint('INCO SUPABASE CONNECTION ERROR: $error');
  }
}
class IncoApp extends StatelessWidget {
  const IncoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'INCO',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: incoBg,
        colorScheme: const ColorScheme.dark(
          primary: incoBlue,
          surface: incoPanel,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: incoBg,
          foregroundColor: incoWhite,
          elevation: 0,
        ),
      ),
      home: StreamBuilder<AuthState>(
        stream: supabase.auth.onAuthStateChange,
        builder: (context, snapshot) {
          final session = supabase.auth.currentSession;

          if (session == null) {
            return const WelcomePage();
          }

          final user = session.user;

          final name =
              user.userMetadata?['full_name']?.toString() ??
              user.email?.split('@').first ??
              'INCO User';

          return IncoHome(
            userName: name,
            userEmail: user.email ?? '',
            onSignOut: () async {
              await supabase.auth.signOut();
            },
          );
        },
      ),
    );
  }
}

// WELCOME AND  LOGIN


class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool createAccount = false;
  bool obscurePassword = true;
  bool loading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submit() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (createAccount && name.isEmpty) {
      showMessage('Please enter your name.');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      showMessage('Please enter a valid email.');
      return;
    }

    if (password.length < 6) {
      showMessage('Password must contain at least 6 characters.');
      return;
    }

    setState(() => loading = true);

    try {
      if (createAccount) {
        final response = await supabase.auth.signUp(
          email: email,
          password: password,
          data: {
            'full_name': name,
          },
        );

        if (!mounted) return;

        if (response.session == null) {
          showMessage(
            'Account created! Check your email to confirm your account, then sign in.',
          );
        } else {
          showMessage('Welcome to INCO! Account created.');
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );
      }
    } on AuthException catch (error) {
      showMessage(error.message);
    } catch (error) {
      showMessage('Connection error. Please check your internet and try again.');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 25),

                const Icon(
                  Icons.shield_rounded,
                  color: incoBlue,
                  size: 75,
                ),

                const SizedBox(height: 12),

                const Text(
                  'INCO',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: incoWhite,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Your browser and community in one place',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: incoMuted),
                ),

                const SizedBox(height: 35),

                Text(
                  createAccount ? 'Create your account' : 'Welcome back',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: incoWhite,
                  ),
                ),

                const SizedBox(height: 25),

                if (createAccount) ...[
                  loginField(
                    controller: nameController,
                    label: 'Your name',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 14),
                ],

                loginField(
                  controller: emailController,
                  label: 'Email address',
                  icon: Icons.email_outlined,
                ),

                const SizedBox(height: 14),

                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  style: const TextStyle(color: incoWhite),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                    filled: true,
                    fillColor: incoPanel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: incoBorder),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: loading ? null : submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: incoBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(
                            createAccount
                                ? 'Create Account'
                                : 'Sign In',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 15),

                TextButton(
                  onPressed: loading
                      ? null
                      : () {
                          setState(() {
                            createAccount = !createAccount;
                          });
                        },
                  child: Text(
                    createAccount
                        ? 'Already have an account? Sign In'
                        : 'New to INCO? Create Account',
                    style: const TextStyle(color: incoWhite),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'INCO • Browse • Connect • Discover',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: incoMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget loginField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: label == 'Email address'
          ? TextInputType.emailAddress
          : TextInputType.text,
      style: const TextStyle(color: incoWhite),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: incoPanel,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: incoBorder),
        ),
      ),
    );
  }
}
// INCO MAIN APP

class IncoHome extends StatefulWidget {
  final String userName;
  final String userEmail;
  final VoidCallback onSignOut;

  const IncoHome({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.onSignOut,
  });

  @override
  State<IncoHome> createState() => _IncoHomeState();
}

class _IncoHomeState extends State<IncoHome> {
  int currentTab = 0;

  final List<Map<String, dynamic>> posts = [
    {
      'name': 'INCO World',
      'time': 'Just now',
      'content': 'Welcome to INCO! Browse, connect and discover.',
      'likes': 120,
      'comments': 18,
      'liked': false,
      'saved': false,
    },
    {
      'name': 'Daily Inspiration',
      'time': '2 hours ago',
      'content': 'Every big journey begins with one small step. Keep learning and keep building.',
      'likes': 85,
      'comments': 12,
      'liked': false,
      'saved': false,
    },
    {
      'name': 'Tech Community',
      'time': 'Yesterday',
      'content': 'What new technology are you excited to learn about?',
      'likes': 46,
      'comments': 9,
      'liked': false,
      'saved': false,
    },
  ];

  void addPost(String content) {
    if (content.trim().isEmpty) return;

    setState(() {
      posts.insert(0, {
        'name': widget.userName,
        'time': 'Just now',
        'content': content.trim(),
        'likes': 0,
        'comments': 0,
        'liked': false,
        'saved': false,
      });
      currentTab = 0;
    });
  }

  void openCreatePost() {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: incoPanel,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create a post',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: incoWhite,
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: controller,
                maxLines: 5,
                style: const TextStyle(color: incoWhite),
                decoration: InputDecoration(
                  hintText: 'What is on your mind?',
                  hintStyle: const TextStyle(color: incoMuted),
                  filled: true,
                  fillColor: incoBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Photo and video upload will be connected later.'),
                    ),
                  );
                },
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Photo / Video — coming later'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  final text = controller.text;
                  Navigator.pop(sheetContext);
                  addPost(text);
                  controller.dispose();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: incoBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Publish Post'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shield_rounded, color: incoBlue, size: 27),
            SizedBox(width: 8),
            Text(
              'INCO',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Search will be added later.')),
              );
            },
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notifications will be connected later.'),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: SafeArea(child: buildPage()),
      floatingActionButton: currentTab == 0 || currentTab == 1
          ? FloatingActionButton(
              onPressed: openCreatePost,
              backgroundColor: incoBlue,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: incoPanel,
        indicatorColor: incoBlue.withValues(alpha: 0.25),
        selectedIndex: currentTab,
        onDestinationSelected: (index) {
          setState(() => currentTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Community',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up),
            label: 'Trending',
          ),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline),
            label: 'Daily',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget buildPage() {
    switch (currentTab) {
      case 0:
        return homePage();
      case 1:
        return communityPage();
      case 2:
        return simplePage(
          'Trending',
          Icons.trending_up,
          'Discover popular posts and topics on INCO.',
        );
      case 3:
        return simplePage(
          'Daily',
          Icons.lightbulb_outline,
          'Your daily tips, questions and challenges will appear here.',
        );
      case 4:
        return simplePage(
          'Messages',
          Icons.chat_bubble_outline,
          'Your conversations will appear here after messaging is connected.',
        );
      default:
        return profilePage();
    }
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const Text(
          'YOUR COMMUNITY',
          style: TextStyle(
            color: incoMuted,
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 92,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              storyItem('Your Story', Icons.add),
              storyItem('INCO World', Icons.shield),
              storyItem('Daily Tips', Icons.lightbulb),
              storyItem('Technology', Icons.computer),
              storyItem('Community', Icons.groups),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Latest Posts',
              style: TextStyle(
                color: incoWhite,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => currentTab = 1),
              child: const Text('Community'),
            ),
          ],
        ),
        ...posts.map((post) => postCard(post)),
      ],
    );
  }

  Widget communityPage() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const Text(
          'Community',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: incoWhite,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Share ideas and connect with people.',
          style: TextStyle(color: incoMuted),
        ),
        const SizedBox(height: 18),
        ...posts.map((post) => postCard(post)),
      ],
    );
  }

  Widget storyItem(String title, IconData icon) {
    return Container(
      width: 76,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: incoPanel,
              border: Border.all(color: incoBlue, width: 2),
            ),
            child: Icon(icon, color: incoWhite, size: 25),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: incoMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget postCard(Map<String, dynamic> post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: incoPanel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: incoBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: incoBlue,
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post['name'],
                      style: const TextStyle(
                        color: incoWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      post['time'],
                      style: const TextStyle(
                        color: incoMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.more_horiz, color: incoMuted),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            post['content'],
            style: const TextStyle(
              color: incoWhite,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 15),
          const Divider(color: incoBorder),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    post['liked'] = !post['liked'];
                    post['likes'] += post['liked'] ? 1 : -1;
                  });
                },
                icon: Icon(
                  post['liked'] ? Icons.favorite : Icons.favorite_border,
                  color: post['liked'] ? Colors.redAccent : incoMuted,
                ),
                label: Text(
                  '${post['likes']}',
                  style: const TextStyle(color: incoMuted),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Comments will be added later.'),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.mode_comment_outlined,
                  color: incoMuted,
                ),
                label: Text(
                  '${post['comments']}',
                  style: const TextStyle(color: incoMuted),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    post['saved'] = !post['saved'];
                  });
                },
                icon: Icon(
                  post['saved'] ? Icons.bookmark : Icons.bookmark_border,
                  color: post['saved'] ? incoBlue : incoMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget simplePage(String title, IconData icon, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: incoBlue, size: 65),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: incoWhite,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: incoMuted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget profilePage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 42,
              backgroundColor: incoBlue,
              child: Icon(Icons.person, size: 45, color: Colors.white),
            ),
            const SizedBox(height: 15),
            Text(
              widget.userName,
              style: const TextStyle(
                color: incoWhite,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.userEmail,
              style: const TextStyle(color: incoMuted),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: widget.onSignOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

