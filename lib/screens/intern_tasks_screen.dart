import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intern_management_system/models/task_model.dart';

class InternTasksScreen extends StatefulWidget {
  const InternTasksScreen({super.key});

  @override
  State<InternTasksScreen> createState() => _InternTasksScreenState();
}

class _InternTasksScreenState extends State<InternTasksScreen> {
  Future<void> taskStatus(String taskId, String newStatus) async {
    Navigator.pop(context);
    try {
      await FirebaseFirestore.instance.collection('tasks').doc(taskId).update({
        'status': newStatus,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status updated to ${newStatus.replaceAll('-', ' ')}'.toUpperCase(),
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void bottomSheet(TaskModel task) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Update Task Status',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.circle, color: Colors.grey),
                title: Text(
                  'To Do',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: task.status == 'pending'
                    ? Icon(Icons.check, color: Colors.grey)
                    : null,
                onTap: () => taskStatus(task.id, 'pending'),
              ),
              ListTile(
                leading: Icon(Icons.circle, color: Colors.blue),
                title: Text(
                  'In Progress',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: task.status == 'in_progress'
                    ? Icon(Icons.check, color: Colors.blue)
                    : null,
                onTap: () => taskStatus(task.id, 'in_progress'),
              ),
              ListTile(
                leading: Icon(Icons.circle, color: Colors.green),
                title: Text(
                  'Completed',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: task.status == 'completed'
                    ? Icon(Icons.check, color: Colors.grey)
                    : null,
                onTap: () => taskStatus(task.id, 'completed'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'My Workspace',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color(0xFF1B233D),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('tasks')
            .where('assignedTo', isEqualTo: uid)
            .orderBy('dueDate')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            print('Firebase error: ${snapshot.error}');
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No tasks assigned yet.'));
          }

          final tasks = snapshot.data!.docs;

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final taskDoc = tasks[index];
              final data = taskDoc.data() as Map<String, dynamic>;
              final task = TaskModel.fromMap(data, taskDoc.id);

              Color statusColor = Colors.grey;
              if (task.status == 'in_progress') statusColor = Colors.blue;
              if (task.status == 'completed') statusColor = Colors.green;

              return Card(
                margin: EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: EdgeInsets.all(16),
                  title: Text(
                    task.title,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(task.description),
                  ),
                  trailing: Chip(
                    label: Text(
                      task.status.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: statusColor,
                    side: BorderSide.none,
                  ),
                  onTap: () => bottomSheet(task),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
