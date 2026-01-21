import 'package:flutter/material.dart';
import '../main.dart';
import 'change_password.dart';

class SettingsPage extends StatefulWidget {
  final Map<String, dynamic> volunteer;

  const SettingsPage({super.key, required this.volunteer}); 

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notificationsEnabled = true;
  bool isDarkTheme = false;
  String selectedLanguage = 'English';

  void _chooseLanguage() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Select Language",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
        ),
        content: DropdownButtonFormField<String>(
          value: selectedLanguage,
          isExpanded: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.teal.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.teal, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          items: ['English', 'Hindi', 'Gujarati']
              .map((lang) => DropdownMenuItem(
                    value: lang,
                    child: Text(
                      lang,
                      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                    ),
                  ))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedLanguage = value);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Language set to $value", style: const TextStyle(color: Colors.white)),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final volunteer = widget.volunteer;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Settings", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00796B), Color(0xFF4DB6AC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSettingsSectionHeader("General"),
            _buildSettingsCard([
              _buildSwitchSetting(
                title: "Enable Notifications",
                icon: Icons.notifications_rounded,
                value: notificationsEnabled,
                onChanged: (val) => setState(() => notificationsEnabled = val),
                activeColor: Colors.teal,
              ),
              _buildSwitchSetting(
                title: "Dark Mode",
                icon: isDarkTheme ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                value: isDarkTheme,
                onChanged: (val) {
                  setState(() => isDarkTheme = val);
                  themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                },
                activeColor: Colors.deepPurple,
              ),
              _buildListSetting(
                title: "Language",
                subtitle: selectedLanguage,
                icon: Icons.language_rounded,
                onTap: _chooseLanguage,
              ),
            ]),
            const SizedBox(height: 30),

            _buildSettingsSectionHeader("Security & Privacy"),
            _buildSettingsCard([
              _buildListSetting(
                title: "Change Password",
                icon: Icons.key,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChangePasswordPage(volunteer: volunteer), // pass data
                    ),
                  );
                },
              ),
              _buildListSetting(
                title: "Privacy Policy",
                icon: Icons.privacy_tip_rounded,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyPage()));
                },
              ),
              _buildListSetting(
                title: "Terms of Service",
                icon: Icons.description_rounded,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const TermsOfServicePage()));
                },
              ),
            ]),
            const SizedBox(height: 30),

            _buildSettingsSectionHeader("App Information"),
            _buildSettingsCard([
              _buildListSetting(
                title: "Help & Support",
                icon: Icons.support_agent_rounded,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpAndSupportPage()));
                },
              ),
              _buildListSetting(
                title: "About App",
                icon: Icons.info_outline_rounded,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutAppPage()));
                },
              ),
            ]),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 10.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodyLarge!.color,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: children
              .map((item) => Column(
                    children: [
                      item,
                      if (item != children.last)
                        Divider(
                          indent: 70,
                          endIndent: 20,
                          height: 0,
                          thickness: 0.8,
                          color: Colors.grey.shade200,
                        ),
                    ],
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildSwitchSetting({
    required String title,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color activeColor,
  }) {
    return SwitchListTile(
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          color: Theme.of(context).textTheme.bodyLarge!.color,
          fontWeight: FontWeight.w500,
        ),
      ),
      secondary: Icon(icon, color: activeColor, size: 28),
      value: value,
      onChanged: onChanged,
      activeColor: activeColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }

  Widget _buildListSetting({
    required String title,
    String? subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Color? trailingColor,
  }) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          color: Theme.of(context).textTheme.bodyLarge!.color,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey))
          : null,
      leading: Icon(icon, color: Colors.teal.shade600, size: 28),
      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 18, color: trailingColor ?? Colors.grey.shade400),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }
}

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "Privacy Policy",
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00796B), Color(0xFF4DB6AC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Last updated: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
              style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 20),
            _buildPolicySectionHeader("1. Introduction"),
            _buildPolicyText(
                "Welcome to Volunteer Connect! Your privacy is critically important to us. This Privacy Policy describes how we collect, use, and protect your personal information when you use our mobile application."),
            _buildPolicySectionHeader("2. Information We Collect"),
            _buildPolicyText(
                "We collect information that helps us provide and improve our services. This includes:"),
            _buildPolicyBulletPoint(
                "Personal Information: Such as your name, email, and contact details provided during registration."),
            _buildPolicyBulletPoint(
                "Donation Data: Information related to your donations, including item type, quantity, and associated NGOs."),
            _buildPolicyBulletPoint(
                "Usage Data: Information on how you access and use the app."),
            _buildPolicySectionHeader("3. How We Use Your Information"),
            _buildPolicyText("Your information is used to:"),
            _buildPolicyBulletPoint(
                "Manage your volunteer profile and activities."),
            _buildPolicyBulletPoint("Process and track your donations."),
            _buildPolicyBulletPoint(
                "Improve our app's features and user experience."),
            _buildPolicyBulletPoint(
                "Communicate with you regarding app updates or important notices."),
            _buildPolicySectionHeader("4. Data Sharing and Disclosure"),
            _buildPolicyText(
                "We do not sell or rent your personal information to third parties. We may share information with:"),
            _buildPolicyBulletPoint(
                "Service Providers: Third-party vendors performing services on our behalf (e.g., cloud hosting, analytics)."),
            _buildPolicyBulletPoint(
                "Legal Requirements: If required by law or in response to valid requests by public authorities."),
            _buildPolicySectionHeader("5. Data Security"),
            _buildPolicyText(
                "We implement robust security measures to protect your data from unauthorized access, alteration, disclosure, or destruction."),
            _buildPolicySectionHeader("6. Your Rights"),
            _buildPolicyText(
                "You have the right to access, update, or delete your personal information. Please contact us to exercise these rights."),
            _buildPolicySectionHeader("7. Changes to This Policy"),
            _buildPolicyText(
                "We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page."),
            _buildPolicySectionHeader("8. Contact Us"),
            _buildPolicyText(
                "If you have any questions about this Privacy Policy, please contact us at support@example.com."),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicySectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0, bottom: 10.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.teal.shade700,
        ),
      ),
    );
  }

  Widget _buildPolicyText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style:
            const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
      ),
    );
  }

  Widget _buildPolicyBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 15.0, bottom: 5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ",
              style: TextStyle(fontSize: 16, color: Colors.black87)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 16, height: 1.5, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}


