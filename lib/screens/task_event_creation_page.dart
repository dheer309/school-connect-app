import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class TaskEventCreatePage extends StatefulWidget {
  @override
  _TaskEventCreatePageState createState() => _TaskEventCreatePageState();
}

class _TaskEventCreatePageState extends State<TaskEventCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool isTask = true;
  List<String> _subjects = [];
  List<String> _grades = [];
  List<String> _selectedSubjects = [];
  List<String> _selectedGrades = [];
  String? _userRole;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _initializePage(); // Initialize data when page loads
  }

  void _initializePage() async {
    User? user = FirebaseAuth.instance.currentUser; // Get current user
    _userId = user?.uid; // Extract user ID

    if (_userId != null) {
      // Fetch user document from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .get();
      _userRole = userDoc['role']; // Get user role

      if (_userRole == 'Admin') {
        // For admins, retrieve subjects and grades from their user data
        _subjects = List<String>.from(userDoc['subjects']);
        _grades = List<String>.from(userDoc['grade']);
      } else {
        // For non-admins, fetch subjects from the 'subjects' collection and grades from list of Grade 1 to Grade 12
        QuerySnapshot subjectSnapshot =
            await FirebaseFirestore.instance.collection('subjects').get();
        _subjects =
            subjectSnapshot.docs.map((doc) => doc['name'] as String).toList();

        _grades = List.generate(12, (index) => 'Grade ${index + 1}');
      }
    }

    setState(() {}); // Update UI after data is fetched
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      // Validate form fields before saving
      if (isTask && (_selectedSubjects.isEmpty || _selectedGrades.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Please select at least one subject and one grade for the task.'),
          ),
        );
        return; // Stop saving if validation fails
      }

      try {
        // save task or event data as a dictionary
        final taskOrEventData = {
          'id': FirebaseFirestore.instance
              .collection(isTask ? 'tasks' : 'events')
              .doc()
              .id,
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'date': Timestamp.fromDate(_selectedDate),
          'createdBy': _userId,
        };

        if (isTask) {
          // Add task-specific fields if creating a task
          taskOrEventData.addAll({
            'subject': _selectedSubjects,
            'grade': _selectedGrades,
          });
        }

        // Save data to Firestore
        await FirebaseFirestore.instance
            .collection(isTask ? 'tasks' : 'events')
            .doc(taskOrEventData['id'] as String)
            .set(taskOrEventData);

        Navigator.of(context).pop(); // close the page after successful save
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving task/event. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Task/Event'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _save, // button to save the created task or event
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          // List view which displays the task or event form
          child: ListView(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: Text('Task'),
                      leading: Radio<bool>(
                        value: true,
                        groupValue: isTask,
                        onChanged: (value) {
                          setState(() {
                            isTask =
                                value!; // Update flag to determine if task or event, based on radio button selection
                          });
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      title: Text('Event'),
                      leading: Radio<bool>(
                        value: false,
                        groupValue: isTask,
                        onChanged: (value) {
                          setState(() {
                            isTask =
                                value!; // Update flag to determine if task or event, based on radio button selection
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              // Title field
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              // Description field
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(labelText: 'Description'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
                maxLines: 5,
              ),
              if (isTask) // Display subject and grade forms if selected task in radio button
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  // Display checkboxes for selecting subjects
                  children: [
                    Text(
                      'Subjects',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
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
                    // Display checkboxes for selecting grades
                    Text(
                      'Grades',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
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
              // Form to select date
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

  // Define the behavior of date picker
  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }
}
