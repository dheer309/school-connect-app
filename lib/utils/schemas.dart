import 'package:cloud_firestore/cloud_firestore.dart';

// NewsArticle Class
// Represents a news article with properties like title, content, date, and cover image URL.
// It also provides methods for converting the object to a Firestore-compatible map (`toMap`)
// and creating a `NewsArticle` object from a Firestore map (`fromMap`).
class NewsArticle {
  String id;
  String title;
  String content;
  DateTime date;
  String coverImageUrl;

  NewsArticle({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.coverImageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date.toIso8601String(),
      'coverImageUrl': coverImageUrl,
    };
  }

  static NewsArticle fromMap(Map<String, dynamic> map) {
    return NewsArticle(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      date: DateTime.parse(map['date']),
      coverImageUrl: map['coverImageUrl'] ?? '',
    );
  }
}

// Task Class
// Represents a task with properties like title, description, subject, grade, due date,
// completion status, and a list of users who have completed it.
// It also has `toMap` and `fromMap` methods for Firestore integration.
class Task {
  final String id;
  final String title;
  final String description;
  final List<String> subject;
  final List<String> grade;
  final DateTime date;
  DateTime? oldDate;
  final List<String> completedBy;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.date,
    required this.grade,
    this.oldDate,
    required this.completedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'date': date,
      'oldDate': oldDate,
      'grade': grade,
      'completedBy': completedBy,
    };
  }

  static Task fromMap(Map<String, dynamic> map) {
    if (map['date'] == null) {
      throw Exception("Task date is null");
    }
    return Task(
      id: map['id'] ?? '',
      title: map['title'] ?? 'Unknown title',
      description: map['description'] ?? 'No description',
      subject: List<String>.from(map['subject'] ?? []),
      grade: List<String>.from(map['grade'] ?? []),
      date: (map['date'] as Timestamp).toDate(),
      oldDate: map['oldDate'] != null
          ? (map['oldDate'] as Timestamp).toDate()
          : null,
      completedBy: List<String>.from(map['completedBy'] ?? []),
    );
  }
}

// Event Class
// Represents an event with properties like title, description, and date.
// Similar to `Task`, it has `toMap` and `fromMap` methods for Firestore.
class Event {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  DateTime? oldDate;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.oldDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date,
      'oldDate': oldDate,
    };
  }

  static Event fromMap(Map<String, dynamic> map) {
    if (map['date'] == null) {
      throw Exception("Event date is null");
    }

    return Event(
      id: map['id'] ?? '',
      title: map['title'] ?? 'Unknown title',
      description: map['description'] ?? 'No description',
      date: (map['date'] as Timestamp).toDate(),
      oldDate: map['oldDate'] != null
          ? (map['oldDate'] as Timestamp).toDate()
          : null,
    );
  }
}

// Subject Class
// Represents a subject with an ID and name.
// Provides methods for creating a Subject from a Firestore document snapshot
// and converting the object to a map.
class Subject {
  final String id;
  final String name;

  Subject({required this.id, required this.name});

  factory Subject.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return Subject(
      id: doc.id,
      name: data['name'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
    };
  }
}

// Announcement Class
// Represents an announcement with properties like title, content, sender role,
// timestamp, and recipients.
// Provides methods for converting the object to a Firestore-compatible map (`toFirestore`)
// and creating an `Announcement` object from a Firestore document snapshot (`fromFirestore`).
class Announcement {
  String id;
  String title;
  String content;
  String senderRole;
  DateTime timestamp;
  List<String> recipients;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.senderRole,
    required this.timestamp,
    required this.recipients,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'content': content,
      'senderRole': senderRole,
      'timestamp': timestamp,
      'recipients': recipients,
    };
  }

  static Announcement fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Announcement(
      id: doc.id,
      title: data['title'],
      content: data['content'],
      senderRole: data['senderRole'],
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      recipients: List<String>.from(data['recipients']),
    );
  }
}
