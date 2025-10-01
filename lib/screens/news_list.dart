import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:school_connect_app/firebase/firebase_functions.dart';
import 'package:school_connect_app/screens/news_create.dart';
import 'package:school_connect_app/screens/news_detail.dart';
import 'package:school_connect_app/screens/news_edit.dart';
import 'package:school_connect_app/utils/schemas.dart';

class NewsListPage extends StatefulWidget {
  @override
  _NewsListPageState createState() => _NewsListPageState();
}

class _NewsListPageState extends State<NewsListPage> {
  String? _role;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserRole(); // fetch the user's role on initialization
  }

  Future<void> _fetchUserRole() async {
    // Retrieves the user's role from Firestore
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String? role = await FirestoreServices.getUserRole(user.uid);
      setState(() {
        _role = role;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteNews(String newsId) async {
    // Deletes a news item from Firestore
    try {
      await FirebaseFirestore.instance.collection('news').doc(newsId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('News deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete news')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      // Floating action button for adding news, visible only to principal and admin
      floatingActionButton: (_role == 'Admin' || _role == 'Principal')
          ? FloatingActionButton(
              heroTag: 'newsAddPageFAB',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NewsCreatePage(),
                  ),
                );
              },
              child: Icon(Icons.add),
              backgroundColor: Colors.amber,
            )
          : null,
      body: StreamBuilder<QuerySnapshot>(
        // Stream of news items from Firestore
        stream: FirebaseFirestore.instance.collection('news').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(),
            );
          }
          return ListView(
            children: snapshot.data!.docs.map((doc) {
              // Convert Firestore document into a NewsArticle object
              NewsArticle newsArticle =
                  NewsArticle.fromMap(doc.data() as Map<String, dynamic>);
              return Card(
                margin: EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (newsArticle.coverImageUrl.isNotEmpty)
                      Image.network(newsArticle.coverImageUrl),
                    ListTile(
                      title: Text(newsArticle.title),
                      subtitle: Text(
                        newsArticle.content,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        // Navigate to news detail page when tapped
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                NewsDetailPage(newsArticle: newsArticle),
                          ),
                        );
                      },
                      // Edit/delete options visible only for principal and admin
                      trailing: (_role == 'Admin' || _role == 'Principal')
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit),
                                  onPressed: () {
                                    // Navigate to edit page
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => NewsEditPage(
                                            newsArticle: newsArticle),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete),
                                  onPressed: () {
                                    // Delete the selected news
                                    _deleteNews(newsArticle.id);
                                  },
                                ),
                              ],
                            )
                          : null,
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
