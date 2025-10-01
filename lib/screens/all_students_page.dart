import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_connect_app/main.dart';
import 'package:school_connect_app/screens/edit_student_page.dart';

class AllStudentsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('All Students'),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: StreamBuilder<QuerySnapshot>(
          // Stream to listen for changes in student data
          stream: FirebaseFirestore.instance
              .collection('users')
              .where('role', isEqualTo: 'Student')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text('No students found'));
            }

            return ListView(
              children: snapshot.data!.docs.map((doc) {
                Map<String, dynamic> student =
                    doc.data() as Map<String, dynamic>;
                return ListTile(
                  title: Text(student['fullname']),
                  subtitle: Text(student['email']),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Edit button - navigate to edit page
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EditStudentPage(studentId: doc.id),
                            ),
                          );
                        },
                      ),
                      // Delete button with confirmation dialog
                      IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () async {
                          bool? confirm = await showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: Text('Confirm Delete'),
                                content: Text(
                                    'Are you sure you want to delete this student?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: Text('Confirm'),
                                  ),
                                ],
                              );
                            },
                          );

                          if (confirm == true) {
                            String uid = doc.id;

                            // Delete user from Firestore
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(doc.id)
                                .delete();

                            // Delete user from Firebase User Management
                            await app.deleteUser(uid);
                          }
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}
