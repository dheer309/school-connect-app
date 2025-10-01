import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_connect_app/screens/all_admins_page.dart';
import 'package:school_connect_app/screens/edit_admins_page.dart';
import 'package:school_connect_app/screens/register_page.dart';

class ManageAdminsWidget extends StatefulWidget {
  @override
  _ManageAdminsWidgetState createState() => _ManageAdminsWidgetState();
}

class _ManageAdminsWidgetState extends State<ManageAdminsWidget> {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(left: 16.0, top: 16.0, bottom: 16.0),
        child: Column(
          children: [
            Text(
              'Manage Admins',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            // StreamBuilder to fetch and display a list of admins from firestore
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'Admin')
                  .limit(2)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                // If there is no data
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('No admins found'));
                }

                // UI for the list of admins
                return Column(
                  children: snapshot.data!.docs.map((doc) {
                    Map<String, dynamic> admin =
                        doc.data() as Map<String, dynamic>;
                    return ListTile(
                      title: Text(admin['fullname']),
                      subtitle: Text(admin['email']),
                      // Edit button
                      trailing: IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          // Navigate to EditAdminPage for editing the selected admin
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EditAdminPage(adminId: doc.id),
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

            // Button to view all admins
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AllAdminsPage()),
                );
              },
              child: Text('View More'),
            ),

            // Button to add a new admin
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => RegisterPage(role: 'Admin')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.0),
                ),
              ),
              child: Text(
                'Add Admin',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
