import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intern_management_system/models/task_model.dart';
import 'package:intl/intl.dart';

class InternTaskDetails extends StatefulWidget {
  final TaskModel task;

  const InternTaskDetails({super.key, required this.task});

  @override
  State<InternTaskDetails> createState() => _InternTaskDetailsState();
}

class _InternTaskDetailsState extends State<InternTaskDetails> {
  bool isLoading = false;
  late String currentStatus;

  @override
  void initState() {
    super.initState();
    currentStatus = widget.task.status;
  }

  Future<void> updateStatus(String newStatus) async {
    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('tasks')
          .doc(widget.task.id)
          .update({'status': newStatus});
      setState(() => currentStatus = newStatus);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Task status updated'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) isLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    String date = DateFormat('dd MMMM yyyy').format(widget.task.dueDate);

    Color statusColor = Colors.grey;
    if (currentStatus == 'in_progress') statusColor = Colors.blue;
    if (currentStatus == 'completed') statusColor = Colors.green;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Task Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color(0xFF1B233D),
        foregroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.task.title,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(width: 10),
                Chip(
                  label: Text(
                    currentStatus.replaceAll('_', ' ').toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  backgroundColor: statusColor,
                  side: BorderSide.none,
                ),
              ],
            ),
            SizedBox(height: 24),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month,
                    color: Color(0xFF549A96),
                    size: 28,
                  ),
                  SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deadline:',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      Text(
                        date,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Description',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey),
              ),
              child: Text(
                widget.task.description,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: bottomActionBar(),
    );
  }

  Widget? bottomActionBar() {
    if (currentStatus == 'completed') {
      return Container(
        padding: EdgeInsets.all(20),
        child: Text(
          'This task is completed.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      );
    }
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 55,
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : () {
                    if (currentStatus == 'pending') {
                      updateStatus('in_progress');
                    } else if (currentStatus == 'in_progress') {
                      updateStatus('completed');
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: currentStatus == 'pending'
                  ? Color(0xFF549A96)
                  : Colors.green,
            ),
            child: isLoading
                ? CircularProgressIndicator()
                : Text(
                    currentStatus == 'pending'
                        ? 'Start Task'
                        : 'Mark as completed',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
