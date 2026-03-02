import 'package:flutter/material.dart';
import 'base_page.dart'; // Ensure this imports your BasePage file

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BasePage(
      currentIndex: 1, // Update to the correct index for navigation (e.g., About tab index)
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E5F5), Color(0xFFE3F2FD)], // Pastel gradient
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo Section
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Image.asset(
                      'assets/images/logo.png', // Replace with the actual path to your logo
                      height: 100, // Adjust the size as needed
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Description Section
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: const Text(
                    "StudentConnect is a platform designed for students to engage academically and collaboratively. It features a Q&A community where students can post questions and get answers from peers, fostering a supportive and interactive learning environment.",
                    style: TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),
                const SizedBox(height: 24),

                // Features Section
                const Text(
                  "Features:",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9370DB),
                  ),
                ),
                const SizedBox(height: 16),
                _buildFeatureTile(
                  context,
                  icon: Icons.question_answer,
                  title: "Q&A Community",
                  subtitle:
                      "Post questions and receive answers from peers to foster collaborative learning.",
                ),
                _buildFeatureTile(
                  context,
                  icon: Icons.notifications,
                  title: "Instant Notifications",
                  subtitle:
                      "Stay updated with real-time notifications for important updates.",
                ),
                _buildFeatureTile(
                  context,
                  icon: Icons.group,
                  title: "Supportive Network",
                  subtitle:
                      "Build a strong campus community through peer collaboration.",
                ),
                const SizedBox(height: 24),

                // Closing Statement
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: const Text(
                    "StudentConnect empowers students to excel academically while fostering a strong sense of community and collaboration on campus.",
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTile(BuildContext context,
      {required IconData icon, required String title, required String subtitle}) {
    return GestureDetector(
      onTap: () {}, // Add any onTap functionality if needed
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF9370DB).withOpacity(0.2),
            child: Icon(icon, color: const Color(0xFF9370DB)),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
