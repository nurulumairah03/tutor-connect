import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; // Import Lottie package
import 'package:share_plus/share_plus.dart';

import 'base_page.dart';
import 'reply_screen.dart';

class QuestionDetailPage extends StatelessWidget {
  final String username; // The poster's username
  final String subject;
  final String? question;
  final String? localImagePath;
  final String? base64Image;
  final bool hasAudio;
  final String questionId;

  const QuestionDetailPage({
    Key? key,
    required this.username,
    required this.subject,
    this.question,
    this.localImagePath,
    this.base64Image,
    required this.hasAudio,
    required this.questionId,
  }) : super(key: key);

  Future<String> _getUsername(String userId) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      return userDoc.get('username') ?? 'Unknown Username';
    } catch (e) {
      return 'Unknown Username';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      currentIndex: 0, // Set appropriate tab index if needed
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with gradient and back button
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF9370DB),
                    Color(0xFFB19CD9)
                  ], // Purple gradient
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      subject,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Question details styled like the home page
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF9370DB), // Purple border
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User details
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFF9370DB),
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        username,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Question text
                  if (question != null)
                    Text(
                      question!,
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  const SizedBox(height: 12),

                  // Display Image Button
                  TextButton(
                    onPressed: () {
                      if (localImagePath != null && localImagePath!.isNotEmpty) {
                        final File localImage = File(localImagePath!);

                        if (localImage.existsSync()) {
                          // Display local image
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.file(
                                          localImage,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text('Close'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        } else if (base64Image != null) {
                          // Fallback: Decode and display Base64 image
                          final decodedBytes = base64Decode(base64Image!);

                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.memory(
                                          decodedBytes,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text('Close'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        } else {
                          // If no image is available
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('No image available.')),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No image available.')),
                        );
                      }
                    },
                    child: const Text(
                      'View Image',
                      style: TextStyle(
                        color: Color(0xFF9370DB),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Replies and timestamp
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('questions')
                            .doc(questionId)
                            .collection('replies')
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return Row(
                              children: const [
                                Icon(
                                  Icons.comment,
                                  color: Color(0xFF9370DB),
                                  size: 18,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  '0', // Default to 0 if no data yet
                                  style: TextStyle(
                                    color: Color(0xFF9370DB),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            );
                          }
                          final replyCount = snapshot.data!.docs.length;
                          return Row(
                            children: [
                              const Icon(
                                Icons.comment,
                                color: Color(0xFF9370DB),
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$replyCount', // Dynamically display the actual count
                                style: const TextStyle(
                                  color: Color(0xFF9370DB),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      Text(
                        '3 days ago', // Example timestamp (adjust dynamically)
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
            const SizedBox(height: 24),

            // Reply Button
            Align(
              alignment: Alignment.bottomRight,
              child: TextButton.icon(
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
                  color: Color(0xFF9370DB), // Reply icon
                  size: 28,
                ),
                label: const Text(
                  "Reply",
                  style: TextStyle(
                    color: Color(0xFF9370DB), // Reply text
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.all(0),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ElevatedButton(
            //   onPressed: _shareNote, // Calls the updated method
            //   style: ElevatedButton.styleFrom(
            //     backgroundColor: Colors.purple,
            //     padding: const EdgeInsets.all(11.0),
            //   ),
            //   child: const Row(
            //     mainAxisSize: MainAxisSize.min,
            //     children: [
            //       Icon(Icons.share, color: Colors.white, size: 40,),
            //     ],
            //   ),
            // ),

            // Answers header with gradient underline
            const Text(
              'Answers:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.black,
              ),
            ),
            Container(
              height: 3,
              width: 80,
              margin: const EdgeInsets.only(top: 4, bottom: 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF9370DB),
                    Color(0xFFB19CD9),
                  ],
                ),
              ),
            ),

            // Answers List
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('questions')
                  .doc(questionId)
                  .collection('replies')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 175,
                          height: 175,
                          child: Lottie.asset('assets/images/noquestion.json'),
                        ),
                        const SizedBox(height: 2.0),
                        Column(
                          children: [
                            const Text(
                              "Seems like there's no answers yet.",
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4.0),
                            const Text(
                              "Be the first to help!",
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }

                final replies = snapshot.data!.docs;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: replies.length,
                  itemBuilder: (context, index) {
                    final reply = replies[index];
                    final replyText = reply.get('replyText');
                    final userId = reply.get('userId');
                    final createdAt = reply.get('createdAt');

                    // Check if createdAt is null or not a Timestamp, and handle accordingly
                    DateTime? createdDate;
                    if (createdAt != null && createdAt is Timestamp) {
                      createdDate = createdAt.toDate();
                    }

                    return FutureBuilder<String>(
                      future: _getUsername(userId),
                      builder: (context, snapshot) {
                        final replyUsername = snapshot.data ?? 'Loading...';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF9370DB), // Purple border
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                backgroundColor: const Color(0xFF9370DB),
                                child: const Icon(Icons.person, color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      replyUsername,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      replyText,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      createdDate != null
                                          ? _formatTimestamp(createdDate)
                                          : 'Unknown time',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    // Share button for this reply
                                    TextButton(
                                      onPressed: () {
                                        _shareNote(replyText); // Share this specific reply
                                      },
                                      child: const Text('Share Reply', style: TextStyle(color: Color(0xFF9370DB))),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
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

  void _shareNote(String? replyText) async {
    // Prepare the base content
    String content = "Check out this question on $subject:\n\n";
    content += question != null ? "Question: \n$question\n\n" : "";

    // Include the specific reply in the shared content
    if (replyText != null) {
      content += "Reply: \n$replyText\n\n";
    }

    content += "Join the discussion now and share your thoughts! \n🚀 #LearnTogetherGrowTogether \n🚀 #TutorConnect";
    
    // Use the Share package to share the content
    await Share.share(content);
  }
}