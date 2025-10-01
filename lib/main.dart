import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:school_connect_app/widget_tree.dart';

var app;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'School Connect',
      theme: ThemeData(
        primarySwatch: Colors.amber,
      ),
      home: WidgetTree(),
    );
  }
}
