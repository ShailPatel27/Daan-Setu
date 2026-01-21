// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminTaskOverviewPage extends StatefulWidget {
  const AdminTaskOverviewPage({super.key});

  @override
  State<AdminTaskOverviewPage> createState() => _AdminTaskOverviewPageState();
}

class _AdminTaskOverviewPageState extends State<AdminTaskOverviewPage> {
  String? ngoEmail;

  @override
  void initState() {
    super.initState();
    _loadNGOEmail();
  }

  Future<void> _loadNGOEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final storedEmail =
        prefs.getString('userEmail'); 
    print('📝 Loaded NGO email from prefs: $storedEmail');
    setState(() {
      ngoEmail = storedEmail;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final Color primaryColor = Colors.teal.shade700;
    final Color backgroundColor = Colors.grey.shade100;
    final Color textColor = Colors.grey.shade800;
    final Color lightTextColor = Colors.grey.shade600;
    final Color completedColor = Colors.green.shade600;
    final Color pendingColor = Colors.orange.shade700;
    final Color overdueColor = Colors.red.shade600;

    return Scaffold(
      backgroundColor: backgroundColor,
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
        title: const Text('Task Overview', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: ngoEmail == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tasks')
                  .where('assignedBy', isEqualTo: ngoEmail)
                  .orderBy('deadline')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  print('❌ Firestore error: ${snapshot.error}');
                  return Center(
                    child: Text(
                      "Error loading tasks.",
                      style: TextStyle(color: textColor),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  print('ℹ️ Waiting for task data...');
                  return const Center(
                      child: CircularProgressIndicator(color: Colors.teal));
                }

                final tasks = snapshot.data!.docs;
                print(
                    '✅ Fetched ${tasks.length} tasks for ngoEmail: $ngoEmail');

                if (tasks.isEmpty) {
                  return Center(
                    child: Text(
                      "No tasks found. Time to assign some!",
                      style: TextStyle(color: lightTextColor, fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final doc = tasks[index];
                    final data = doc.data() as Map<String, dynamic>;

                    final String title = data['title'] ?? 'Untitled Task';
                    final String description =
                        data['description'] ?? 'No description provided.';
                    final Timestamp? deadline = data['deadline'];
                    final bool isCompleted = data['isCompleted'] == true;
                    final List<dynamic> assignedTo = data['assignedTo'] ?? [];

                    final bool isOverdue = deadline != null &&
                        deadline.toDate().isBefore(DateTime.now()) &&
                        !isCompleted;

                    final String formattedDeadline = deadline != null
                        ? DateFormat.yMMMd().format(deadline.toDate())
                        : "No deadline";

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 5,
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  isCompleted
                                      ? Icons.check_circle_rounded
                                      : (isOverdue
                                          ? Icons.error_rounded
                                          : Icons.access_time_rounded),
                                  color: isCompleted
                                      ? completedColor
                                      : (isOverdue
                                          ? overdueColor
                                          : pendingColor),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: textColor,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(
                                height: 20, thickness: 1, color: Colors.grey),
                            Text(
                              description,
                              style: TextStyle(
                                  fontSize: 14, color: lightTextColor),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.calendar_today,
                                    size: 16, color: lightTextColor),
                                const SizedBox(width: 8),
                                Text(
                                  "Deadline: $formattedDeadline",
                                  style: TextStyle(
                                      color: lightTextColor, fontSize: 13),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.group,
                                    size: 16, color: lightTextColor),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "Assigned To: ${assignedTo.isEmpty ? 'Unassigned' : assignedTo.join(', ')}",
                                    style: TextStyle(
                                        color: lightTextColor, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Text(
                                isCompleted
                                    ? "Completed"
                                    : (isOverdue
                                        ? "Overdue!"
                                        : "Pending Completion"),
                                style: TextStyle(
                                  color: isCompleted
                                      ? completedColor
                                      : (isOverdue
                                          ? overdueColor
                                          : pendingColor),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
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
