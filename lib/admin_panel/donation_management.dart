// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../utils/donation_email_service.dart'; 

class DonationPage extends StatelessWidget {
  final String ngoName;

  const DonationPage({super.key, required this.ngoName});

  Future<void> _approveDonation(
      DocumentSnapshot doc, BuildContext context) async {
    final data = doc.data() as Map<String, dynamic>;
    final donorEmail = data['email'] ?? '';
    final donorName = data['donorName'] ?? '';
    final item = data['item'] ?? '';
    final quantity = data['quantity']?.toString() ?? '';
    final address = data['address'] ?? '';
    final mobile = data['mobileNumber'] ?? '';
    final ngo = data['ngo'] ?? '';

    try {
      debugPrint('✅ Approving donation: ${doc.id} for $donorName');

      
      await FirebaseFirestore.instance
          .collection('donations')
          .doc(doc.id)
          .update({'status': 'approved'});

      debugPrint('✅ Firestore status updated successfully');

      
      await sendDonationEmail(
        userEmail: donorEmail,
        userName: donorName,
        item: item,
        quantity: quantity,
        address: address,
        mobile: mobile,
        ngo: ngo,
      );

      debugPrint('✅ Receipt email sent to $donorEmail');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Donation approved and receipt sent.")),
      );
    } catch (e) {
      debugPrint('❌ Error while approving donation: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error approving donation: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Donations'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('donations')
            .where('ngo', isEqualTo: ngoName)
            .where('status', isEqualTo: 'pending') 
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint("❌ Firestore snapshot error: ${snapshot.error}");
            return const Center(child: Text('Error loading donations.'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final donations = snapshot.data!.docs;

          if (donations.isEmpty) {
            debugPrint("ℹ️ No pending donations found for NGO: $ngoName");
            return const Center(child: Text("No pending donations."));
          }

          debugPrint("✅ Loaded ${donations.length} donation(s) for $ngoName");

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: donations.length,
            itemBuilder: (context, index) {
              final doc = donations[index];
              final data = doc.data() as Map<String, dynamic>;

              final donorName = data['donorName'] ?? "Anonymous";
              final amount = data['amount'] ?? 0;
              final item = data['item'] ?? "-";
              final method = data['method'] ?? "-";
              final mobile = data['mobileNumber'] ?? "-";
              final email = data['email'] ?? "-";
              final quantity = data['quantity'] ?? "-";
              final purpose = data['purpose'] ?? "-";
              final address = data['address'] ?? "-";
              final timestamp = data['timestamp'] as Timestamp?;

              final dateStr = timestamp != null
                  ? DateFormat('dd MMM yyyy, hh:mm a')
                      .format(timestamp.toDate())
                  : "Unknown date";

              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("🧑 Donor: $donorName",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 6),
                      Text("📞 Mobile: $mobile"),
                      Text("✉️ Email: $email"),
                      const SizedBox(height: 6),
                      Text("🎯 Purpose: $purpose"),
                      Text("📍 Address: $address"),
                      const SizedBox(height: 6),
                      Text("🎁 Item: $item x $quantity"),
                      Text("💰 Amount: ₹$amount via $method"),
                      const SizedBox(height: 6),
                      Text("🕒 Date: $dateStr",
                          style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => _approveDonation(doc, context),
                        icon:
                            const Icon(Icons.check_circle, color: Colors.white),
                        label: const Text("Approve Donation"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
