import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:school_connect_app/screens/task_event_edit_page.dart';
import 'package:school_connect_app/utils/schemas.dart';

class EventDetailPage extends StatefulWidget {
  final Event event;
  final String userRole;

  EventDetailPage({required this.event, required this.userRole});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  // Function to delete an event from Firestore
  Future<void> _deleteEvent(BuildContext context) async {
    await FirebaseFirestore.instance
        .collection('events')
        .doc(widget.event.id)
        .delete();
    Navigator.of(context)
        .pop(); // Navigate back to previous page after deletion
  }

  // Function to navigate to the event edit page
  Future<void> _editEvent(BuildContext context) async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TaskEventEditPage(
            isTask: false,
            id: widget.event.id), // Pass event details to edit page
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.event.title),
        actions: widget.userRole != 'Student'
            ? [
                // Edit button for admins and principal
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => _editEvent(context),
                ),
                // Delete button for admins and principal
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () => _deleteEvent(context),
                ),
              ]
            : null,
      ),
      // Display event details
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title: ${widget.event.title}',
                style: TextStyle(fontSize: 24)),
            SizedBox(height: 16),
            Text('Description: ${widget.event.description}',
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 16),
            Text('Date: ${DateFormat('yyyy-MM-dd').format(widget.event.date)}',
                style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
