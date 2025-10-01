import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_connect_app/utils/schemas.dart';

class SubjectsPage extends StatefulWidget {
  @override
  _SubjectsPageState createState() => _SubjectsPageState();
}

class _SubjectsPageState extends State<SubjectsPage> {
  final TextEditingController _subjectController = TextEditingController();

  Future<void> _addSubject() async {
    // Adds a new subject to the Firestore collection
    if (_subjectController.text.trim().isEmpty) return; // Ignore empty inputs

    await FirebaseFirestore.instance.collection('subjects').add({
      'name': _subjectController.text.trim(), // Save subject name
    });

    _subjectController.clear(); // Clear the input field after adding
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Subjects'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input field to add a new subject
            TextField(
              controller: _subjectController,
              decoration: InputDecoration(labelText: 'New Subject'),
            ),
            SizedBox(height: 10),
            // Button to add a subject
            ElevatedButton(
              onPressed: _addSubject,
              child: Text('Add Subject'),
            ),
            SizedBox(height: 20),
            // List of subjects from Firestore
            Expanded(
              // Fetch the stream of all subjects through Firestore
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('subjects')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return CircularProgressIndicator();

                  return ListView(
                    children: snapshot.data!.docs.map((doc) {
                      // Parse Firestore document into a Subject object
                      Subject subject = Subject.fromFirestore(doc);
                      return ListTile(
                        title: Text(subject.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Edit button
                            IconButton(
                              icon: Icon(Icons.edit),
                              onPressed: () {
                                // Pre-fill the input field with the subject name
                                _subjectController.text = subject.name;
                                // Show a dialog to edit the subject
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
                                          Navigator.pop(
                                              context); // Close the dialog
                                        },
                                        child: Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          // Update the subject in Firestore
                                          await FirebaseFirestore.instance
                                              .collection('subjects')
                                              .doc(doc.id)
                                              .update({
                                            'name': _subjectController.text,
                                          });
                                          _subjectController
                                              .clear(); // Clear the input
                                          Navigator.pop(
                                              context); // Close the dialog
                                        },
                                        child: Text('Save'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            // Delete button
                            IconButton(
                              icon: Icon(Icons.delete),
                              onPressed: () async {
                                // Delete the subject from Firestore
                                await FirebaseFirestore.instance
                                    .collection('subjects')
                                    .doc(doc.id)
                                    .delete();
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
          ],
        ),
      ),
    );
  }
}
