import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'events.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; 
class YourEventsPage extends StatefulWidget {
  const YourEventsPage({super.key});

  @override
  State<YourEventsPage> createState() => _YourEventsPageState();
}

class _YourEventsPageState extends State<YourEventsPage> with RouteAware {
  List<Map<String, dynamic>> joinedEvents = [];
  bool isLoading = true;
  String userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _loadEvents(); // Reload when coming back
  }

  Future<void> _loadEvents() async {
    try {
      setState(() => isLoading = true);
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('userEmail') ?? '';

      if (email.isEmpty) {
        debugPrint('No user email found in SharedPreferences');
        setState(() => isLoading = false);
        return;
      }

      userEmail = email;

      final snapshot = await FirebaseFirestore.instance
          .collection('joined_events')
          .where('userEmail', isEqualTo: email)
          .orderBy('timestamp', descending: true)
          .get();

      final fetchedEvents = snapshot.docs
          .map((doc) => {...doc.data(), 'docId': doc.id})
          .cast<Map<String, dynamic>>()
          .toList();

      setState(() {
        joinedEvents = fetchedEvents;
        isLoading = false;
      });
    } catch (e, stackTrace) {
      debugPrint("❌ Error loading events: $e");
      debugPrint("$stackTrace");
      setState(() => isLoading = false);
      _showSnackBar("Failed to load events. Please try again.");
    }
  }

  Future<void> _showLeaveConfirmationDialog(
      String docId, String eventTitle) async {
    final reasonController = TextEditingController();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.exit_to_app_rounded, color: Colors.redAccent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Leave "$eventTitle"?',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Are you sure you want to leave this event?',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Optional: Tell us why you\'re leaving:',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                hintText: 'e.g., Schedule conflict, not interested...',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
              maxLines: 3,
              keyboardType: TextInputType.multiline,
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.only(right: 12, bottom: 10),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop({'confirm': false}),
            style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop({
                'confirm': true,
                'reason': reasonController.text.trim(),
              });
            },
            icon: const Icon(Icons.check),
            label: const Text("Leave"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ],
      ),
    );

    if (result != null && result['confirm'] == true) {
      _leaveEvent(docId, result['reason']);
    }
  }

  Future<void> _leaveEvent(String docId, String? reason) async {
    try {
      if (reason != null && reason.isNotEmpty) {
        debugPrint("Leave reason: $reason");
        // Optional: store in Firestore
        // await FirebaseFirestore.instance.collection('left_events').add({
        //   'eventDocId': docId,
        //   'userEmail': userEmail,
        //   'reason': reason,
        //   'timestamp': FieldValue.serverTimestamp(),
        // });
      }

      await FirebaseFirestore.instance
          .collection('joined_events')
          .doc(docId)
          .delete();

      setState(() {
        joinedEvents.removeWhere((event) => event['docId'] == docId);
      });

      _showSnackBar('You have left the event successfully!');
    } catch (e, stackTrace) {
      debugPrint("❌ Error: $e\n$stackTrace");
      _showSnackBar("Error leaving event. Try again.");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      ),
    );
  }
String _formatDate(dynamic timestamp) {
  if (timestamp is Timestamp) {
    final dt = timestamp.toDate();
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${_getMonthAbbreviation(dt.month)} ${dt.year}, $hour:$minute $ampm';
  }
  return 'N/A';
}


  String _getMonthAbbreviation(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Joined Events",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.teal.shade700,
        elevation: 1,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadEvents,
        color: Colors.teal,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                ),
              )
            : joinedEvents.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: joinedEvents.length,
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      final event = joinedEvents[index];
                      return Card(
                        elevation: 6,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event['title'] ?? 'No Title',
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(Icons.location_on_outlined,
                                      size: 20, color: Colors.grey.shade600),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      event['location'] ?? 'Unknown location',
                                      style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey.shade700),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.event_note_outlined,
                                      size: 20, color: Colors.grey.shade600),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatDate(event['timestamp']),
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey.shade700),
                                  ),
                                ],
                              ),
                              if (event['description'] != null &&
                                  event['description'].isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  event['description'],
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade500),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 15),
                              Align(
                                alignment: Alignment.centerRight,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    _showLeaveConfirmationDialog(
                                        event['docId'], event['title']);
                                  },
                                  icon: const Icon(Icons.exit_to_app_rounded),
                                  label: const Text('Leave Event'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red.shade600,
                                    backgroundColor: Colors.red.shade50,
                                    side: BorderSide(
                                        color: Colors.red.shade300, width: 1.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 10),
                                    textStyle: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 90, color: Colors.grey.shade300),
            const SizedBox(height: 25),
            const Text(
              "No events joined yet!",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              "Looks like your event calendar is empty. Start exploring and join some exciting events!",
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {
                
                // debugPrint("Navigate to Explore Events");
                Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const EventsPage()));
              },
              icon: const Icon(Icons.search, size: 24),
              label: const Text("Find Events"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade600,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
                textStyle:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                elevation: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
