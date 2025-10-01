import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:school_connect_app/firebase/firebase_functions.dart';
import 'package:school_connect_app/screens/task_event_creation_page.dart';
import 'package:school_connect_app/screens/task_detail_page.dart';
import 'package:school_connect_app/screens/event_detail_page.dart';
import 'package:school_connect_app/utils/schemas.dart';
import 'dart:async';
import 'package:table_calendar/table_calendar.dart';

class CalendarPage extends StatefulWidget {
  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDate;
  String? _role;
  bool _isLoading = true;
  Map<DateTime, List<dynamic>> _events = {};
  List<String> _userSubjects = [];
  List<String> _userGrades = [];
  StreamSubscription<QuerySnapshot>? _tasksSubscription;
  StreamSubscription<QuerySnapshot>? _eventsSubscription;

  @override
  void initState() {
    super.initState();
    _selectedDate = _focusedDay;
    _fetchUserRole();
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    _eventsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _fetchUserRole() async {
    // Gets user role and related data from Firestore
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String? role = await FirestoreServices.getUserRole(user.uid);
      List<String> subjects = [];
      List<String> grades = [];
      if (role == 'Student') {
        subjects = await FirestoreServices.getStudentSubjects(user.uid);
        grades = await FirestoreServices.getStudentGrades(user.uid);
      } else if (role == 'Admin') {
        subjects = await FirestoreServices.getAdminSubjects(user.uid);
        grades = await FirestoreServices.getAdminGrades(user.uid);
      }
      setState(() {
        _role = role;
        _userSubjects = subjects;
        _userGrades = grades;
        _fetchTasks();
        _fetchEvents();
        _isLoading = false;
      });
    }
  }

  void _fetchTasks() {
    // starts listening to task changes
    _tasksSubscription = FirebaseFirestore.instance
        .collection('tasks')
        .snapshots()
        .listen((snapshot) {
      _processTaskSnapshot(snapshot);
    });
  }

  void _fetchEvents() {
    // starts listening to event changes
    _eventsSubscription = FirebaseFirestore.instance
        .collection('events')
        .snapshots()
        .listen((snapshot) {
      _processEventSnapshot(snapshot);
    });
  }

  void _processTaskSnapshot(QuerySnapshot snapshot) {
    Map<DateTime, List<dynamic>> newEvents = Map.from(_events);

    for (var docChange in snapshot.docChanges) {
      if (docChange.type == DocumentChangeType.removed) {
        _removeTaskFromMap(docChange.doc, newEvents);
      } else {
        _addOrUpdateTask(docChange.doc, newEvents);
      }
    }

    setState(() {
      _events = newEvents;
    });
  }

  void _processEventSnapshot(QuerySnapshot snapshot) {
    Map<DateTime, List<dynamic>> newEvents = Map.from(_events);

    for (var docChange in snapshot.docChanges) {
      if (docChange.type == DocumentChangeType.removed) {
        _removeEventFromMap(docChange.doc, newEvents);
      } else {
        _addOrUpdateEvent(docChange, newEvents);
      }
    }

    setState(() {
      _events = newEvents;
    });
  }

  void _addOrUpdateTask(
      DocumentSnapshot doc, Map<DateTime, List<dynamic>> newEvents) {
    // Processes a task, adding or updating it in the map

    Task task = Task.fromMap(doc.data() as Map<String, dynamic>);
    DateTime date = DateTime(task.date.year, task.date.month, task.date.day);

    List<String> subjects =
        List<String>.from(task.subject is List ? task.subject : [task.subject]);

    // Checks if task matches user’s role and filters by subject or grade
    if ((_role == 'Student' &&
            !subjects.any((subject) => _userSubjects.contains(subject))) ||
        (_role == 'Admin' &&
            !task.grade.any((grade) => _userGrades.contains(grade))) ||
        (_role == 'Student' &&
            !task.grade.any((grade) => _userGrades.contains(grade))) ||
        (_role == 'Admin' &&
            !subjects.any((subject) => _userSubjects.contains(subject)))) {
      return;
    }

    if (newEvents[date] == null) {
      newEvents[date] = [task];
    } else {
      // Check if task already exists and update if necessary
      final index = newEvents[date]!.indexWhere((event) => event.id == task.id);
      if (index != -1) {
        newEvents[date]![index] = task; // Update existing task
      } else {
        newEvents[date]!.add(task); // Add new task
      }
    }
  }

