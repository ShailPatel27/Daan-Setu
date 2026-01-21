// ignore_for_file: avoid_print

import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> sendVolunteerApprovalEmail({
  required String userName,
  required String userEmail,
  required String ngoName,
  required String ngoEmail,
  required String ngoPhone,
  required String password,
}) async {
  const serviceId = 'service_dpoznm2';
  const templateId = 'template_qub4v9v';
  const userId = 'foXXfuycji6vKQSvb';

  final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

  final payload = {
    'service_id': serviceId,
    'template_id': templateId,
    'user_id': userId,
    'template_params': {
      'to_name': userName,
      'to_email': userEmail,
      'ngo_name': ngoName,
      'ngo_email': ngoEmail,
      'ngo_phone': ngoPhone.toString(),
      'password': password.toString(), // ✅ ensure it's string
    },
  };

  try {
    print("📤 Sending email with payload: ${jsonEncode(payload)}");

    final response = await http.post(
      url,
      headers: {
        'origin': 'http://localhost',
        'Content-Type': 'application/json',
      },
      body: json.encode(payload),
    );

    print("📬 EmailJS Response Code: ${response.statusCode}");
    print("📬 EmailJS Response Body: ${response.body}");

    if (response.statusCode == 200) {
      print("✅ Email sent successfully");
    } else {
      print("❌ Email failed to send. Status: ${response.statusCode}");
    }
  } catch (e) {
    print("💥 Exception occurred while sending email: $e");
  }
}