class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "Terms of Service",
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00796B), Color(0xFF4DB6AC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Effective date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
              style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 20),
            _buildPolicySectionHeader("1. Acceptance of Terms"),
            _buildPolicyText(
                "By accessing or using the Volunteer Connect mobile application (the \"App\"), you agree to be bound by these Terms of Service (\"Terms\"). If you disagree with any part of the terms, then you may not access the App."),
            _buildPolicySectionHeader("2. User Accounts"),
            _buildPolicyText(
                "When you create an account with us, you must provide us with information that is accurate, complete, and current at all times. Failure to do so constitutes a breach of the Terms, which may result in immediate termination of your account on our Service."),
            _buildPolicySectionHeader("3. Content"),
            _buildPolicyText(
                "Our App allows you to post, link, store, share and otherwise make available certain information, text, graphics, videos, or other material (\"Content\"). You are responsible for the Content that you post on or through the App, including its legality, reliability, and appropriateness."),
            _buildPolicySectionHeader("4. Prohibited Uses"),
            _buildPolicyText(
                "You may use the App only for lawful purposes and in accordance with Terms. You agree not to use the App:"),
            _buildPolicyBulletPoint(
                "In any way that violates any applicable national or international law or regulation."),
            _buildPolicyBulletPoint(
                "For the purpose of exploiting, harming, or attempting to exploit or harm minors in any way."),
            _buildPolicyBulletPoint(
                "To transmit, or procure the sending of, any advertising or promotional material, including any \"junk mail,\" \"chain letter,\" \"spam,\" or any other similar solicitation."),
            _buildPolicySectionHeader("5. Intellectual Property"),
            _buildPolicyText(
                "The App and its original content (excluding Content provided by users), features and functionality are and will remain the exclusive property of Volunteer Connect and its licensors."),
            _buildPolicySectionHeader("6. Termination"),
            _buildPolicyText(
                "We may terminate or suspend your account immediately, without prior notice or liability, for any reason whatsoever, including without limitation if you breach the Terms."),
            _buildPolicySectionHeader("7. Governing Law"),
            _buildPolicyText(
                "These Terms shall be governed and construed in accordance with the laws of [Your Country/State], without regard to its conflict of law provisions."),
            _buildPolicySectionHeader("8. Changes to Terms"),
            _buildPolicyText(
                "We reserve the right, at our sole discretion, to modify or replace these Terms at any time. We will provide at least 30 days' notice prior to any new terms taking effect."),
            _buildPolicySectionHeader("9. Contact Us"),
            _buildPolicyText(
                "If you have any questions about these Terms, please contact us at support@example.com."),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicySectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0, bottom: 10.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.teal.shade700,
        ),
      ),
    );
  }

  Widget _buildPolicyText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style:
            const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
      ),
    );
  }

  Widget _buildPolicyBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 15.0, bottom: 5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ",
              style: TextStyle(fontSize: 16, color: Colors.black87)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 16, height: 1.5, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}


