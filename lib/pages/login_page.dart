// ignore_for_file: unnecessary_cast, use_build_context_synchronously, avoid_print

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daansetu/admin_panel/admin_home.dart';
import 'package:daansetu/pages/home.dart';
import 'registration.dart';
import 'package:bcrypt/bcrypt.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscureText = true;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    String email = emailController.text.trim();
    String enteredPassword = passwordController.text.trim();

    try {
      final prefs = await SharedPreferences.getInstance();

      
      final volunteerSnap = await FirebaseFirestore.instance
          .collection('volunteer')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (volunteerSnap.docs.isNotEmpty) {
        final data = volunteerSnap.docs.first.data() as Map<String, dynamic>;
        final hashedPassword = data['password'];

        if (BCrypt.checkpw(enteredPassword, hashedPassword)) {
          
          await prefs.setBool('isLoggedIn', true);
          await prefs.setString('userType', 'volunteer');
          await prefs.setString('userEmail', data['email']);

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomePage()),
            (Route<dynamic> route) => false,
          );

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Volunteer login successful!"),
              backgroundColor: Colors.green,
            ),
          );
          return;
        }
      }

      
      QuerySnapshot ngoQuery = await FirebaseFirestore.instance
          .collection('ngos')
          .where('email', isEqualTo: email)
          .where('password', isEqualTo: enteredPassword)
          .get();

      if (ngoQuery.docs.isNotEmpty) {
        final data = ngoQuery.docs.first.data() as Map<String, dynamic>;

        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userType', 'ngo_admin');
        await prefs.setString('userEmail', data['email']);
        await prefs.setString('ngo_email', data['email']);
        await prefs.setString('ngoName', data['name']); 

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const NGOAdminHomePage()),
          (Route<dynamic> route) => false,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("NGO Admin login successful!"),
              backgroundColor: Colors.green),
        );

        return;
      }

      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Invalid email or password"),
            backgroundColor: Colors.red),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToSignUp() {
    print("Navigating to registration page"); 
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VolunteerRegistrationPage(
          ngoName: 'Default NGO',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[50],
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 28.0, vertical: 60.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.handshake_rounded,
                      size: 120,
                      color: Colors.teal,
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "Welcome Back!",
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Sign in to continue your noble volunteering journey.",
                      style: TextStyle(
                        fontSize: 17,
                        color: Colors.blueGrey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 50),
                    Card(
                      elevation: 12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(36),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: "Email Address",
                                hintText: "your.email@example.com",
                                prefixIcon: const Icon(Icons.person_outline,
                                    color: Colors.teal),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: Colors.teal, width: 2),
                                ),
                                filled: true,
                                fillColor: Colors.blueGrey[50],
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                    .hasMatch(value)) {
                                  return 'Please enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 25),
                            TextFormField(
                              controller: passwordController,
                              obscureText: _obscureText,
                              decoration: InputDecoration(
                                labelText: "Password",
                                hintText: "Enter your password",
                                prefixIcon: const Icon(Icons.lock_outline,
                                    color: Colors.teal),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureText
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureText = !_obscureText;
                                    });
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: Colors.teal, width: 2),
                                ),
                                filled: true,
                                fillColor: Colors.blueGrey[50],
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your password';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 35),
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  elevation: 8,
                                  textStyle: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold),
                                ),
                                child: _isLoading
                                    ? const CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      )
                                    : const Text("Log In"),
                              ),
                            ),
                            const SizedBox(height: 20),
                            // TextButton(
                            //   onPressed: () {
                            //     ScaffoldMessenger.of(context).showSnackBar(
                            //       const SnackBar(
                            //         content: Text(
                            //             "Forgot Password functionality coming soon!"),
                            //       ),
                            //     );
                            //   },
                            //   child: const Text(
                            //     "Forgot Password?",
                            //     style:
                            //         TextStyle(color: Colors.teal, fontSize: 15),
                            //   ),
                            // ),
                            const SizedBox(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Don't have an account?",
                                  style: TextStyle(color: Colors.blueGrey[700]),
                                ),
                                TextButton(
                                  onPressed: _navigateToSignUp,
                                  child: const Text(
                                    "Sign Up",
                                    style: TextStyle(
                                      color: Colors.teal,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
