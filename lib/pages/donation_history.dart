import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DonationHistoryPage extends StatefulWidget {
  const DonationHistoryPage({super.key});

  @override
  State<DonationHistoryPage> createState() => _DonationHistoryPageState();
}

class _DonationHistoryPageState extends State<DonationHistoryPage> {
  String selectedFilter = "All";
  String? userEmail;

  final List<Map<String, dynamic>> filterOptions = [
    {"name": "All", "icon": Icons.category_rounded},
    {"name": "Money", "icon": Icons.monetization_on_rounded},
    {"name": "Clothes", "icon": Icons.accessibility_new_rounded},
    {"name": "Books", "icon": Icons.menu_book_rounded},
    {"name": "Food", "icon": Icons.fastfood_rounded},
    {"name": "Toys", "icon": Icons.toys_rounded},
    {"name": "Medicine", "icon": Icons.medical_services_rounded},
    {"name": "Other", "icon": Icons.more_horiz_rounded},
  ];

  IconData _getIconForItemType(String itemType) {
    switch (itemType.toLowerCase()) {
      case 'money':
        return Icons.monetization_on_rounded;
      case 'clothes':
        return Icons.accessibility_new_rounded;
      case 'books':
        return Icons.menu_book_rounded;
      case 'food':
        return Icons.fastfood_rounded;
      case 'toys':
        return Icons.toys_rounded;
      case 'medicine':
        return Icons.medical_services_rounded;
      default:
        return Icons.redeem_rounded;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
  }

  void _loadUserEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('userEmail');
    debugPrint("Loaded user email from SharedPreferences: $email");

    if (email == null) {
      debugPrint("⚠️ userEmail is null. User might not be logged in properly.");
    }

    setState(() {
      userEmail = email;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text("Donation History",
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22)),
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
      body: userEmail == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: DropdownButtonFormField<String>(
                    value: selectedFilter,
                    decoration: InputDecoration(
                      labelText: "Filter by Item Type",
                      labelStyle: TextStyle(color: Colors.teal.shade800),
                      prefixIcon: Icon(Icons.filter_list_rounded,
                          color: Colors.teal.shade600),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(color: Colors.teal.shade300)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide:
                              const BorderSide(color: Colors.teal, width: 2)),
                      fillColor: Colors.white,
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                    ),
                    items: filterOptions.map((item) {
                      return DropdownMenuItem<String>(
                        value: item["name"],
                        child: Row(
                          children: [
                            Icon(item["icon"],
                                color: Colors.teal.shade700, size: 20),
                            const SizedBox(width: 10),
                            Text(item["name"],
                                style: TextStyle(color: Colors.teal.shade800)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedFilter = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 15),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('donations')
                        .where('email', isEqualTo: userEmail)
                        .orderBy('timestamp', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                            child: CircularProgressIndicator(
                                color: Colors.teal.shade600));
                      }

                      if (snapshot.hasError) {
                        debugPrint(
                            "❌ Firestore stream error: ${snapshot.error}");
                        return Center(
                            child: Text("Error: ${snapshot.error}",
                                style: const TextStyle(color: Colors.red)));
                      }

                      if (!snapshot.hasData) {
                        debugPrint("📭 No snapshot data received.");
                        return const Center(child: Text("No donations found."));
                      }

                      final docs = snapshot.data!.docs;

                      if (docs.isEmpty) {
                        debugPrint(
                            "ℹ️ No donation documents found for email: $userEmail");
                        return const Center(child: Text("No donations found."));
                      }

                      final filteredDocs = selectedFilter == "All"
                          ? docs
                          : docs.where((doc) {
                              final item =
                                  doc['item']?.toString().toLowerCase();
                              return item == selectedFilter.toLowerCase();
                            }).toList();

                      debugPrint(
                          "✅ Showing ${filteredDocs.length} donations for filter: $selectedFilter");

                      return ListView.builder(
                        itemCount: filteredDocs.length,
                        itemBuilder: (context, index) {
                          final donation = filteredDocs[index].data()
                              as Map<String, dynamic>;

                          final timestamp = donation['timestamp']?.toDate();
                          final formattedDate = timestamp != null
                              ? "${timestamp.day.toString().padLeft(2, '0')}/${timestamp.month.toString().padLeft(2, '0')}/${timestamp.year}"
                              : "N/A";

                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                            elevation: 5,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                              _getIconForItemType(
                                                  donation['item'] ?? ''),
                                              color: Colors.teal),
                                          const SizedBox(width: 10),
                                          Text(
                                            donation['item'] ?? 'N/A',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        formattedDate,
                                        style:
                                            const TextStyle(color: Colors.grey),
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text("NGO: ${donation['ngo'] ?? 'N/A'}"),
                                  Text(
                                      "Quantity: ${donation['quantity'] ?? 'N/A'}"),
                                  Text(
                                      "Address: ${donation['address'] ?? 'N/A'}"),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.info,
                                        color: donation['status'] == 'approved'
                                            ? Colors.green
                                            : Colors.amber,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        "Status: ${donation['status']?.toString().toUpperCase() ?? 'PENDING'}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color:
                                              donation['status'] == 'approved'
                                                  ? Colors.green
                                                  : Colors.amber,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                )
              ],
            ),
    );
  }
}