class HelpAndSupportPage extends StatelessWidget {
  const HelpAndSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "Help & Support",
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00796B), Color(0xFF4DB6AC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome to Help & Support!",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge!.color,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              "Here you can find answers to common questions and get assistance with using the Volunteer Connect app.",
              style:
                  TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            const SizedBox(height: 30),
            _buildSectionHeader("Frequently Asked Questions"),
            _buildFAQItem(
              "How do I log a new donation?",
              "Navigate to the 'Donations' section from the home screen and tap the '+' icon to add details of your new donation.",
            ),
            _buildFAQItem(
              "Can I see my past volunteer hours?",
              "Yes, go to your 'Profile' and then select 'Volunteer Stats' to view your aggregated volunteer data.",
            ),
            _buildFAQItem(
              "What if I forget my password?",
              "On the login screen, there is a 'Forgot Password' option. Follow the instructions there to reset your password.",
            ),
            const SizedBox(height: 30),
            _buildSectionHeader("Contact Support"),
            _buildContactOption(
              icon: Icons.email_rounded,
              title: "Email Support",
              subtitle: "Send us an email for detailed inquiries.",
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Opening Email Client...")),
                );
                
              },
            ),
            _buildContactOption(
              icon: Icons.call_rounded,
              title: "Call Us",
              subtitle: "Speak directly with our support team.",
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Initiating Call...")),
                );
                
              },
            ),
            _buildContactOption(
              icon: Icons.chat_bubble_rounded,
              title: "Live Chat",
              subtitle: "Chat with a support agent instantly.",
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Opening Live Chat...")),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.teal.shade700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ExpansionTile(
        title: Text(
          question,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.teal.shade800,
          ),
        ),
        childrenPadding: const EdgeInsets.all(16.0).copyWith(top: 0),
        children: [
          Text(
            answer,
            style: const TextStyle(
                fontSize: 15, color: Colors.black87, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildContactOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Icon(icon, color: Colors.teal, size: 30),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.teal.shade800,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            size: 18, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}

class AboutAppPage extends StatelessWidget {
  const AboutAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "About App",
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00796B), Color(0xFF4DB6AC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.volunteer_activism_rounded,
              size: 120,
              color: Colors.teal.shade700,
            ),
            const SizedBox(height: 20),
            Text(
              "DAAN SETU",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.teal.shade800,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Version 1.2.9",
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 30),
            const Text(
              "DAAN SETU is a dedicated mobile application designed to streamline the process of managing donations and volunteer tasks. Our mission is to empower volunteers and NGOs by providing intuitive tools for tracking contributions, viewing statistics, and connecting with various charitable initiatives.",
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 16, color: Colors.black87, height: 1.6),
            ),
            const SizedBox(height: 30),
            _buildAboutInfoRow(Icons.code_rounded, "Developed by",
                "Preet Chauhan, Nisarg Patel, Sujal Patel, Shail Patel, Dev Thakkar, Jay Chudasama"),
            _buildAboutInfoRow(
                Icons.email_rounded, "Contact Support", "DaanSetu@gmail.com"),
            _buildAboutInfoRow(
                Icons.copyright_rounded, "Copyright", "© 2025 Daan Setu"),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, 
        children: [
          Icon(icon, color: Colors.teal.shade600, size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                Text(
                  value,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal.shade800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
