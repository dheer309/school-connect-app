import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_connect_app/utils/schemas.dart';

class AnnouncementListPage extends StatelessWidget {
  final String role;

  AnnouncementListPage({required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Stream to get announcements ordered by timestamp (descending)
        stream: FirebaseFirestore.instance
            .collection('announcements')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          // Filter announcements for the current user's role
          List<Announcement> announcements = snapshot.data!.docs
              .map((doc) => Announcement.fromFirestore(doc))
              .where((announcement) => announcement.recipients.contains(role))
              .toList();

          // Build the announcement list through a ListView
          return ListView.builder(
            itemCount: announcements.length,
            itemBuilder: (context, index) {
              Announcement announcement = announcements[index];
              return Card(
                child: ListTile(
                  title: Text(announcement.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(announcement.content),
                      SizedBox(height: 10),
                      Text(
                        'Sent by: ${announcement.senderRole}',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        'Date: ${announcement.timestamp.toLocal().toString()}',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
