import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SendAnnouncementWidget extends StatefulWidget {
  final String senderRole;
  SendAnnouncementWidget({required this.senderRole});

  @override
  _SendAnnouncementWidgetState createState() => _SendAnnouncementWidgetState();
}

class _SendAnnouncementWidgetState extends State<SendAnnouncementWidget> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  List<String> _recipients = [];

  Future<void> _sendAnnouncement() async {
    if (_formKey.currentState!.validate()) {
      // Validate form fields
      try {
        // Add the announcement document to the 'announcements' collection in firestore
        await FirebaseFirestore.instance.collection('announcements').add({
          'title': _titleController.text,
          'content': _contentController.text,
          'senderRole': widget.senderRole,
          'timestamp': FieldValue.serverTimestamp(),
          'recipients': _recipients,
        });

        // Show a success message to the user
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Announcement sent successfully')),
        );

        // Clear the input fields
        _titleController.clear();
        _contentController.clear();
      } catch (e) {
        // Show an error message to the user
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send announcement')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // If the sender is an admin, default recipient is student
    if (widget.senderRole == 'Admin') {
      _recipients.add('Student');
    }
    // Card which contains the send announcement UI
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                'Send an Announcement',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              // Form consisting of announcement title and content
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _contentController,
                decoration: InputDecoration(labelText: 'Content'),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter content';
                  }
                  return null;
                },
              ),
              // If the sender is a principal, allow to select recipients (checkbox)
              if (widget.senderRole == 'Principal') ...[
                CheckboxListTile(
                  title: Text('Send to Admins'),
                  value: _recipients.contains('Admin'),
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        _recipients.add('Admin');
                      } else {
                        _recipients.remove('Admin');
                      }
                    });
                  },
                ),
                CheckboxListTile(
                  title: Text('Send to Students'),
                  value: _recipients.contains('Student'),
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        _recipients.add('Student');
                      } else {
                        _recipients.remove('Student');
                      }
                    });
                  },
                ),
              ],
              // Send announcement button
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _sendAnnouncement,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                child: const Text(
                  'Send',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
