import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_connect_app/screens/edit_admins_page.dart';
import 'package:school_connect_app/main.dart';

class AllAdminsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('All Admins'),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: StreamBuilder<QuerySnapshot>(
          // Stream to get admins (role = 'Admin')
          stream: FirebaseFirestore.instance
              .collection('users')
              .where('role', isEqualTo: 'Admin')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text('No admins found'));
            }

            return ListView(
              children: snapshot.data!.docs.map((doc) {
                Map<String, dynamic> admin = doc.data() as Map<String, dynamic>;
                return ListTile(
                  title: Text(admin['fullname']),
                  subtitle: Text(admin['email']),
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
                                  EditAdminPage(adminId: doc.id),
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
                                    'Are you sure you want to delete this admin?'),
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

                            // Delete admin from Firestore
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(doc.id)
                                .delete();

                            // Delete admin from Firebase User Management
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
