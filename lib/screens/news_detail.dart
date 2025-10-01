import 'package:flutter/material.dart';
import 'package:school_connect_app/utils/schemas.dart';

class NewsDetailPage extends StatelessWidget {
  final NewsArticle newsArticle;

  NewsDetailPage({required this.newsArticle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(newsArticle.title),
      ),
      body: SingleChildScrollView(
        // Wrap content with SingleChildScrollView to allow scrolling for long articles
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start, // Align content to the left
            children: [
              // Conditionally display cover image if its URL is not empty
              if (newsArticle.coverImageUrl.isNotEmpty)
                Image.network(
                  newsArticle.coverImageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 200,
                ),
              SizedBox(height: 20),
              Text(
                newsArticle.title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Container(
                child: Text(newsArticle.content),
                margin: EdgeInsets.only(bottom: 40),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
