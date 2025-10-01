import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:school_connect_app/screens/all_students_page.dart';
import 'package:school_connect_app/screens/edit_student_page.dart';
import 'package:school_connect_app/screens/register_page.dart';

class ManageStudentsWidget extends StatefulWidget {
  @override
  _ManageStudentsWidgetState createState() => _ManageStudentsWidgetState();
}

class _ManageStudentsWidgetState extends State<ManageStudentsWidget> {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(left: 16.0, top: 16.0, bottom: 16.0),
        child: Column(
          children: [
            Text(
              'Manage Students',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            // StreamBuilder to fetch and display a list of students from firestore
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'Student')
                  .limit(2)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                // If there is no data
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('No students found'));
                }

                // UI for list of students
                return Column(
                  children: snapshot.data!.docs.map((doc) {
                    Map<String, dynamic> student =
                        doc.data() as Map<String, dynamic>;
                    return ListTile(
                      title: Text(student['fullname']),
                      subtitle: Text(student['email']),
                      // Edit button
                      trailing: IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          // Navigate to EditStudentPage for editing the selected student
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EditStudentPage(studentId: doc.id),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            SizedBox(height: 20),

            // Button to view all students
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AllStudentsPage()),
                );
              },
              child: Text('View More'),
            ),

            // Button to add new student
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => RegisterPage(role: 'Student')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.0),
                ),
              ),
              child: Text(
                'Add Student',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