  void _removeTaskFromMap(
      DocumentSnapshot doc, Map<DateTime, List<dynamic>> newEvents) {
    Task task = Task.fromMap(doc.data() as Map<String, dynamic>);
    DateTime date = DateTime(task.date.year, task.date.month, task.date.day);

    // Removes a task if it exists in the map
    if (newEvents[date] != null) {
      newEvents[date]?.removeWhere((event) => event.id == task.id);
      if (newEvents[date]?.isEmpty ?? true) {
        newEvents.remove(date);
      }
    }
  }

  void _addOrUpdateEvent(
      DocumentChange docChange, Map<DateTime, List<dynamic>> newEvents) {
    // Processes an event, adding or updating it in the map

    var doc = docChange.doc;
    Event event = Event.fromMap(doc.data() as Map<String, dynamic>);
    DateTime date = DateTime(event.date.year, event.date.month, event.date.day);

    if (newEvents[date] == null) {
      newEvents[date] = [event];
    } else {
      final index = newEvents[date]!.indexWhere((e) => e.id == event.id);
      if (index != -1) {
        newEvents[date]![index] = event;
      } else {
        newEvents[date]!.add(event);
      }
    }
  }

  void _removeEventFromMap(
      DocumentSnapshot doc, Map<DateTime, List<dynamic>> newEvents) {
    Event event = Event.fromMap(doc.data() as Map<String, dynamic>);
    DateTime date = DateTime(event.date.year, event.date.month, event.date.day);

    // Removes an event if it exists in the map
    if (newEvents[date] != null) {
      newEvents[date]?.removeWhere((event) => event.id == event.id);
      if (newEvents[date]?.isEmpty ?? true) {
        newEvents.remove(date);
      }
    }
  }

  List _listOfDayEvents(DateTime dateTime) {
    return _events[DateTime(dateTime.year, dateTime.month, dateTime.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    // Show a loading spinner while fetching data
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          // Calendar widget to display tasks/events
          TableCalendar(
            firstDay: DateTime(2022),
            lastDay: DateTime(2100),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            onDaySelected: (selectedDay, focusedDay) {
              // Update selected and focused days when a new date is chosen
              if (!isSameDay(_selectedDate, selectedDay)) {
                setState(() {
                  _selectedDate = selectedDay;
                  _focusedDay = focusedDay;
                });
              }
            },
            selectedDayPredicate: (day) {
              // Highlights the currently selected date
              return isSameDay(_selectedDate, day);
            },
            onFormatChanged: (format) {
              // Update the calendar view format (month, week, etc.)
              if (_calendarFormat != format) {
                setState(() {
                  _calendarFormat = format;
                });
              }
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            eventLoader: _listOfDayEvents, // Loads events for a given day
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                // Builds markers for days with events
                if (events.isNotEmpty) {
                  return Positioned(
                    right: 1,
                    bottom: 1,
                    child: _buildEventsMarker(date, events),
                  );
                }
                return SizedBox(); // No marker for days without events
              },
            ),
          ),
          Expanded(
            // List of events/tasks for the selected date
            child: ListView(
              children: _listOfDayEvents(_selectedDate!).map((myEvents) {
                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.calendar_today,
                      color: Colors.teal,
                    ),
                    title: Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text('Title: ${myEvents.title}'),
                    ),
                    subtitle: Text('Description: ${myEvents.description}'),
                    onTap: () {
                      // Navigate to detail page depending on type (Task or Event)
                      if (myEvents is Task) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TaskDetailPage(
                              task: myEvents,
                              userRole: _role!,
                            ),
                          ),
                        );
                      } else if (myEvents is Event) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EventDetailPage(
                              event: myEvents,
                              userRole: _role!,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: (_role == 'Admin' || _role == 'Principal')
          ? FloatingActionButton(
              // Button to create new tasks or events
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TaskEventCreatePage()),
              ),
              backgroundColor: Colors.amber,
              child: Icon(Icons.add),
            )
          : null, // No button for students
    );
  }

  Widget _buildEventsMarker(DateTime date, List events) {
    // Creates a circular marker for days with events
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Text(
          events.length.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
