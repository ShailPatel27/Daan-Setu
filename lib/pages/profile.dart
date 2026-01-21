import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';
import 'settings.dart';
import 'donation_history.dart';
import 'volunteer_stats.dart';
import 'change_password.dart'; 

class ProfileOptions extends StatefulWidget {
  final Map<String, dynamic> volunteer;

  const ProfileOptions({super.key, required this.volunteer});

  @override
  State<ProfileOptions> createState() => _ProfileOptionsState();
}

class _ProfileOptionsState extends State<ProfileOptions> {
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Log Out"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Log Out"),
            onPressed: () {
              Navigator.pop(context);
              _performLogout();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _performLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('userEmail');

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Logged out successfully.")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final volunteer = widget.volunteer;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text('Profile', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          children: [
            const SizedBox(height: 60),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                _buildProfileButton(
                  icon: Icons.volunteer_activism,
                  label: 'Donation History',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DonationHistoryPage(),
                      ),
                    );
                  },
                ),
                _buildProfileButton(
                  icon: Icons.bar_chart,
                  label: 'Volunteer Stats',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VolunteerStatsPage(
                          totalHours: 120,
                          completedTasks: 7,
                          upcomingTasks: 3,
                        ),
                      ),
                    );
                  },
                ),
                _buildProfileButton(
                  icon: Icons.person,
                  label: 'User Information',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            UserInfoPage(volunteer: volunteer),
                      ),
                    );
                  },
                ),
                _buildProfileButton(
                  icon: Icons.key,
                  label: 'Change Password',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ChangePasswordPage(volunteer: volunteer),
                      ),
                    );
                  },
                ),
                _buildProfileButton(
                  icon: Icons.settings,
                  label: 'Settings',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SettingsPage(
                            volunteer: widget.volunteer), 
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 40),
            _buildActionButton(
              label: 'Log Out',
              color: Colors.red,
              onTap: _showLogoutDialog,
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildProfileButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.05),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Colors.teal),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildActionButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class UserInfoPage extends StatelessWidget {
  final Map<String, dynamic> volunteer;

  const UserInfoPage({super.key, required this.volunteer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Information"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: Text("Name: ${volunteer['name'] ?? 'Not Available'}"),
            ),
            ListTile(
              leading: const Icon(Icons.email),
              title: Text("Email: ${volunteer['email'] ?? 'Not Available'}"),
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: Text("Phone: ${volunteer['phone'] ?? 'Not Available'}"),
            ),
            ListTile(
              leading: const Icon(Icons.house),
              title: Text("NGO: ${volunteer['ngo'] ?? 'Not Available'}"),
            ),
          ],
        ),
      ),
    );
  }
}
