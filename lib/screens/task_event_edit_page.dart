import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class TaskEventEditPage extends StatefulWidget {
  final String id;
  final bool isTask;

  TaskEventEditPage({required this.id, required this.isTask});

  @override
  _TaskEventEditPageState createState() => _TaskEventEditPageState();
}

class _TaskEventEditPageState extends State<TaskEventEditPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  List<String> _subjects = [];
  List<String> _grades = [];
  List<String> _selectedSubjects = [];
  List<String> _selectedGrades = [];
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _initializePage(); // Initialize data when page loads
  }

  Future<void> _initializePage() async {
    User? user = FirebaseAuth.instance.currentUser; // Get current user

    if (user != null) {
      // Fetch user document to determine subject, grade access
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      _userRole = userDoc['role'];

      if (_userRole == 'Admin') {
        // For admins, retreve subjects and grades from their user data
        _subjects = List<String>.from(userDoc['subjects']);
        _grades = List<String>.from(userDoc['grade']);
      } else {
        // For non-admins, retreve subjects from the firebase 'subjects' collection, and grades as list from Grade 1 to Grade 12
        QuerySnapshot subjectSnapshot =
            await FirebaseFirestore.instance.collection('subjects').get();
        _subjects =
            subjectSnapshot.docs.map((doc) => doc['name'] as String).toList();
        _grades = List.generate(12, (index) => 'Grade ${index + 1}');
      }
    }

    // Fetch existing task/event details based on the provided id
    final document = await FirebaseFirestore.instance
        .collection(widget.isTask ? 'tasks' : 'events')
        .doc(widget.id)
        .get();

    final data = document.data();
    if (data != null) {
      setState(() {
        // Set form fields with data from the fetched document
        _titleController.text = data['title'];
        _descriptionController.text = data['description'];
        _selectedDate = (data['date'] as Timestamp).toDate();
        if (widget.isTask) {
          // For tasks, populate selected subjects and grades
          _selectedSubjects = List<String>.from(data['subject'] ?? []);
          _selectedGrades = List<String>.from(data['grade'] ?? []);
        }
      });
    }
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      // Validate form fields before saving
      if (widget.isTask &&
          (_selectedSubjects.isEmpty || _selectedGrades.isEmpty)) {
        // Ensure subjects and grades are selected for tasks
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Please select at least one subject and one grade for the task.'),
          ),
        );
        return;
      }

      try {
        // Save entered data
        final updatedData = {
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'date': Timestamp.fromDate(_selectedDate),
        };

        if (widget.isTask) {
          // Save task-specific fields (if editing a task)
          updatedData.addAll({
            'subject': _selectedSubjects,
            'grade': _selectedGrades,
          });
        }

        // Update the task/event document in firestore
        await FirebaseFirestore.instance
            .collection(widget.isTask ? 'tasks' : 'events')
            .doc(widget.id)
            .update(updatedData);

        Navigator.of(context).pop(true); // Close the screen and return true
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving. Please try again.')),
        );
      }
    }
  }

  Future<void> _delete() async {
    try {
      // Delete the task/event in firestore
      await FirebaseFirestore.instance
          .collection(widget.isTask ? 'tasks' : 'events')
          .doc(widget.id)
          .delete();
      Navigator.of(context).pop(true); // Close the page and return true
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting. Please try again.')),
      );
    }
  }

  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate; // Update selected date
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Determine app bar title based on task or event
        title: Text(widget.isTask ? 'Edit Task' : 'Edit Event'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _save,
          ),
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: _delete,
          ),
        ],
      ),
      // Form for editing task/event
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          // Display fields as a list in UI
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: 'Title'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter a title'
                    : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(labelText: 'Description'),
                maxLines: 5,
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter a description'
                    : null,
              ),
              if (widget
                  .isTask) // Display subject and grade selection only for tasks
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Subjects',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    ..._subjects.map((subject) {
                      return CheckboxListTile(
                        title: Text(subject),
                        value: _selectedSubjects.contains(subject),
                        onChanged: (selected) {
                          setState(() {
                            if (selected!) {
                              _selectedSubjects.add(subject);
                            } else {
                              _selectedSubjects.remove(subject);
                            }
                          });
                        },
                      );
                    }).toList(),
                    Text('Grades',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    ..._grades.map((grade) {
                      return CheckboxListTile(
                        title: Text(grade),
                        value: _selectedGrades.contains(grade),
                        onChanged: (selected) {
                          setState(() {
                            if (selected!) {
                              _selectedGrades.add(grade);
                            } else {
                              _selectedGrades.remove(grade);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ],
                ),
              ListTile(
                title: Text(
                    'Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}'),
                trailing: Icon(Icons.calendar_today),
                onTap: _selectDate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
