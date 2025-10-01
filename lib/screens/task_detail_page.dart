import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:school_connect_app/screens/task_event_edit_page.dart';
import 'package:school_connect_app/utils/schemas.dart';
import 'package:intl/intl.dart';

class TaskDetailPage extends StatefulWidget {
  final Task task;
  final String userRole;

  TaskDetailPage({required this.task, required this.userRole});

  @override
  _TaskDetailPageState createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  bool _isLoading = false;
  bool? _isTaskCompleteForStudent;

  @override
  void initState() {
    super.initState();
    _checkTaskCompletionStatus(); // Check task completion status on load
  }

  Future<void> _checkTaskCompletionStatus() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null && widget.userRole == 'Student') {
      // Check if currently logged-in student has completed the task
      setState(() {
        _isTaskCompleteForStudent = widget.task.completedBy.contains(user.uid);
      });
    }
  }

  Future<void> _deleteTask(BuildContext context) async {
    // Delete the task from Firestore
    await FirebaseFirestore.instance
        .collection('tasks')
        .doc(widget.task.id)
        .delete();
    Navigator.of(context).pop(); // Navigate to previous screen
  }

  Future<void> _editTask(BuildContext context) async {
    // Navigate to the task edit page
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TaskEventEditPage(
          id: widget.task.id,
          isTask: true, // Indicate editing a task
        ),
      ),
    );
  }

  Future<void> _markTaskCompleteForStudent(String studentId) async {
    // Update the task document to mark the student's task as completed
    await FirebaseFirestore.instance
        .collection('tasks')
        .doc(widget.task.id)
        .update({
      'completedBy':
          FieldValue.arrayUnion([studentId]), // Add student ID to completedBy
    });

    setState(() {
      widget.task.completedBy.add(studentId);
      if (widget.userRole == 'Student' &&
          FirebaseAuth.instance.currentUser?.uid == studentId) {
        _isTaskCompleteForStudent = true; // Update completion status in UI
      }
    });
  }

  Future<void> _unmarkTaskCompleteForStudent(String studentId) async {
    // Update the task document to remove the student from completedBy
    await FirebaseFirestore.instance
        .collection('tasks')
        .doc(widget.task.id)
        .update({
      'completedBy': FieldValue.arrayRemove([studentId]),
    });

    setState(() {
      widget.task.completedBy.remove(studentId);
      if (widget.userRole == 'Student' &&
          FirebaseAuth.instance.currentUser?.uid == studentId) {
        _isTaskCompleteForStudent = false; // Update completion status in UI
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(fontSize: 18.0);
    final titleStyle = TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task.title),
        actions: widget.userRole != 'Student'
            ? [
                // Edit and delete buttons for admin and principal
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => _editTask(context),
                ),
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () => _deleteTask(context),
                ),
              ]
            : null,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Show task details and completion
            Text(widget.task.title, style: titleStyle),
            SizedBox(height: 20),
            Text('Description: ${widget.task.description}', style: textStyle),
            SizedBox(height: 20),
            Text('Date: ${DateFormat('yyyy-MM-dd').format(widget.task.date)}',
                style: textStyle),
            SizedBox(height: 20),
            Text('Subjects: ${widget.task.subject.join(', ')}',
                style: textStyle),
            SizedBox(height: 20),
            Text('Grades: ${widget.task.grade.join(', ')}', style: textStyle),
            if (widget.userRole == 'Student') ...[
              SizedBox(height: 20),
              Text(
                _isTaskCompleteForStudent == true ? 'Complete' : 'Incomplete',
                style: TextStyle(
                  fontSize: 18.0,
                  color: _isTaskCompleteForStudent == true
                      ? Colors.green
                      : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            // Show students who recieved the task, with checkmark (if principal or admin)
            if (widget.userRole == 'Principal' ||
                widget.userRole == 'Admin') ...[
              SizedBox(height: 20),
              Text('Recipients:', style: titleStyle),
              SizedBox(height: 10),
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .where('role',
                                isEqualTo: 'Student') // Fetch all students
                            .where('subjects',
                                arrayContainsAny:
                                    widget.task.subject) // Filter by subjects
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return Center(child: CircularProgressIndicator());
                          }
                          List<DocumentSnapshot> students = snapshot.data!.docs;
                          students = students.where((student) {
                            List<dynamic> studentGrades = student['grade'] ??
                                []; // Get student's assigned grades
                            return studentGrades.any((grade) =>
                                widget.task.grade.contains(
                                    grade)); // Check if student's grade matches task's grade
                          }).toList();

                          // If no students recieve the task
                          if (students.isEmpty) {
                            return Text('No students have received this task.',
                                style: TextStyle(fontSize: 16.0));
                          }
                          return ListView.builder(
                            itemCount: students.length,
                            itemBuilder: (context, index) {
                              var student = students[index];
                              bool isComplete = widget.task.completedBy
                                  .contains(student
                                      .id); // Check if student has completed the task
                              // Show students as a list in UI
                              return ListTile(
                                title: Text(student['fullname']),
                                subtitle: Text(student['email']),
                                trailing: IconButton(
                                  icon: Icon(
                                    isComplete
                                        ? Icons.check_circle
                                        : Icons.check_circle_outline,
                                    color: isComplete
                                        ? Colors.green
                                        : null, // Show check mark according to student's completion
                                  ),
                                  onPressed: () async {
                                    if (isComplete) {
                                      await _unmarkTaskCompleteForStudent(
                                          student.id);
                                    } else {
                                      await _markTaskCompleteForStudent(
                                          student.id);
                                    }
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
