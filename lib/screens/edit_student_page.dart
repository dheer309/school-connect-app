import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_connect_app/utils/schemas.dart'; // Import for Subject class

class EditStudentPage extends StatefulWidget {
  final String studentId;

  EditStudentPage({required this.studentId});

  @override
  _EditStudentPageState createState() => _EditStudentPageState();
}

class _EditStudentPageState extends State<EditStudentPage> {
  // Key for form validation
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();

  // Lists for selected subjects and all subjects
  List<String> _selectedSubjects = [];
  List<Subject> _subjects = [];

  // Selected grade and all possible grades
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

  @override
  void initState() {
    super.initState();
    _loadStudentDetails();
    _loadSubjects();
  }

  Future<void> _loadStudentDetails() async {
    // Retrieve student data from Firestore
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.studentId)
        .get();

    Map<String, dynamic> student = doc.data() as Map<String, dynamic>;

    _fullNameController.text = student['fullname'];
    _emailController.text = student['email'];

    _selectedSubjects = List<String>.from(student['subjects'] ?? []);

    String? studentGrade =
        student['grade'] != null && student['grade'].isNotEmpty
            ? student['grade'][0]
            : null;

    if (_grades.contains(studentGrade)) {
      _selectedGrade = studentGrade;
    } else {
      // Set default grade if student grade is not in the list
      _selectedGrade = _grades.isNotEmpty ? _grades[0] : null;
    }
  }

  Future<void> _loadSubjects() async {
    // Retrieve all subjects from Firestore
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection('subjects').get();
    setState(() {
      // Convert Firestore data to a list of Subject objects
      _subjects =
          snapshot.docs.map((doc) => Subject.fromFirestore(doc)).toList();
    });
  }

  Future<void> _updateStudent() async {
    if (_formKey.currentState!.validate()) {
      // Update student data in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.studentId)
          .update({
        'fullname': _fullNameController.text,
        'email': _emailController.text,
        'subjects': _selectedSubjects,
        'grade': [_selectedGrade],
      });

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Student'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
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
              // Create a dropdown containing each grade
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
              Text('Assign Subjects'),
              SizedBox(height: 10),
              // Create a checkbox list for each subject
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
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _updateStudent,
                child: Text('Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
