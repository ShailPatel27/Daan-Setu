import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SchemesPage extends StatelessWidget {
  const SchemesPage({super.key});

  Future<List<Map<String, dynamic>>> fetchSchemes() async {
    final snapshot = await FirebaseFirestore.instance.collection('schemes').get();
    return snapshot.docs.map((doc) => doc.data()).toList();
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
        title: const Text('Schemes', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white),
            onPressed: () {
              // Profile action
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchSchemes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No schemes available'));
          }

          final schemes = snapshot.data!;
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                children: schemes.map((scheme) {
                  return SchemeCard(
                    title: scheme['title'] ?? 'Untitled',
                    ngo: scheme['ngo'] ?? 'Unknown NGO',
                    desc: scheme['description'] ?? 'No description available',
                    imagePath: scheme['img'] ?? 'assets/images/default.png',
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

class SchemeCard extends StatelessWidget {
  final String title;
  final String ngo;
  final String desc;
  final String imagePath;

  const SchemeCard({
    required this.title,
    required this.ngo,
    required this.desc,
    required this.imagePath,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 40),
      padding: const EdgeInsets.all(15),
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imagePath,
              height: 100,
              width: 100,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  ngo,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  desc,
                  style: const TextStyle(
                      fontSize: 12, color: Color.fromARGB(255, 56, 56, 56)),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
