import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intern_management_system/models/task_model.dart';
import 'package:intern_management_system/screens/intern_profile.dart';
import 'package:intern_management_system/screens/intern_task_details.dart';
import 'package:intern_management_system/screens/intern_tasks_screen.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/flutter_percent_indicator.dart';

class InternDashboard extends StatefulWidget {
  const InternDashboard({super.key});

  @override
  State<InternDashboard> createState() => _InternDashboardState();
}

class _InternDashboardState extends State<InternDashboard> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _body(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Color(0xFF549A96),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => currentIndex = index),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _body() {
    if (currentIndex == 0) return dashboardHome();
    if (currentIndex == 1) return InternTasksScreen();
    if (currentIndex == 2) return InternProfile();
    return Center(child: Text("Error"));
  }

  Widget dashboardHome() {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          heroSection(),
          Container(
            color: Colors.white,
            child: TabBar(
              tabs: [Text('To Do'), Text('In Progress'), Text('Done')],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                taskList('pending'),
                taskList('in_progress'),
                taskList('completed'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget heroSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24).copyWith(top: 40),
      decoration: BoxDecoration(
        color: Color(0xFF1B233D),
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(30),
          bottomLeft: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(currentUser!.uid)
                .snapshots(),
            builder: (context, snapshot) {
              String name = 'intern';

              if (snapshot.hasData && snapshot.data!.exists) {
                name = snapshot.data!.get('name') ?? 'Intern';
              }
              return Text(
                'Welcome back,\n$name',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color(0xFFBFE0DE),
              borderRadius: BorderRadius.circular(30),
            ),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tasks')
                  .where('assignedTo', isEqualTo: currentUser!.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                int totalTasks = 0;
                int completedTasks = 0;
                double percent = 0.0;

                if (snapshot.hasData) {
                  totalTasks = snapshot.data!.docs.length;
                  completedTasks = snapshot.data!.docs.where((doc) {
                    return (doc.data() as Map<String, dynamic>)['status'] ==
                        'completed';
                  }).length;

                  if (totalTasks > 0) {
                    percent = completedTasks / totalTasks;
                  }
                }

                return Row(
                  children: [
                    CircularPercentIndicator(
                      radius: 45,
                      lineWidth: 8,
                      percent: percent,
                      center: Text(
                        "${(percent * 100).toStringAsFixed(0)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      progressColor: Colors.teal,
                      backgroundColor: Colors.white,
                      circularStrokeCap: CircularStrokeCap.round,
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Progress',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '$completedTasks / $totalTasks tasks completed',
                            style: TextStyle(
                              color: Colors.black.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget taskList(String statusFilter) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('tasks')
          .where('assignedTo', isEqualTo: currentUser!.uid)
          .where('status', isEqualTo: statusFilter)
          .orderBy('dueDate')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print('Error: ${snapshot.error}');
          return Center(
            child: Text(
              'Firebase Error: ${snapshot.error}',
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              'No $statusFilter tasks',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        final taskDocs = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.all(16).copyWith(bottom: 80),
          itemCount: taskDocs.length,
          itemBuilder: (context, index) {
            final taskData = taskDocs[index].data() as Map<String, dynamic>;
            final task = TaskModel.fromMap(taskData, taskDocs[index].id);

            String date = DateFormat('dd MM yyyy').format(task.dueDate);

            return Card(
              margin: EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              color: Colors.white,
              child: ListTile(
                contentPadding: EdgeInsets.all(16),
                title: Text(
                  task.title,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    "Deadline: $date",
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
                trailing: Icon(Icons.more_vert, color: Colors.grey),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InternTaskDetails(task: task),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
