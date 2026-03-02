import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tutorconnect/question_detail_page.dart';
import 'package:tutorconnect/reply_screen.dart';
import 'auth_service.dart';
import 'base_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'package:lottie/lottie.dart'; // Import Lottie package
import 'profile_view.dart';
import 'package:intl/intl.dart'; // Import the intl package

class HomePage extends StatefulWidget {
  const HomePage({super.key, Object? user});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  User? _user;

  String _searchQuery = ""; // Search query
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true; // Track loading state
  String _username = "User    "; // Default username

  @override
  void initState() {
    super.initState();

    // Listen for authentication state changes
    _authService.authStateChanges.listen((user) {
      setState(() {
        _user = user;
      });
      if (_user == null) {
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        // Fetch user profile from Firestore
        _fetchUserProfile(_user!.uid);
      }
    });

    // Simulate loading delay
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _isLoading = false; // Set loading to false after 2 seconds
      });
    });
  }

  Future<void> _fetchUserProfile(String userId) async {
    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      if (userDoc.exists) {
        setState(() {
          _username = userDoc.get('username') ?? "User    "; // Retrieve username from Firestore
        });
      }
    } catch (e) {
      print('Error fetching user profile: $e');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true; // Set loading to true while refreshing
    });

    // Simulate a delay for loading
    await Future.delayed(const Duration(seconds: 2));

    // Fetch user profile again
    if (_user != null) {
      await _fetchUserProfile(_user!.uid);
    }

    setState(() {
      _isLoading = false; // Set loading to false after refreshing
    });
  }

  @override
  void dispose() {
    _searchController.dispose(); // Dispose the controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      currentIndex: 1,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hi $_username!", // Use the fetched username
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ),
            const SizedBox(height: 4),
            const Text(
              "Search and explore questions posted recently.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            // Search Bar
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [
                    Color.fromARGB(255, 191, 136, 214),
                    Color.fromARGB(255, 135, 183, 215)
                  ], // Purple to blue gradient
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor:
                      Colors.transparent, // Transparent to show the gradient
                  hintText: "Search by question or subject...",
                  hintStyle: const TextStyle(
                    fontSize: 14, // Smaller font size for the hint text
                    color: Colors.white70 // Hint text color to contrast with gradient
                  ),
                  prefixIcon: const Icon(Icons.search,
                      color: Colors.white), // White icon
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none, // Remove border to maintain the gradient look
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                ),
                style: const TextStyle(
                  fontSize: 14, // Smaller font size for input text
                  color: Colors.white // Input text color to contrast with gradient
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase(); // Update search query
                  });
                },
              ),
            ),

            const SizedBox(height: 16),
            // Questions List
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshData,
                child: _isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 100, // Control the width of the animation
                              height: 100, // Control the height of the animation
                              child: Lottie.asset('assets/images/loading.json'),
                            ),
                            const SizedBox(height: 16),
                            const Text('LOADING..', style: TextStyle(fontSize: 16)),
                          ],
                        ),
                      )
                    : StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('questions')
                            .orderBy('createdAt', descending: true)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            print('Firestore Error: ${snapshot.error}');
                            return const SizedBox(); // Remove unnecessary error messages
                          }

                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return const SizedBox(); // Do nothing if no data
                          }

                          final questions = snapshot.data!.docs.where((doc) {
                            final questionText =
                                doc.get('question')?.toString().toLowerCase() ?? '';
                            final subject =
                                doc.get('subject')?.toString().toLowerCase() ?? '';
                            return questionText.contains(_searchQuery) ||
                                subject.contains(_searchQuery);
                          }).toList();

                          if (questions.isEmpty) {
                            return const SizedBox(); // Do nothing if no questions match
                          }

                          return ListView.builder(
                            itemCount: questions.length,
                            itemBuilder: (context, index) {
                              final questionData = questions[index];

                              try {
                                final subject = questionData.get('subject') ?? 'Unknown Subject';
                                final questionText = questionData.get('question') ?? 'No Question Text';
                                final userId = questionData.get('userId') ?? 'Unknown User';
                                final questionId = questionData.id;
                                final timestamp = (questionData.get('createdAt') as Timestamp?)?.toDate();
                                final timePosted = _formatTimestamp(timestamp);

                                return _buildQuestionCard(
                                  context,
                                  questionId: questionId,
                                  userId: userId,
                                  subject: subject,
                                  question: questionText,
                                  timePosted: timePosted,
                                );
                              } catch (e) {
                                print('Error processing document at index $index: $e');
                                return const SizedBox();
                              }
                            },
                          );
                        },
                      ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(
    BuildContext context, {
    required String questionId,
    required String userId,
    required String subject,
    String? question,
    required String timePosted,
  }) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (userSnapshot.hasError || !userSnapshot.hasData) {
          return const Center(child: Text('Error loading user.'));
        }

        final userDoc = userSnapshot.data!;
        final username = userDoc.get('username') ?? 'Unknown User';

        return FutureBuilder<QuerySnapshot>(
          future: FirebaseFirestore.instance
              .collection('questions')
              .doc(questionId)
              .collection('replies')
              .get(),
          builder: (context, replySnapshot) {
            if (replySnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final replyCount = replySnapshot.data?.docs.length ?? 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF9370DB),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuestionDetailPage(
                        username: username,
                        subject: subject,
                        question: question,
                        hasAudio: false,
                        questionId: questionId,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              // Profile Icon
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: const Color(0xFF9370DB),
                                child: const Icon(Icons.person, color: Colors.white),
                              ),
                              const SizedBox(width: 8),
                              // Clickable Username
                              GestureDetector(
                                onTap: () {
                                  // Navigate to ProfileViewPage when username is tapped
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProfileViewPage(userId: userId),
                                    ),
                                  );
                                },
                                child: Text(
                                  username,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            subject,
                            style: const TextStyle(
                              color: Color(0xFF9370DB),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (question != null)
                        Text(
                          question,
                          style: const TextStyle(color: Colors.black),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.comment,
                                color: Color(0xFF9370DB),
                                size: 18, // Consistent icon size
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "$replyCount",
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16, // Consistent text size
                                ),
                              ),
                              const SizedBox(width: 12), // Space between count and button
                              IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ReplyScreen(questionId: questionId),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.reply,
                                  color: Color(0xFF9370DB),
                                  size: 20, // Consistent icon size
                                ),
                                tooltip: "Reply", // Tooltip for clarity
                              ),
                            ],
                          ),
                          Text(
                            timePosted, // Display the formatted date and time
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatTimestamp(DateTime? timestamp) {
    if (timestamp == null) return '';

    // Format the date and time
    final DateFormat formatter = DateFormat('dd MMM yyyy, HH:mm'); // Adjust the format as needed
    return formatter.format(timestamp);
  }
}