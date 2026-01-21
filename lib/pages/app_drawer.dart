// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_page.dart';
import 'donation_history.dart';
import 'volunteer_stats.dart';
import 'settings.dart';
import 'profile.dart';
import 'your_events.dart';
import 'my_tasks.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer>
    with SingleTickerProviderStateMixin {
  bool isLoggedIn = false;
  Map<String, dynamic>? volunteer;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _loadLoginState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (loggedIn) {
      final email = prefs.getString('userEmail') ?? '';
      final snapshot = await FirebaseFirestore.instance
          .collection('volunteer')
          .where('email', isEqualTo: email)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          isLoggedIn = true;
          volunteer = snapshot.docs.first.data();
        });
      }
    }
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('userEmail');

    setState(() {
      isLoggedIn = false;
      volunteer = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Logged out successfully")),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: FadeTransition(
        opacity: _animation,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerHeader(),
                  if (!isLoggedIn)
                    _buildAnimatedTile(
                      icon: Icons.login,
                      title: 'Login',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        ).then((_) {
                          _loadLoginState(); 
                        });
                      },
                    ),
                  if (isLoggedIn) ...[
                    _buildAnimatedTile(
                      icon: Icons.event_available,
                      title: 'Your Events',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const YourEventsPage(),
                          ),
                        );
                      },
                    ),
                    _buildAnimatedTile(
                      icon: Icons.task,
                      title: 'My Tasks', 
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyTasksPage(),
                          ),
                        );
                      },
                    ),
                    _buildAnimatedTile(
                      icon: Icons.history,
                      title: 'Donation History',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const DonationHistoryPage()),
                        );
                      },
                    ),
                    _buildAnimatedTile(
                      icon: Icons.bar_chart,
                      title: 'Volunteer Stats',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const VolunteerStatsPage(
                              totalHours: 120,
                              completedTasks: 7,
                              upcomingTasks: 3,
                            ),
                          ),
                        );
                      },
                    ),
                    _buildAnimatedTile(
                      icon: Icons.person,
                      title: 'User Info',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                UserInfoPage(volunteer: volunteer!),
                          ),
                        );
                      },
                    ),
                    _buildAnimatedTile(
                      icon: Icons.settings,
                      title: 'Settings',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                SettingsPage(volunteer: volunteer!),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    _buildAnimatedTile(
                      icon: Icons.logout,
                      title: 'Logout',
                      color: Colors.red.shade600,
                      onTap: _logout,
                    ),
                  ],
                ],
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return UserAccountsDrawerHeader(
      accountName: Text(
        volunteer?['name'] ?? 'Welcome!',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      accountEmail: Text(
        volunteer?['email'] ?? 'Log in to access more features',
        style: const TextStyle(fontSize: 14, color: Colors.white70),
      ),
      currentAccountPicture: CircleAvatar(
        backgroundColor: Colors.white,
        child: Icon(Icons.person, color: Colors.teal.shade700, size: 40),
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal, Colors.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  Widget _buildAnimatedTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    Color color = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(fontSize: 16, color: color)),
      onTap: onTap,
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
    );
  }

  Widget _buildFooter() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 20.0, top: 10),
      child: Column(
        children: [
          Text(
            '🇮🇳 Made in INDIA',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'v1.2.9',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
