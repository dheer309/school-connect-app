import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditAdminPage extends StatefulWidget {
  final String adminId;

  EditAdminPage({required this.adminId});

  @override
  _EditAdminPageState createState() => _EditAdminPageState();
}

class _EditAdminPageState extends State<EditAdminPage> {
  // Key for form validation
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();

  // Lists for subjects and grades
  List<String> _subjects = [];
  List<String> _assignedSubjects = [];
  List<String> _grades = [
    'Grade 1',
    'Grade 2',
    'Grade 3',
    'Grade 4',
    'Grade 5',
    'Grade 6',
    'Grade 7',
    'Grade 8',
    'Grade 9',
    'Grade 10',
    'Grade 11',
    'Grade 12'
  ];
  List<String> _assignedGrades = [];

  @override
  void initState() {
    super.initState();
    // Fetch subjects and assigned data on initialization
    _fetchSubjects();
    _fetchAssignedSubjects();
  }

  Future<void> _fetchSubjects() async {
    // Retrieve subjects from Firestore
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection('subjects').get();
    setState(() {
      _subjects = snapshot.docs.map((doc) => doc['name'] as String).toList();
    });
  }

  Future<void> _fetchAssignedSubjects() async {
    // Fetch admin details from Firestore
    DocumentSnapshot snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.adminId)
        .get();
    setState(() {
      _fullNameController.text = snapshot['fullname'];
      _emailController.text = snapshot['email'];
      _assignedSubjects = List<String>.from(snapshot['subjects']);
      _assignedGrades = List<String>.from(snapshot['grade'] ?? []);
    });
  }

  void _toggleSubject(String subject) {
    // Toggle subject selection
    setState(() {
      if (_assignedSubjects.contains(subject)) {
        _assignedSubjects.remove(subject);
      } else {
        _assignedSubjects.add(subject);
      }
    });
  }

  void _toggleGrade(String grade) {
    // Toggle grade selection
    setState(() {
      if (_assignedGrades.contains(grade)) {
        _assignedGrades.remove(grade);
      } else {
        _assignedGrades.add(grade);
      }
    });
  }

  Future<void> _saveAssignments() async {
    if (_formKey.currentState!.validate()) {
      // Update admin data in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.adminId)
          .update({
        'fullname': _fullNameController.text,
        'email': _emailController.text,
        'subjects': _assignedSubjects,
        'grades': _assignedGrades,
      });
      // Navigate back to previous screen
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Admin'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Full Name input field
              TextFormField(
                controller: _fullNameController,
                decoration: InputDecoration(labelText: 'Full Name'),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter a full name';
                  }
                  return null;
                },
              ),
              // Email input field
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email'),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter an email';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              Text(
                'Assign Subjects',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              // Fetch subjects into a checkbox list
              Expanded(
                child: ListView(
                  children: _subjects.map((subject) {
                    return CheckboxListTile(
                      title: Text(subject),
                      value: _assignedSubjects.contains(subject),
                      onChanged: (bool? value) {
                        _toggleSubject(subject);
                      },
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Assign Grades',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              // Fetch grades into a checkbox list
              Expanded(
                child: ListView(
                  children: _grades.map((grade) {
                    return CheckboxListTile(
                      title: Text(grade),
                      value: _assignedGrades.contains(grade),
                      onChanged: (bool? value) {
                        _toggleGrade(grade);
                      },
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveAssignments,
                child: Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
