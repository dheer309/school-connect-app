import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:school_connect_app/auth/auth.dart';
import 'package:school_connect_app/utils/schemas.dart';

class RegisterPage extends StatefulWidget {
  final String? role;

  RegisterPage({this.role});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  String? errorMessage = '';
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedRole;
  final List<String> _roles = ['Principal', 'Admin', 'Student'];
  String? _selectedGrade;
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
  List<String> _selectedGrades = [];
  List<String> _selectedSubjects = [];
  List<Subject> _subjects = [];

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.role ?? 'Student';
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    // Fetches all subjects from Firestore
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection('subjects').get();
    setState(() {
      _subjects =
          snapshot.docs.map((doc) => Subject.fromFirestore(doc)).toList();
    });
  }

  // Validates inputs and creates a new user in firebase auth and firestore
  Future<void> createUserWithEmailAndPassword() async {
    if (_fullNameController.text.trim().isEmpty) {
      setState(() {
        errorMessage =
            'Full name must be provided.'; // If user doesn't enter full name
      });
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        errorMessage =
            'Passwords do not match'; // If password and confirm password don't match
      });
      return;
    }

    if (_selectedRole == 'Student' && _selectedGrade == null) {
      setState(() {
        errorMessage =
            'Grade must be selected.'; // If user (student) doesn't select a grade
      });
      return;
    }

    if (_selectedRole == 'Admin' && _selectedGrades.isEmpty) {
      setState(() {
        errorMessage =
            'At least one grade must be selected.'; // If user (student) doesn't select a grade
      });
      return;
    }

    try {
      // Create user with Auth and add user data to Firestore
      await Auth().createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
        fullname: _fullNameController.text,
        role: _selectedRole!,
        grade: _selectedRole == 'Student' ? [_selectedGrade!] : _selectedGrades,
        subjects: _selectedSubjects,
      );
      setState(() {
        errorMessage = '';
      });
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      // Handle Firebase Auth errors
      setState(() {
        if (e.code == 'email-already-in-use') {
          errorMessage =
              'Email account already in use!'; // Email already registered
        } else if (e.code == 'invalid-email') {
          errorMessage =
              'Please provide a valid email!'; // Invalid email formatting
        } else {
          errorMessage = e.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Register"),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Input fields for user details
            TextField(
              controller: _fullNameController,
              decoration: InputDecoration(labelText: "Full Name"),
            ),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            TextField(
              controller: _confirmPasswordController,
              decoration: InputDecoration(labelText: "Confirm Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),

            // Dropdown for selecting role (if role is not predefined)
            if (widget.role == null)
              DropdownButtonFormField<String>(
                value: _selectedRole,
                items: _roles.map((String role) {
                  return DropdownMenuItem<String>(
                    value: role,
                    child: Text(role),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedRole = newValue;
                    _selectedGrades.clear();
                    _selectedGrade = null;
                  });
                },
                decoration: InputDecoration(labelText: 'Role'),
              ),
            SizedBox(height: 20),

            // Grade dropdown for students
            if (_selectedRole == 'Student')
              DropdownButtonFormField<String>(
                value: _selectedGrade,
                items: _grades.map((String grade) {
                  return DropdownMenuItem<String>(
                    value: grade,
                    child: Text(grade),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedGrade = newValue;
                  });
                },
                decoration: InputDecoration(labelText: 'Grade'),
              ),
            SizedBox(height: 20),

            // Grade selection for Admins
            if (_selectedRole == 'Admin')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assign Grades'),
                  SizedBox(height: 10),
                  ..._grades.map((grade) {
                    return CheckboxListTile(
                      title: Text(grade),
                      value: _selectedGrades.contains(grade),
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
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
            SizedBox(height: 20),

            // Subject selection for Students/Admins
            if (_selectedRole == 'Student' || _selectedRole == 'Admin')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assign Subjects'),
                  SizedBox(height: 10),
                  ..._subjects.map((subject) {
                    return CheckboxListTile(
                      title: Text(subject.name),
                      value: _selectedSubjects.contains(subject.name),
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            _selectedSubjects.add(subject.name);
                          } else {
                            _selectedSubjects.remove(subject.name);
                          }
                        });
                      },
                    );
                  }).toList(),
                ],
              ),

            // Display error message if present
            if (errorMessage != null && errorMessage!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  errorMessage!,
                  style: TextStyle(color: Colors.red),
                ),
              ),

            // Register button
            Container(
              margin: EdgeInsets.only(bottom: 40),
              child: Center(
                child: ElevatedButton(
                  onPressed: createUserWithEmailAndPassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  child: Text(
                    "Register",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
