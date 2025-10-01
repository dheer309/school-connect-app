import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:school_connect_app/utils/schemas.dart';

class NewsEditPage extends StatefulWidget {
  final NewsArticle newsArticle;

  NewsEditPage({required this.newsArticle});

  @override
  _NewsEditPageState createState() => _NewsEditPageState();
}

class _NewsEditPageState extends State<NewsEditPage> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _content;
  File? _imageFile;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    // Initialize with existing news data
    _title = widget.newsArticle.title;
    _content = widget.newsArticle.content;
  }

  Future<void> _pickImage() async {
    // Opens image picker to select a new image
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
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
    return await taskSnapshot.ref.getDownloadURL();
  }

  Future<void> _updateNews() async {
    // Validates and updates the news article in Firestore
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isUploading = true;
      });
      _formKey.currentState!.save();

      // Use existing image URL if no new image is uploaded
      String imageUrl = widget.newsArticle.coverImageUrl;
      if (_imageFile != null) {
        imageUrl = await _uploadImage(_imageFile!);
      }

      // Create an updated NewsArticle object
      NewsArticle updatedNews = NewsArticle(
        id: widget.newsArticle.id,
        title: _title,
        content: _content,
        date: widget.newsArticle.date,
        coverImageUrl: imageUrl,
      );

      // Update Firestore document with new data
      await FirebaseFirestore.instance
          .collection('news')
          .doc(updatedNews.id)
          .update(updatedNews.toMap());

      Navigator.pop(context); // Return to the previous screen
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit News'),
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
                        initialValue: _title, // Prefills the title field
                        decoration: InputDecoration(labelText: 'Title'),
                        validator: (value) {
                          if (value!.isEmpty) return 'Please enter a title';
                          return null;
                        },
                        onSaved: (value) {
                          _title = value!;
                        },
                      ),
                      TextFormField(
                        initialValue: _content, // Prefills the content field
                        decoration: InputDecoration(labelText: 'Content'),
                        validator: (value) {
                          if (value!.isEmpty) return 'Please enter content';
                          return null;
                        },
                        onSaved: (value) {
                          _content = value!;
                        },
                        maxLines: 5,
                      ),
                      SizedBox(height: 20),
                      _imageFile != null
                          ? Image.file(_imageFile!) // Displays selected image
                          : ElevatedButton(
                              onPressed: _pickImage,
                              child: Text('Pick Cover Image'),
                            ),
                      SizedBox(height: 20),
                      _isUploading
                          ? CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: _updateNews,
                              child: Text('Update'),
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
