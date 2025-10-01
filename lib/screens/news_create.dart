import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:school_connect_app/utils/schemas.dart';

class NewsCreatePage extends StatefulWidget {
  @override
  _NewsCreatePageState createState() => _NewsCreatePageState();
}

class _NewsCreatePageState extends State<NewsCreatePage> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _content = '';
  File? _imageFile;
  bool _isUploading = false;

  Future<void> _pickImage() async {
    // Allows user to select an image from the gallery
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path); // Saves the picked image
      });
    }
  }

  Future<String> _uploadImage(File image) async {
    // Uploads the image to Firebase Storage and returns its URL
    String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    Reference storageRef =
        FirebaseStorage.instance.ref().child('news_images').child(fileName);
    UploadTask uploadTask = storageRef.putFile(image);
    TaskSnapshot taskSnapshot = await uploadTask;
    return await taskSnapshot.ref.getDownloadURL(); // Return the image URL
  }

  Future<void> _saveNews() async {
    // Validates the form and saves the news to Firestore
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isUploading = true;
      });
      _formKey.currentState!.save();

      String imageUrl = '';
      if (_imageFile != null) {
        imageUrl = await _uploadImage(_imageFile!); // Upload image if present
      }

      // Create a news article object
      NewsArticle newsArticle = NewsArticle(
        id: FirebaseFirestore.instance.collection('news').doc().id,
        title: _title,
        content: _content,
        date: DateTime.now(),
        coverImageUrl: imageUrl,
      );

      // Save the news article to Firestore
      await FirebaseFirestore.instance
          .collection('news')
          .doc(newsArticle.id)
          .set(newsArticle.toMap());

      Navigator.pop(context); // Return to the previous screen
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create News'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        decoration: InputDecoration(labelText: 'Title'),
                        validator: (value) {
                          // Validate title field
                          if (value!.isEmpty) return 'Please enter a title';
                          return null;
                        },
                        onSaved: (value) {
                          _title = value!; // Save the title
                        },
                      ),
                      TextFormField(
                        decoration: InputDecoration(labelText: 'Content'),
                        validator: (value) {
                          // Validate content field
                          if (value!.isEmpty) return 'Please enter content';
                          return null;
                        },
                        onSaved: (value) {
                          _content = value!; // Save the content
                        },
                        maxLines: 5, // Allow multiline input
                      ),
                      SizedBox(height: 20),
                      _imageFile != null
                          ? Image.file(_imageFile!) // Display selected image
                          : ElevatedButton(
                              onPressed: _pickImage, // Pick an image
                              child: Text('Pick Cover Image'),
                            ),
                      SizedBox(height: 20),
                      _isUploading
                          ? CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: _saveNews, // Save the news
                              child: Text('Save'),
                            ),
                    ],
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
