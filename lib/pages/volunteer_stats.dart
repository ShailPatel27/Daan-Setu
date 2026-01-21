import 'package:flutter/material.dart';

class VolunteerStatsPage extends StatefulWidget {
  final int totalHours;
  final int completedTasks;
  final int upcomingTasks;

  const VolunteerStatsPage({
    super.key,
    required this.totalHours,
    required this.completedTasks,
    required this.upcomingTasks,
  });

  @override
  State<VolunteerStatsPage> createState() => _VolunteerStatsPageState();
}

class _VolunteerStatsPageState extends State<VolunteerStatsPage>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _slideAnimations = List.generate(
      3,
      (index) => Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Interval(index * 0.15, 1.0, curve: Curves.easeOut),
      )),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text(
          "Volunteer Dashboard",
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00796B), Color(0xFF4DB6AC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Your Impact So Far!",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.teal.shade800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Here's a summary of your amazing contributions and upcoming commitments.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 40),
            SlideTransition(
              position: _slideAnimations[0],
              child: _buildStatCard(
                title: "Total Volunteer Hours",
                value: "${widget.totalHours}",
                unit: "hours",
                icon: Icons.timer_rounded,
                color: Colors.orange.shade400,
              ),
            ),
            const SizedBox(height: 25),
            SlideTransition(
              position: _slideAnimations[1],
              child: _buildStatCard(
                title: "Tasks Completed",
                value: "${widget.completedTasks}",
                unit: "tasks",
                icon: Icons.check_circle_outline_rounded,
                color: Colors.green.shade400,
              ),
            ),
            const SizedBox(height: 25),
            SlideTransition(
              position: _slideAnimations[2],
              child: _buildStatCard(
                title: "Upcoming Tasks",
                value: "${widget.upcomingTasks}",
                unit: "tasks",
                icon: Icons.calendar_today_rounded,
                color: Colors.blue.shade400,
              ),
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                "Every hour makes a difference! Keep up the great work.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: Colors.teal.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(158, 158, 158, 0.15),
            spreadRadius: 0,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(25.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Color.fromRGBO(
                color.red,
                color.green,
                color.blue,
                0.15,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.teal.shade800,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      unit,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
