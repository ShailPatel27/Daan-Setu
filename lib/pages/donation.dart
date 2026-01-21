// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously, avoid_print, curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const DonationApp());
}

class DonationApp extends StatelessWidget {
  const DonationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpreadLove',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[200],
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: const DonationPage(),
    );
  }
}

class DonationPage extends StatefulWidget {
  const DonationPage({super.key});

  @override
  _DonationPageState createState() => _DonationPageState();
}

class _DonationPageState extends State<DonationPage> {
  final _formKey = GlobalKey<FormState>();

  String? selectedItem,
      selectedNGO,
      quantity,
      donorName,
      mobileNumber,
      email,
      address;

  final List<String> items = [
    'Money',
    'Clothes',
    'Books',
    'Food',
    'Toys',
    'Medicine',
    'Other'
  ];
  final List<String> ngos = [
    'Rise Up',
    'Snehalay Foundation',
    'United Hope',
    'Helping Hands',
    'Open Hearts',
    'Green Earth',
    'Seva Kar',
    'Idea Foundation',
  ];

  Future<void> _submitDonation() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final donationData = {
        'item': selectedItem,
        'ngo': selectedNGO,
        'quantity': quantity,
        'donorName': donorName,
        'mobileNumber': mobileNumber,
        'email': email,
        'address': address,
        'timestamp': FieldValue.serverTimestamp(),
        'method': selectedItem == 'Money' ? 'Online' : 'Physical',
        'amount': selectedItem == 'Money' ? quantity : null,
        'purpose': selectedNGO,
        'status': 'pending',
      };

      try {
        await FirebaseFirestore.instance
            .collection('donations')
            .add(donationData);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Donation request submitted. Awaiting approval.'),
            backgroundColor: Colors.teal,
          ),
        );

        _formKey.currentState!.reset();
        setState(() {
          selectedItem = selectedNGO =
              quantity = donorName = mobileNumber = email = address = null;
        });
      } catch (e) {
        print('Firestore Error: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Error saving donation. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        title: const Text('Donation', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Card(
              elevation: 4.0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Fill Your Donation Details',
                      style: TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20.0),
                    buildDropdownField('Select Item', selectedItem, items,
                        (val) => setState(() => selectedItem = val),
                        onSaved: (val) => selectedItem = val),
                    const SizedBox(height: 16.0),
                    buildDropdownField('Select NGO', selectedNGO, ngos,
                        (val) => setState(() => selectedNGO = val),
                        onSaved: (val) => selectedNGO = val),
                    const SizedBox(height: 16.0),
                    buildTextField(
                        'Quantity', 'Enter quantity', (val) => quantity = val,
                        onSaved: (val) => quantity = val,
                        keyboardType: TextInputType.number),
                    const SizedBox(height: 16.0),
                    buildTextField('Your Name', 'Enter your name',
                        (val) => donorName = val,
                        onSaved: (val) => donorName = val),
                    const SizedBox(height: 16.0),
                    buildTextField('Mobile Number', 'Enter mobile number',
                        (val) => mobileNumber = val,
                        onSaved: (val) => mobileNumber = val,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value!.isEmpty)
                            return 'Please enter mobile number';
                          if (!RegExp(r'^\d{10}$').hasMatch(value))
                            return 'Enter valid 10-digit mobile';
                          return null;
                        }),
                    const SizedBox(height: 16.0),
                    buildTextField('Email Address', 'Enter your email',
                        (val) => email = val,
                        onSaved: (val) => email = val,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value!.isEmpty) return 'Please enter email';
                          if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$')
                              .hasMatch(value)) return 'Enter valid email';
                          return null;
                        }),
                    const SizedBox(height: 16.0),
                    buildTextField(
                        'Address', 'Enter your address', (val) => address = val,
                        onSaved: (val) => address = val,
                        keyboardType: TextInputType.streetAddress),
                    const SizedBox(height: 20.0),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15.0),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0)),
                      ),
                      onPressed: _submitDonation,
                      child: const Text('Submit Donation',
                          style: TextStyle(fontSize: 18.0)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDropdownField(String label, String? value, List<String> items,
      void Function(String?) onChanged,
      {void Function(String?)? onSaved}) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
        filled: true,
        fillColor: Colors.grey[200],
      ),
      value: value,
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
      onSaved: onSaved,
      validator: (value) => value == null ? 'Please select $label' : null,
    );
  }

  Widget buildTextField(
      String label, String hintText, void Function(String?) onChanged,
      {void Function(String?)? onSaved,
      TextInputType keyboardType = TextInputType.text,
      String? Function(String?)? validator}) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
        filled: true,
        fillColor: Colors.grey[200],
      ),
      keyboardType: keyboardType,
      onChanged: onChanged,
      onSaved: onSaved,
      validator:
          validator ?? (value) => value!.isEmpty ? 'Please enter $label' : null,
    );
  }
}
