import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intern_management_system/screens/add_intern.dart';

class InternDirectory extends StatefulWidget {
  const InternDirectory({super.key});

  @override
  State<InternDirectory> createState() => _InternDirectoryState();
}

class _InternDirectoryState extends State<InternDirectory> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Intern Directory',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Color(0xFF1B233D),
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search interns...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
          Expanded(child: internsList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddIntern()),
          );
        },
        backgroundColor: Color(0xFF1B233D),
        foregroundColor: Colors.white,
        label: Text('Add Interns'),
        icon: Icon(Icons.add),
      ),
    );
  }

  Widget internsList() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'intern')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: Color(0xFF1B233D)),
          );
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              'No intern found in the database',
              style: TextStyle(color: Colors.grey, fontSize: 18),
            ),
          );
        }

        final internDocs = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 80),
          itemCount: internDocs.length,
          itemBuilder: (context, index) {
            final userMap = internDocs[index].data();

            final String name = userMap['name'] ?? 'Unknown Intern';
            final String department = userMap['department'] ?? 'Unassigned';

            final String initial = name.trim().isNotEmpty
                ? name.trim()[0].toUpperCase()
                : '?';

            return Card(
              margin: EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              color: Colors.white,
              child: ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFF549A96).withOpacity(0.15),
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: Color(0xFF549A96),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                title: Text(
                  name,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    department,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ),
                trailing: TextButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.edit, size: 16, color: Colors.grey),
                  label: Text(
                    'Edit Profile',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
