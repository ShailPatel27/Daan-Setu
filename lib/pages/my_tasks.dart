// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class MyTasksPage extends StatefulWidget {
  const MyTasksPage({super.key});

  @override
  State<MyTasksPage> createState() => _MyTasksPageState();
}

class _MyTasksPageState extends State<MyTasksPage> {
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
  }

  Future<void> _loadUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userEmail = prefs.getString('userEmail');
    });
    if (_userEmail != null) {
      debugPrint("📧 Logged in as: $_userEmail");
    }
  }

  Future<void> _markTaskAsCompleted(DocumentSnapshot taskDoc) async {
    try {
      await taskDoc.reference.set({
        'isCompleted': true,
        'completedBy': _userEmail,
        'completedAt': FieldValue.serverTimestamp()
      }, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Task marked as completed.")),
      );
    } catch (e) {
      debugPrint("🔥 Failed to update task: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to update task: $e")),
      );
    }
  }

  void _confirmMarkCompleted(DocumentSnapshot taskDoc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Mark as Completed?"),
        content: const Text("Are you sure this task is completed?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              side: const BorderSide(color: Colors.green, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: const Text("Yes, Mark Done"),
            onPressed: () {
              Navigator.pop(context);
              _markTaskAsCompleted(taskDoc);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Tasks"),
        backgroundColor: Colors.teal,
      ),
      body: _userEmail == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tasks')
                  .where('assignedTo', arrayContains: _userEmail)
                  .orderBy('deadline')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      "Error loading tasks:\n${snapshot.error}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No tasks assigned yet."));
                }

                final tasks = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final doc = tasks[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final Timestamp deadline = data['deadline'];
                    final String formattedDeadline =
                        DateFormat.yMMMd().format(deadline.toDate());
                    final bool isCompleted = data['isCompleted'] == true;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              leading: Icon(
                                isCompleted
                                    ? Icons.check_circle
                                    : Icons.assignment_turned_in,
                                color: isCompleted ? Colors.green : Colors.teal,
                              ),
                              title: Text(data['title'] ?? 'Untitled Task',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(data['description'] ?? ''),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Deadline: $formattedDeadline',
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                icon: Icon(
                                  isCompleted
                                      ? Icons.check
                                      : Icons.check_circle_outline,
                                  color: isCompleted
                                      ? Colors.black54
                                      : Colors.green,
                                ),
                                label: Text(
                                  isCompleted
                                      ? "Completed"
                                      : "Mark as Completed",
                                  style: TextStyle(
                                    color: isCompleted
                                        ? Colors.black54
                                        : Colors.black,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isCompleted
                                      ? Colors.grey[300]
                                      : Colors.white,
                                  foregroundColor: Colors.black,
                                  side: BorderSide(
                                    color: isCompleted
                                        ? Colors.grey
                                        : Colors.green,
                                    width: 2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: isCompleted
                                    ? null
                                    : () => _confirmMarkCompleted(doc),
                              ),
                            ),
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
