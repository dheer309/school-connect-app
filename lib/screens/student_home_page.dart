import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_connect_app/screens/calendar_page.dart';
import 'package:school_connect_app/screens/news_list.dart';
import 'package:school_connect_app/screens/profile_page.dart';
import 'package:school_connect_app/utils/base_homepage.dart';
import 'package:school_connect_app/utils/schemas.dart';

class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  final _user = FirebaseAuth.instance.currentUser;
  int _completedTasks = 0;
  int _remainingTasks = 0;
  List<String> _userGrades = [];
  List<String> _userSubjects = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserData(); // fetch user data on initialization
  }

  Future<void> _fetchUserData() async {
    // Retrieve user grades and subjects from Firestore
    if (_user == null) return;

    final userSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(_user.uid)
        .get();

    // Initialize local subject and grade lists
    if (userSnapshot.exists) {
      final userData = userSnapshot.data() as Map<String, dynamic>;
      setState(() {
        _userGrades = List<String>.from(userData['grade'] ?? []);
        _userSubjects = List<String>.from(userData['subjects'] ?? []);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseHomePage(
      key: UniqueKey(),
      role: 'Student',
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      // Bottom navbar
      destinations: const <NavigationDestination>[
        NavigationDestination(
          selectedIcon: Icon(Icons.home),
          icon: Icon(Icons.home_outlined),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.newspaper),
          label: 'News',
        ),
        NavigationDestination(
          icon: Icon(Icons.calendar_month),
          label: 'Calendar',
        ),
        NavigationDestination(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
      pages: [
        _buildHomePage(context),
        NewsListPage(),
        CalendarPage(),
        ProfilePage(user: _user),
      ],
    );
  }

  Widget _buildHomePage(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      // Retrieve stream of tasks from Firestore
      stream: FirebaseFirestore.instance.collection('tasks').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        // Parse tasks and filter them based on user grades and subjects
        final tasks = snapshot.data?.docs
                .map((doc) => Task.fromMap(doc.data() as Map<String, dynamic>))
                .toList() ??
            [];

        // Fetch relevant tasks - through matching task subject and grade with the user's subjects and grades
        final relevantTasks = tasks.where((task) {
          final isGradeMatch = task.grade.any((grade) {
            return _userGrades.contains(grade);
          });

          final isSubjectMatch = _userSubjects.isEmpty ||
              task.subject.any((subject) {
                return _userSubjects.contains(subject);
              });

          return isGradeMatch &&
              isSubjectMatch; // true if both match, else false
        }).toList();

        // Calculate completed and remaining tasks
        _completedTasks = relevantTasks
            .where((task) => task.completedBy.contains(_user?.uid))
            .length;
        _remainingTasks = relevantTasks.length - _completedTasks;

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              _buildUserGreeting(), // greeting section
              const SizedBox(height: 16),
              _buildTaskSummary(), // task summary section
              const SizedBox(height: 16),
              _buildNewsSection(context), // news preview section
              _buildEventsSection(context), // events preview section
            ],
          ),
        );
      },
    );
  }

  Widget _buildUserGreeting() {
    // Fetch user's name and greet them
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(_user?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        // Handle data snapshots errors
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        if (!snapshot.hasData) {
          return const Text('User not found');
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>;
        final fullName = userData['fullname'];

        return Text(
          'Hello $fullName!',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
        );
      },
    );
  }

  Widget _buildTaskSummary() {
    // Display summary of completed and remaining tasks
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildTaskSection(
              context,
              title: 'Tasks Completed',
              value: _completedTasks,
              color: Colors.green,
            ),
            _buildTaskSection(
              context,
              title: 'Tasks Remaining',
              value: _remainingTasks,
              color: Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskSection(
    BuildContext context, {
    required String title,
    required int value,
    required Color color,
  }) {
    // Helper widget for task count sections
    return Column(
      children: [
        Text(
          '$value',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }

  Widget _buildNewsSection(BuildContext context) {
    // Display a preview of the latest news
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('news')
          .orderBy('date', descending: true)
          .limit(2)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        var newsDocs = snapshot.data!.docs;
        // Navigate to news page on click
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedIndex = 1;
            });
          },
          // News preview card where the news data is rendered
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // card title
                  Text(
                    'Latest News',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall!
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  // Preview news articles
                  ...newsDocs.map((doc) {
                    NewsArticle newsArticle = NewsArticle.fromMap(
                      doc.data() as Map<String, dynamic>,
                    );
                    // ListTile to parse the news data as a list
                    return ListTile(
                      title: Text(
                        newsArticle.title,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      subtitle: Text(
                        newsArticle.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEventsSection(BuildContext context) {
    // Display a preview of upcoming deadlines/events
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = 2; // navigate to calendar page
        });
      },
      // Card to show the calendar
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title of the card
              Text(
                'Upcoming Deadlines and Events',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall!
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              // Calendar widget
              CalendarDatePicker(
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 30)),
                lastDate: DateTime.now().add(const Duration(days: 30)),
                onDateChanged: (date) {}, // currently unused
              ),
            ],
          ),
        ),
      ),
    );
  }
}
