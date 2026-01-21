// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home.dart';

class VolunteerRegistrationPage extends StatefulWidget {
  final String ngoName;
  const VolunteerRegistrationPage({super.key, required this.ngoName});

  @override
  State<VolunteerRegistrationPage> createState() => _VolunteerRegistrationPageState();
}

class _VolunteerRegistrationPageState extends State<VolunteerRegistrationPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List<String> ngoList = [];
  String? selectedNgo;
  String? selectedGender;

  @override
  void initState() {
    super.initState();
    fetchNgoList();
  }

  Future<void> fetchNgoList() async {
    final snapshot = await FirebaseFirestore.instance.collection('ngos').get();
    final names = snapshot.docs.map((doc) => doc['name'].toString()).toList();
    setState(() {
      ngoList = names;
      if (names.contains(widget.ngoName)) {
        selectedNgo = widget.ngoName;
      }
    });
  }

  Future<void> submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await FirebaseFirestore.instance.collection('volunteer-request').add({
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'ngo': selectedNgo,
        'gender': selectedGender,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Request submitted successfully"), backgroundColor: Colors.green),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFFE0F2F7), elevation: 0),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE0F2F7), Color(0xFFC8E6C9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Volunteer Request Form',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blueGrey[800])),
                    const SizedBox(height: 10),
                    Text('Submit your interest to join as a volunteer.',
                        style: TextStyle(fontSize: 15, color: Colors.blueGrey[600])),
                    const SizedBox(height: 30),
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildDropdownField<String>(
                              value: selectedNgo,
                              items: ngoList.map((ngo) => DropdownMenuItem(value: ngo, child: Text(ngo))).toList(),
                              onChanged: (value) => setState(() => selectedNgo = value),
                              labelText: 'Select NGO',
                              icon: Icons.business,
                              validator: (value) =>
                                  (value == null || value.isEmpty) ? 'Please select an NGO' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(nameController, 'Your Name', Icons.person,
                                validator: (v) => v!.isEmpty ? 'Enter name' : null),
                            const SizedBox(height: 16),
                            _buildTextField(emailController, 'Email', Icons.email,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) =>
                                    v!.isEmpty || !v.contains('@') ? 'Enter valid email' : null),
                            const SizedBox(height: 16),
                            _buildTextField(phoneController, 'Phone Number', Icons.phone,
                                keyboardType: TextInputType.phone,
                                validator: (v) =>
                                    v!.length != 10 ? 'Enter 10-digit number' : null),
                            const SizedBox(height: 16),
                            _buildDropdownField<String>(
                              value: selectedGender,
                              items: const [
                                DropdownMenuItem(value: "Male", child: Text("Male")),
                                DropdownMenuItem(value: "Female", child: Text("Female")),
                              ],
                              onChanged: (value) => setState(() => selectedGender = value),
                              labelText: 'Select Gender',
                              icon: Icons.wc,
                              validator: (value) =>
                                  (value == null || value.isEmpty) ? 'Please select gender' : null,
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: submitRequest,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  backgroundColor: Colors.teal,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Send Request', style: TextStyle(fontSize: 18)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {TextInputType keyboardType = TextInputType.text,
      bool obscureText = false,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blueGrey[400]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        filled: true,
        fillColor: Colors.blueGrey[50]?.withOpacity(0.5),
        focusedBorder:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.teal.shade300, width: 2)),
        errorBorder:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 2)),
        focusedErrorBorder:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 2)),
        labelStyle: TextStyle(color: Colors.blueGrey[600]),
        floatingLabelStyle: TextStyle(color: Colors.teal.shade600),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    required String labelText,
    required IconData icon,
    String? Function(T?)? validator,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon, color: Colors.blueGrey[400]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        filled: true,
        fillColor: Colors.blueGrey[50]?.withOpacity(0.5),
        focusedBorder:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.teal.shade300, width: 2)),
        errorBorder:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 2)),
        focusedErrorBorder:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 2)),
        labelStyle: TextStyle(color: Colors.blueGrey[600]),
        floatingLabelStyle: TextStyle(color: Colors.teal.shade600),
      ),
      validator: validator,
    );
  }
}
