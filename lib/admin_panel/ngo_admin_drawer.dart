// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../pages/login_page.dart';
import 'events_management.dart';
import 'volunteers_requests.dart';
import 'donation_management.dart';
import 'admin_task_overview.dart'; 

class NGOAdminDrawer extends StatefulWidget {
  const NGOAdminDrawer({super.key});

  @override
  State<NGOAdminDrawer> createState() => _NGOAdminDrawerState();
}

class _NGOAdminDrawerState extends State<NGOAdminDrawer>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? ngoAdmin;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _loadAdminData();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  Future<void> _loadAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('userEmail') ?? '';

    final snapshot = await FirebaseFirestore.instance
        .collection('ngos')
        .where('email', isEqualTo: email)
        .get();

    if (snapshot.docs.isNotEmpty) {
      setState(() {
        ngoAdmin = snapshot.docs.first.data();
      });
    }
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Logged out successfully")),
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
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
                  
                  _buildTile(Icons.event_note, 'Manage Events', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AdminEventPage()),
                    );
                  }),
                  _buildTile(Icons.verified_user, 'Approve Volunteers', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const VolunteerRequestsPage(ngoNameReq: "seva kar")),
                    );
                  }),
                  _buildTile(Icons.card_giftcard, 'Manage Donations', () {
                    if (ngoAdmin != null && ngoAdmin!['name'] != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DonationPage(ngoName: ngoAdmin!['name']),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text("NGO name not found. Try again later.")),
                      );
                    }
                  }),

                  
                  _buildTile(Icons.assignment_turned_in, 'Manage Tasks', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminTaskOverviewPage(),
                      ),
                    );
                  }),

                  _buildTile(Icons.settings, 'Admin Settings', () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Settings page coming soon.")),
                    );
                  }),

                  const Divider(),
                  _buildTile(Icons.logout, 'Logout', _logout,
                      color: Colors.red),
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
        ngoAdmin?['name'] ?? 'NGO Admin',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      accountEmail: Text(
        ngoAdmin?['email'] ?? 'admin@example.com',
        style: const TextStyle(fontSize: 14, color: Colors.white70),
      ),
      currentAccountPicture: const CircleAvatar(
        backgroundColor: Colors.white,
        child: Icon(Icons.admin_panel_settings, color: Colors.teal, size: 40),
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal, Colors.blueAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  Widget _buildTile(IconData icon, String title, VoidCallback onTap,
      {Color color = Colors.black87}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color, fontSize: 16)),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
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
                color: Colors.black54),
          ),
          SizedBox(height: 4),
          Text(
            'Admin v1.0.0',
            style: TextStyle(
                fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
