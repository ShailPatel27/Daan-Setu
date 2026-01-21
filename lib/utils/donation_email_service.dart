// ignore_for_file: avoid_print

import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> sendDonationEmail({
  required String userName,
  required String userEmail,
  required String item,
  required String ngo,
  required String quantity,
  required String mobile,
  required String address,
}) async {
  const serviceId = 'service_8wo8waq';
  const templateId = 'template_c43c10f';
  const userId = 'bnia-p3NJ8t3axzHW';

  final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

  final payload = {
    'service_id': serviceId,
    'template_id': templateId,
    'user_id': userId,
    'template_params': {
      'user_name': userName,
      'user_email': userEmail,
      'item': item,
      'ngo': ngo,
      'quantity': quantity,
      'mobile': mobile,
      'address': address,
      'date': DateTime.now().toLocal().toString().split(" ")[0],
    },
  };

  try {
    print("📦 Sending email with payload: ${jsonEncode(payload)}");

    final response = await http.post(
      url,
      headers: {
        'origin': 'http://localhost',
        'Content-Type': 'application/json',
      },
      body: json.encode(payload),
    );

    print("📬 Status Code: ${response.statusCode}");
    print("📬 Response Body: ${response.body}");

    if (response.statusCode == 200) {
      print("✅ Email sent successfully");
    } else {
      print("❌ Email failed to send");
    }
  } catch (e) {
    print("💥 Exception occurred: $e");
  }
}
