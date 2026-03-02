import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'question_detail_page.dart';
import 'base_page.dart';

class ProfileViewPage extends StatelessWidget {
  final String userId;

  const ProfileViewPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BasePage(
        currentIndex: 2, // Assuming this is the profile tab
        body: FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.hasError) {
              return const Center(child: Text('Error loading profile.'));
            }

            final userDoc = snapshot.data!;
            final userData = userDoc.data() as Map<String, dynamic>?;

            // Safely access fields and handle missing data
            final username = userData?['username'] ?? 'Unknown User';
            final name = userData?['name'] ?? 'No Name';
            final program = userData?['program'] ?? 'Not Specified';
            final semester = userData?['semester'] ?? 'Not Specified';
            final profilePicUrl = userData?['profilePicUrl'];

            // Format the semester for better context
            String formattedSemester = _formatSemester(semester);

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),

                    // Profile Picture Section
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9370DB), Color(0xFFC2A2F2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: profilePicUrl != null && profilePicUrl.isNotEmpty
                            ? Image.network(
                                profilePicUrl,
                                fit: BoxFit.cover,
                              )
                            : const Icon(
                                Icons.person,
                                size: 70,
                                color: Colors.white,
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Username Section
                    Text(
                      '@$username',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 20),

                    // User Details Section
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.person, size: 25),
                              const SizedBox(width: 4),
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.school, size: 25),
                              const SizedBox(width: 4),
                              Text(
                                program,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.calendar_today, size: 25),
                              const SizedBox(width: 4),
                              Text(
                                formattedSemester,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tabs for Questions and Replies
                    DefaultTabController(
                      length: 2,
                      child: Column(
                        children: [
                          const TabBar(
                            indicatorColor: Colors.purple,
                            labelColor: Colors.black,
                            tabs: [
                              Tab(text: "Questions"),
                              Tab(text: "Replies"),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 400,
                            child: TabBarView(
                              children: [
                                // Tab 1: Questions
                                _buildQuestionsTab(context, userId, username),
                                // Tab 2: Replies
                                _buildRepliesTab(context, userId),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuestionsTab(BuildContext context, String userId, String username) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('questions')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, questionSnapshot) {
        if (questionSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (questionSnapshot.hasError) {
          return const Center(child: Text('Error loading questions.'));
        }
        if (!questionSnapshot.hasData || questionSnapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No questions available.'));
        }
        final questions = questionSnapshot.data!.docs;
        return ListView.builder(
          itemCount: questions.length,
          itemBuilder: (context, index) {
            final questionData = questions[index];
            final subject = questionData.get('subject') ?? 'Unknown Subject';
            final questionText = questionData.get('question') ?? 'No Question Text';
            final questionId = questionData.id;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                title: Text(subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(questionText),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuestionDetailPage(
                        username: username,
                        subject: subject,
                        question: questionText,
                        questionId: questionId,
                        hasAudio: false,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRepliesTab(BuildContext context, String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('replies')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, replySnapshot) {
        if (replySnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (replySnapshot.hasError) {
          return const Center(child: Text('No replies yet.'));
        }
        if (!replySnapshot.hasData || replySnapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No replies available.'));
        }
        final replies = replySnapshot.data!.docs;
        return ListView.builder(
          itemCount: replies.length,
          itemBuilder: (context, index) {
            final replyData = replies[index];
            final replyText = replyData.get('replyText') ?? 'No Reply Text';

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                title: const Text('Reply:', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(replyText),
              ),
            );
          },
        );
      },
    );
  }

  // Helper method to format the semester
  String _formatSemester(String semester) {
    switch (semester) {
      case '1':
        return 'Semester 1';
      case '2':
        return 'Semester 2';
      case '3':
        return 'Semester 3';
      case '4':
        return 'Semester 4';
      case '5':
        return 'Semester 5';
      case '6':
        return 'Semester 6';
      default:
        return 'Not Specified';
    }
  }
}
