


import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl =
    'https://zvrbkmvoyofnasqssnhu.supabase.co';

const String supabaseKey =
    'sb_publishable_GgUFgvk2DLQx_w2Jzbbkpw_kcix85oQ';

const Color incoBg = Color(0xFF080D18);
const Color incoPanel = Color(0xFF101A2C);
const Color incoBlue = Color(0xFF1678DB);
const Color incoWhite = Color(0xFFEDF3FF);
const Color incoMuted = Color(0xFF9EB0C9);
const Color incoBorder = Color(0xFF263B5C);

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
                            setState(() {
                              isLogin = !isLogin;
                            });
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

  Widget pageFor(String key) {
    switch (key) {
      case 'home':
        return FeedPage(title: 'Home', user: widget.user);

      case 'community':
        return FeedPage(title: 'Community', user: widget.user);

      case 'daily':
        return const SimplePage(
          title: 'Daily',
          message: 'Your daily tips, questions and challenges will appear here.',
          icon: Icons.wb_sunny_outlined,
        );

      case 'messages':
        return const SimplePage(
          title: 'Messages',
          message: 'Your INCO conversations will appear here.',
          icon: Icons.chat_bubble_outline,
        );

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

  NavigationDestination destinationFor(String key) {
    switch (key) {
      case 'home':
        return const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        );

      case 'community':
        return const NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          selectedIcon: Icon(Icons.groups),
          label: 'Community',
        );

      case 'daily':
        return const NavigationDestination(
          icon: Icon(Icons.wb_sunny_outlined),
          label: 'Daily',
        );

      case 'messages':
        return const NavigationDestination(
          icon: Icon(Icons.chat_outlined),
          selectedIcon: Icon(Icons.chat),
          label: 'Messages',
        );

      case 'profile':
        return const NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        );

      default:
        return const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          label: 'Home',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableTabs = [
      'home',
      'community',
      'daily',
      'messages',
      'profile',
    ].where((key) => config.isEnabled(key)).toList();

    if (availableTabs.isEmpty) {
      availableTabs.add('home');
    }

    if (selectedIndex >= availableTabs.length) {
      selectedIndex = 0;
    }

    final announcement = config.announcement.trim();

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
                  const Icon(
                    Icons.campaign_outlined,
                    color: incoBlue,
                  ),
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        backgroundColor: incoPanel,
        indicatorColor: incoBlue.withValues(alpha: 0.22),
        destinations: availableTabs.map(destinationFor).toList(),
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

  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  Future<void> loadPosts() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final result = await supabase
          .from('posts')
          .select()
          .order('created_at', ascending: false)
          .limit(50);

      posts = List<Map<String, dynamic>>.from(result);
    } catch (error) {
      errorMessage = error.toString();
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: loadPosts,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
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

          if (loading)
            const Padding(
              padding: EdgeInsets.all(35),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage != null)
            _errorView()
          else if (posts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(35),
              child: Text(
                'No posts found yet. Be the first to share something on INCO.',
                textAlign: TextAlign.center,
                style: TextStyle(color: incoMuted),
              ),
            )
          else
            ...posts.map((post) => _postCard(post)),
        ],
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
          style: const TextStyle(color: incoMuted, fontSize: 12),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: loadPosts,
          child: const Text('Try again'),
        ),
      ],
    );
  }

  Widget _postCard(Map<String, dynamic> post) {
    final content = (post['content'] ?? '').toString();
    final mediaUrl = (post['media_url'] ?? '').toString();
    final userId = (post['user_id'] ?? 'INCO user').toString();
    final createdAt = (post['created_at'] ?? '').toString();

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
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'INCO member',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        userId.length > 12
                            ? 'User ${userId.substring(0, 8)}'
                            : userId,
                        style: const TextStyle(
                          color: incoMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (createdAt.isNotEmpty)
                  const Icon(Icons.public, color: incoMuted, size: 19),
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
                        'Media could not be displayed.',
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
          style: const TextStyle(color: incoMuted, fontSize: 12),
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
          child: Icon(
            Icons.person,
            size: 45,
            color: Colors.white,
          ),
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
        ListTile(
          leading: const Icon(Icons.verified_user_outlined),
          title: const Text('Account'),
          subtitle: const Text('Your signed-in INCO account'),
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
