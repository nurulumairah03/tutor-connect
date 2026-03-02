import 'package:flutter/material.dart';
import 'base_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';
import 'question_detail_page.dart';

class MyQuestionsPage extends StatefulWidget {
  const MyQuestionsPage({super.key});

  @override
  _MyQuestionsPageState createState() => _MyQuestionsPageState();
}

class _MyQuestionsPageState extends State<MyQuestionsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final userId = AuthService().currentUser?.uid;

    return BasePage(
      currentIndex: 0,
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                const Text(
                  "My Questions",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9370DB),
                  ),
                ),
                const SizedBox(height: 16),

                // Search Bar
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF9370DB), // Purple border
                      width: 1.5,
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
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                    textAlignVertical: TextAlignVertical.center,
                    style: const TextStyle(fontSize: 16, color: Colors.black),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(
                        Icons.search,
                        color: Color(0xFF9370DB),
                      ),
                      hintText: "Search for questions or subject...",
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),

                // List of Questions
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('questions')
                        .where('userId', isEqualTo: userId)
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        print('Firestore Error: ${snapshot.error}');
                        return const Center(
                          child: Text('Error loading questions.'),
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text('No questions available.'),
                        );
                      }

                      final allQuestions = snapshot.data!.docs;

                      // Filter questions based on search query
                      final filteredQuestions = allQuestions.where((doc) {
                        final subject =
                            (doc.get('subject') as String).toLowerCase();
                        final question =
                            (doc.get('question') as String).toLowerCase();
                        return subject.contains(_searchQuery) ||
                            question.contains(_searchQuery);
                      }).toList();

                      if (filteredQuestions.isEmpty) {
                        return const Center(
                          child: Text('No questions match your search.'),
                        );
                      }

                      return ListView.builder(
                        itemCount: filteredQuestions.length,
                        itemBuilder: (context, index) {
                          final questionData = filteredQuestions[index];

                          try {
                            final subject = questionData.get('subject') ?? 'Unknown Subject';
                            final questionText = questionData.get('question') ?? 'No Question Text';
                            final notes = questionData.get('notes') ?? '';
                            final questionId = questionData.id;
                            final timestamp =
                                (questionData.get('createdAt') as Timestamp?)
                                    ?.toDate();
                            final timeAgo = _formatTimestamp(timestamp);

                            return FutureBuilder<int>(
                              future: _getRepliesCount(questionId),
                              builder: (context, replySnapshot) {
                                final repliesCount = replySnapshot.data ?? 0;
                                return _buildQuestionCard(
                                  subject: subject,
                                  question: questionText,
                                  notes: notes,
                                  timeAgo: timeAgo,
                                  questionId: questionId,
                                  repliesCount: repliesCount,
                                  context: context,
                                  userId: userId,
                                );
                              },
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
              ],
            ),
          ),

          // Floating Action Button
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              backgroundColor: const Color(0xFF9370DB),
              onPressed: () {
                Navigator.pushNamed(context, '/addquestion');
              },
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<int> _getRepliesCount(String questionId) async {
    try {
      final replies = await FirebaseFirestore.instance
          .collection('questions')
          .doc(questionId)
          .collection('replies')
          .get();
      return replies.docs.length;
    } catch (e) {
      print('Error fetching replies count for $questionId: $e');
      return 0;
    }
  }

Widget _buildQuestionCard({
  required String subject,
  required String question,
  required String notes,
  required String timeAgo,
  required String questionId,
  required int repliesCount,
  required BuildContext context,
  required String? userId,
}) {
  return Card(
    margin: const EdgeInsets.only(bottom: 16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    elevation: 3,
    child: InkWell(
      onTap: () async {
        String username = "Loading...";
        if (userId != null) {
          try {
            final userDoc = await FirebaseFirestore.instance
                .collection('users')
                .doc(userId)
                .get();
            if (userDoc.exists) {
              username = userDoc.get('username') ?? "Unknown User";
            }
          } catch (e) {
            print("Error fetching username: $e");
          }
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QuestionDetailPage(
              username: username,
              subject: subject,
              question: question,
              questionId: questionId,
              hasAudio: false,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xFF9370DB),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    subject,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF9370DB),
                    ),
                  ),
                  Text(
                    timeAgo,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                question,
                style: const TextStyle(fontSize: 14),
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  "Notes: $notes",
                  style: const TextStyle(
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.comment,
                    color: Color(0xFF9370DB),
                    size: 18, // Slightly larger icon size
                  ),
                  const SizedBox(width: 6), // Spacing between icon and text
                  Text(
                    "$repliesCount",
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 16, // Slightly larger text size
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}




  String _formatTimestamp(DateTime? timestamp) {
    if (timestamp == null) return '';
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
}
