
import 'package:flutter/material.dart';

void main() {
  runApp(const IncoApp());
}

const Color bg = Color(0xFF080D18);
const Color panel = Color(0xFF101A2C);
const Color blue = Color(0xFF1678DB);
const Color white = Color(0xFFEDF3FF);
const Color muted = Color(0xFF9EB0C9);
const Color border = Color(0xFF263B5C);

class IncoApp extends StatelessWidget {
  const IncoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'INCO',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const IncoHome(),
    );
  }
}

class IncoHome extends StatefulWidget {
  const IncoHome({super.key});

  @override
  State<IncoHome> createState() => _IncoHomeState();
}

class _IncoHomeState extends State<IncoHome> {
  int currentTab = 0;

  final List<Map<String, dynamic>> posts = [
    {
      'name': 'INCO World',
      'username': '@incoworld',
      'time': '2 hours ago',
      'content': 'Welcome to INCO! Browse, connect and discover. '
          'A new community experience starts here.',
      'likes': 128,
      'comments': 24,
      'liked': false,
      'saved': false,
      'symbol': '🌍',
    },
    {
      'name': 'Daily Inspiration',
      'username': '@dailyinspiration',
      'time': '4 hours ago',
      'content': 'Every big achievement starts with one small step. '
          'Keep learning, keep building and never stop growing.',
      'likes': 86,
      'comments': 12,
      'liked': false,
      'saved': false,
      'symbol': '✨',
    },
    {
      'name': 'Tech Community',
      'username': '@techcommunity',
      'time': 'Yesterday',
      'content': 'Technology gives us new ways to learn, create '
          'and share ideas with the world.',
      'likes': 53,
      'comments': 8,
      'liked': false,
      'saved': false,
      'symbol': '💻',
    },
  ];

  final List<String> tabs = [
    'Home',
    'Community',
    'Trending',
    'Daily',
    'Messages',
    'Profile',
  ];

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void createPost() {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create a post',
                style: TextStyle(
                  color: white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                maxLines: 5,
                style: const TextStyle(color: white),
                decoration: InputDecoration(
                  hintText: "What's happening?",
                  hintStyle: const TextStyle(color: muted),
                  filled: true,
                  fillColor: bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => message(
                  'Photo and video upload will be connected later.',
                ),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Photo / Video'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: white,
                ),
                onPressed: () {
                  if (controller.text.trim().isEmpty) return;

                  setState(() {
                    posts.insert(0, {
                      'name': 'INCO User',
                      'username': '@newuser',
                      'time': 'Just now',
                      'content': controller.text.trim(),
                      'likes': 0,
                      'comments': 0,
                      'liked': false,
                      'saved': false,
                      'symbol': '👤',
                    });
                  });

                  Navigator.pop(context);
                  message('Post added to your local feed!');
                },
                child: const Text('Publish Post'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: blue),
            ),
            child: const Center(
              child: Text('🛡️', style: TextStyle(fontSize: 23)),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'INCO',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: white,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => message('Notifications will be connected later.'),
            icon: const Icon(Icons.notifications_none, color: white),
          ),
          IconButton(
            onPressed: () => message('Search is coming soon.'),
            icon: const Icon(Icons.search, color: white),
          ),
        ],
      ),
    );
  }

  Widget stories() {
    final people = [
      ['Your Story', '➕'],
      ['INCO', '🛡️'],
      ['Creator', '🎨'],
      ['News', '📰'],
      ['Tech', '💻'],
      ['World', '🌍'],
    ];

    return SizedBox(
      height: 105,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: people.map((person) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Column(
              children: [
                Container(
                  width: 61,
                  height: 61,
                  decoration: BoxDecoration(
                    color: panel,
                    shape: BoxShape.circle,
                    border: Border.all(color: blue, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      person[1],
                      style: const TextStyle(fontSize: 25),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  person[0],
                  style: const TextStyle(fontSize: 11, color: muted),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget postCard(int index) {
    final post = posts[index];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 7, 12, 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF263B5C),
                child: Text(
                  post['symbol'],
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post['name'],
                      style: const TextStyle(
                        color: white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${post['username']} · ${post['time']}',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => message('More post options coming soon.'),
                icon: const Icon(Icons.more_horiz, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            post['content'],
            style: const TextStyle(
              color: white,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 17),
          const Divider(color: border),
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
                  post['liked']
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: post['liked'] ? Colors.redAccent : muted,
                ),
                label: Text(
                  '${post['likes']}',
                  style: const TextStyle(color: muted),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  message('Comments will be connected to Supabase later.');
                },
                icon: const Icon(Icons.chat_bubble_outline, color: muted),
                label: Text(
                  '${post['comments']}',
                  style: const TextStyle(color: muted),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    post['saved'] = !post['saved'];
                  });
                  message(
                    post['saved'] ? 'Post saved!' : 'Post unsaved.',
                  );
                },
                icon: Icon(
                  post['saved'] ? Icons.bookmark : Icons.bookmark_border,
                  color: post['saved'] ? blue : muted,
                ),
              ),
              IconButton(
                onPressed: () => message('Share feature coming soon.'),
                icon: const Icon(Icons.share_outlined, color: muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget homeFeed() {
    return ListView(
      children: [
        header(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Discover your world',
                  style: TextStyle(
                    color: white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: createPost,
                icon: const Icon(Icons.add_circle, color: blue, size: 32),
              ),
            ],
          ),
        ),
        stories(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 5),
          child: Row(
            children: [
              const Text(
                'Latest Posts',
                style: TextStyle(
                  color: white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => currentTab = 1),
                child: const Text('Community'),
              ),
            ],
          ),
        ),
        for (int i = 0; i < posts.length; i++) postCard(i),
      ],
    );
  }

  Widget simplePage(
    String title,
    String description,
    IconData icon,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: blue, size: 65),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget currentPage() {
    switch (currentTab) {
      case 0:
        return homeFeed();
      case 1:
        return ListView(
          children: [
            header(),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Community',
                style: TextStyle(
                  color: white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            for (int i = 0; i < posts.length; i++) postCard(i),
          ],
        );
      case 2:
        return simplePage(
          'Trending',
          'Discover popular conversations and posts. Trending content will be connected later.',
          Icons.trending_up,
        );
      case 3:
        return simplePage(
          'Daily',
          'Your daily news, tips, questions and challenges will appear here.',
          Icons.wb_sunny_outlined,
        );
      case 4:
        return simplePage(
          'Messages',
          'Your private conversations will appear here.',
          Icons.chat_bubble_outline,
        );
      default:
        return simplePage(
          'Your Profile',
          'Your INCO profile, posts, followers and settings will appear here.',
          Icons.person_outline,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: currentPage()),
      floatingActionButton: currentTab == 0 || currentTab == 1
          ? FloatingActionButton(
              backgroundColor: blue,
              foregroundColor: white,
              onPressed: createPost,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: blue.withValues(alpha: 0.25),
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
            icon: Icon(Icons.wb_sunny_outlined),
            label: 'Daily',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}


