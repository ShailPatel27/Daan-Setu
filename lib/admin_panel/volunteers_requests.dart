// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:daansetu/utils/volunteer_verification_email_service.dart';
import 'dart:math';
import 'package:bcrypt/bcrypt.dart';

class VolunteerRequestsPage extends StatefulWidget {
  final String ngoNameReq;
  const VolunteerRequestsPage({super.key,  required this.ngoNameReq});

  @override
  State<VolunteerRequestsPage> createState() => _VolunteerRequestsPageState();
}

class _VolunteerRequestsPageState extends State<VolunteerRequestsPage> {
  late Future<List<Map<String, dynamic>>> _requestsFuture;

  @override
  void initState() {
    super.initState();
    _requestsFuture = fetchRequests();
  }

  Future<List<Map<String, dynamic>>> fetchRequests() async {
    final requestsSnap = await FirebaseFirestore.instance
      .collection('volunteer-request')
      .where('ngo', isEqualTo: widget.ngoNameReq) 
      .get();
      

  return requestsSnap.docs.map((doc) => doc.data()).toList();
  }

  String generateRandomPassword(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random();
    return List.generate(length, (index) => chars[rand.nextInt(chars.length)]).join();
  }

  Future<void> verifyVolunteer(Map<String, dynamic> request) async {
    final ngoSnap = await FirebaseFirestore.instance
        .collection('ngos')
        .where('name', isEqualTo: request['ngo'])
        .limit(1)
        .get();

    if (ngoSnap.docs.isEmpty) return;

    final ngo = ngoSnap.docs.first.data();
    final password = generateRandomPassword(8);
    final hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());

    await FirebaseFirestore.instance.collection('volunteer').add({
      'name': request['name'],
      'email': request['email'],
      'ngo': request['ngo'],
      'phone': request['phone'].toString(),
      'password': hashedPassword,
    });

    await FirebaseFirestore.instance
        .collection('volunteer-request')
        .where('email', isEqualTo: request['email'])
        .get()
        .then((snap) {
      for (var doc in snap.docs) {
        doc.reference.delete();
      }
    });

    await sendVolunteerApprovalEmail(
      userName: request['name'],
      userEmail: request['email'],
      ngoName: request['ngo'],
      ngoEmail: ngo['email'],
      ngoPhone: ngo['phone'].toString(),
      password: password,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ ${request['name']} verified successfully!")),
    );

    setState(() {
      _requestsFuture = fetchRequests();
    });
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
        title: const Text('Volunteer Requests', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _requestsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No requests available'));
          }

          final requests = snapshot.data!;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                children: requests.map((request) {
                  return VolunteerCard(
                    name: request['name'],
                    email: request['email'],
                    phone: request['phone'].toString(),
                    ngo: request['ngo'],
                    gender: request['gender'] ?? 'male',
                    onVerify: () => verifyVolunteer(request),
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class VolunteerCard extends StatelessWidget {
  final String name;
  final String email;
  final String phone;
  final String ngo;
  final String gender;
  final VoidCallback onVerify;

  const VolunteerCard({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.ngo,
    required this.gender,
    required this.onVerify,
  });

  @override
  Widget build(BuildContext context) {
    final avatarColor = gender.toLowerCase() == 'female'
        ? Colors.pinkAccent
        : Colors.blueAccent;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 40),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: avatarColor,
            child: const Icon(Icons.person, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text('✉️ $email',
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
                Text('📞 $phone',
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
                Text('🏢 $ngo',
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onVerify,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Verify'),
          )
        ],
      ),
    );
  }
}
