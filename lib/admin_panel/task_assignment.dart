// ignore_for_file: avoid_print, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AssignTaskPage extends StatefulWidget {
  final String ngoName; 

  const AssignTaskPage({super.key, required this.ngoName});

  @override
  State<AssignTaskPage> createState() => _AssignTaskPageState();
}

class _AssignTaskPageState extends State<AssignTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _selectedDeadline;
  List<String> _selectedVolunteers = [];
  List<MultiSelectItem<String>> _volunteerItems = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    print('🌟 NGO Name in AssignTaskPage initState: ${widget.ngoName}');
    _fetchVolunteers(widget.ngoName);
  }

  void _fetchVolunteers(String ngoName) async {
    setState(() {
      _isLoading = true;
    });

    try {
      print('🔍 Fetching volunteers for NGO: $ngoName');
      final snapshot = await FirebaseFirestore.instance
          .collection('volunteer')
          .where('ngo', isEqualTo: ngoName)
          .get();

      print("✅ Volunteers fetched: ${snapshot.docs.length}");

      // Log every volunteer doc data
      for (var doc in snapshot.docs) {
        print("Volunteer doc data: ${doc.data()}");
      }

      List<MultiSelectItem<String>> items = snapshot.docs.map((doc) {
        final data = doc.data();
        final email = data['email'] ?? '';
        final name = data['name'] ?? 'Unnamed';
        return MultiSelectItem<String>(email, name);
      }).toList();

      setState(() {
        _volunteerItems = items;
      });

      print('🔹 Number of volunteer items set: ${_volunteerItems.length}');
    } catch (e) {
      print("❌ Error fetching volunteers: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load volunteers: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _assignTask() async {
    if (!_formKey.currentState!.validate() ||
        _selectedVolunteers.isEmpty ||
        _selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please fill in all details and select volunteers and a deadline.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final ngoEmail = prefs.getString('userEmail');

      print('📤 Assigning task for NGO Email: $ngoEmail');
      print('📋 Task Title: ${_titleController.text.trim()}');
      print('👥 Assigned to volunteers: $_selectedVolunteers');
      print('📅 Deadline: $_selectedDeadline');

      await FirebaseFirestore.instance.collection('tasks').add({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'deadline': _selectedDeadline,
        'assignedTo': _selectedVolunteers,
        'ngoEmail': ngoEmail,
        'assignedBy': ngoEmail,
        'isCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        setState(() {
          _isLoading = false;
          _selectedVolunteers = [];
          _selectedDeadline = null;
        });

        _formKey.currentState?.reset();
        _titleController.clear();
        _descriptionController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Task saved & assigned successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ Firestore task save error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save task: $e'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDeadline() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedDeadline ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.teal,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.teal),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDeadline = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : Stack(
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
                          const SizedBox(height: kToolbarHeight + 16),
                          Text(
                            'Assign a New Task',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.blueGrey[800],
                            ),
                          ),
                          const SizedBox(height: 40),
                          Card(
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildOutlinedField(
                                    controller: _titleController,
                                    labelText: 'Task Title',
                                    icon: Icons.task_alt,
                                    validator: (value) =>
                                        value == null || value.isEmpty
                                            ? 'Task title is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 20),
                                  _buildOutlinedField(
                                    controller: _descriptionController,
                                    labelText: 'Task Description',
                                    icon: Icons.description,
                                    minLines: 3,
                                    maxLines: 5,
                                    validator: (value) =>
                                        value == null || value.isEmpty
                                            ? 'Task description is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 20),
                                  Card(
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 8),
                                      leading: const Icon(Icons.calendar_today,
                                          color: Colors.teal),
                                      title: Text(
                                        'Deadline',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      subtitle: Text(
                                        _selectedDeadline != null
                                            ? DateFormat('EEE, MMM d, yyyy')
                                                .format(_selectedDeadline!)
                                            : "Tap to select deadline",
                                        style: TextStyle(
                                          color: _selectedDeadline != null
                                              ? Colors.black87
                                              : Colors.grey[600],
                                          fontSize: 16,
                                        ),
                                      ),
                                      trailing: const Icon(Icons.edit_calendar,
                                          color: Colors.teal),
                                      onTap: _pickDeadline,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  MultiSelectDialogField(
                                    items: _volunteerItems,
                                    title: const Text("Select Volunteers",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    selectedColor: Colors.teal.withOpacity(0.8),
                                    buttonText: const Text(
                                      "Assign To Volunteers",
                                      style: TextStyle(
                                          fontSize: 16, color: Colors.black87),
                                    ),
                                    buttonIcon: const Icon(Icons.group_add,
                                        color: Colors.teal),
                                    decoration: BoxDecoration(
                                      color: Colors.teal.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.teal.withOpacity(0.5),
                                        width: 1.5,
                                      ),
                                    ),
                                    chipDisplay: MultiSelectChipDisplay(
                                      chipColor: Colors.teal,
                                      textStyle:
                                          const TextStyle(color: Colors.white),
                                      onTap: (value) {
                                        setState(() {
                                          _selectedVolunteers.remove(value);
                                        });
                                      },
                                    ),
                                    onConfirm: (results) {
                                      setState(() {
                                        _selectedVolunteers =
                                            results.cast<String>();
                                        print(
                                            '🔹 Selected volunteers: $_selectedVolunteers');
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 32),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _assignTask,
                                      icon: const Icon(Icons.send, size: 24),
                                      label: const Text(
                                        'Assign Task',
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 16),
                                        backgroundColor: Colors.teal,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        elevation: 5,
                                      ),
                                    ),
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

  Widget _buildOutlinedField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    int minLines = 1,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon, color: Colors.blueGrey[400]),
        filled: true,
        fillColor: Colors.blueGrey[50]?.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.teal.withOpacity(0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.teal.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.teal.shade300, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        labelStyle: TextStyle(color: Colors.blueGrey[600]),
        floatingLabelStyle: TextStyle(color: Colors.teal.shade600),
      ),
      validator: validator,
    );
  }
}
