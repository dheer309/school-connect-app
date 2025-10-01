import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:school_connect_app/screens/subjects_page.dart';

class ManageSubjectsWidget extends StatefulWidget {
  @override
  _ManageSubjectsWidgetState createState() => _ManageSubjectsWidgetState();
}

class _ManageSubjectsWidgetState extends State<ManageSubjectsWidget> {
  final TextEditingController _subjectController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(left: 16.0, top: 16.0, bottom: 16.0),
        child: Column(
          children: [
            Text(
              'Manage Subjects',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            // StreamBuilder to fetch and display a list of subjects from firestore
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('subjects')
                  .limit(2)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                // If there is no data
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('No subjects found'));
                }

                // UI for the list of subjects
                return Column(
                  children: snapshot.data!.docs.map((doc) {
                    Map<String, dynamic> subject =
                        doc.data() as Map<String, dynamic>;
                    return ListTile(
                      title: Text(subject['name']),
                      // Edit button icon
                      trailing: IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          // Pre-populate the text field with the subject name for editing
                          _subjectController.text = subject['name'];
                          // Show an alert dialog to edit the subject name
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Edit Subject'),
                              content: TextField(
                                controller: _subjectController,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context); // Cancel button
                                  },
                                  child: Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    // Update the subject name in Firestore
                                    await FirebaseFirestore.instance
                                        .collection('subjects')
                                        .doc(doc.id)
                                        .update({
                                      'name': _subjectController.text,
                                    });
                                    // Clear the text field after update
                                    _subjectController.clear();
                                    Navigator.pop(
                                        context); // Close the dialog after editing
                                  },
                                  child: Text('Save'),
                                ),
                              ],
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

            // Button to navigate to the SubjectsPage
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SubjectsPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.0),
                ),
              ),
              child: Text(
                'Add Subjects',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
