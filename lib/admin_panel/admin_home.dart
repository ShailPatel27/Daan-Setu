// ignore_for_file: use_build_context_synchronously

import 'package:daansetu/admin_panel/volunteers_requests.dart';
import 'package:daansetu/pages/home.dart';
import 'package:flutter/material.dart';
import 'events_management.dart';
import 'donation_management.dart';
import 'task_assignment.dart';
import 'ngo_admin_drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NGOAdminHomePage extends StatelessWidget {
  const NGOAdminHomePage({super.key});

  Future<void> _navigateToDonations(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final ngoName = prefs.getString('ngoName');

    if (ngoName != null && ngoName.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DonationPage(ngoName: ngoName)),
      );
    } else {
      debugPrint("NGO name not found in SharedPreferences.");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Could not load NGO name. Please log in again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        title: const Text('NGO Admin', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      drawer: const NGOAdminDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(5),
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => AdminEventPage()));
            },
            child: const InfoCard(
              title: "Manage Events",
              subtitle: "Create or update campaigns",
              imagePath: "assets/images/event.png",
            ),
          ),

          GestureDetector(
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              final ngoName = prefs.getString('ngoName');

              if (ngoName == null || ngoName.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text("Could not get NGO name. Please log in again.")),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VolunteerRequestsPage(ngoNameReq: ngoName),
                ),
              );
            },
            child: const InfoCard(
              title: "Volunteer Requests",
              subtitle: "Approve or reject volunteers",
              imagePath: "assets/images/register.png",
            ),
          ),

          GestureDetector(
            onTap: () => _navigateToDonations(context),
            child: const InfoCard(
              title: "Donations",
              subtitle: "Track and manage donations",
              imagePath: "assets/images/ngo.png",
            ),
          ),
          GestureDetector(
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              final ngoName = prefs.getString('ngoName');

              if (ngoName == null || ngoName.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text("Could not get NGO name. Please log in again.")),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AssignTaskPage(ngoName: ngoName),
                ),
              );
            },
            child: const InfoCard(
              title: "Assign Tasks",
              subtitle: "Assign tasks to volunteers",
              imagePath: "assets/images/schemes.png",
            ),
          ),
        ],
      ),
    );
  }
}
