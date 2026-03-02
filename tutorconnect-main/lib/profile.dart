import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'base_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool isEditing = false;
  bool isUpdating = false; // Prevent multiple updates
  final TextEditingController nameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();

  String? selectedSemester;
  String? selectedProgram;

  final List<String> semesterOptions = ['1', '2', '3', '4', '5', '6', 'Other'];
  final List<String> programOptions = [
    'CDCS110',
    'CDCS230',
    'CDCS264',
    'CDCS267',
    'CDCS270'
  ];

  @override
  void initState() {
    super.initState();
    _logCurrentUser();
    _fetchUserData();
  }

  void _logCurrentUser() {
    User? currentUser = _auth.currentUser;
    if (currentUser != null) {
      debugPrint("Authenticated User UID: ${currentUser.uid}");
      debugPrint("Authenticated User Email: ${currentUser.email}");
    } else {
      debugPrint("No authenticated user.");
    }
  }

  Future<void> _fetchUserData() async {
    User? currentUser = _auth.currentUser;

    if (currentUser == null) {
      Fluttertoast.showToast(msg: "No authenticated user found.");
      debugPrint("No authenticated user.");
      return;
    }

    debugPrint("Fetching data for UID: ${currentUser.uid}");

    try {
      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _firestore.collection('users').doc(currentUser.uid).get();

      if (userDoc.exists && userDoc.data() != null) {
        final data = userDoc.data()!;
        setState(() {
          nameController.text = data['name'] ?? '';
          usernameController.text = data['username'] ?? '';
          contactController.text = data['contact'] ?? '';
          selectedSemester = data['semester'] != null &&
                  semesterOptions.contains(data['semester'])
              ? data['semester']
              : null;
          selectedProgram = data['program'] != null &&
                  programOptions.contains(data['program'])
              ? data['program']
              : null;

          isEditing = false; // Ensure editing mode is off after fetching data
        });

        debugPrint("User data fetched successfully: $data");
      } else {
        Fluttertoast.showToast(msg: "User profile does not exist.");
        debugPrint("No profile found for UID: ${currentUser.uid}");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error fetching user data: $e");
      debugPrint("Error fetching user data: $e");
    }
  }

  Future<void> _updateUserData() async {
    if (isUpdating) return; // Prevent concurrent updates
    setState(() {
      isUpdating = true;
    });

    User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      Fluttertoast.showToast(msg: "No authenticated user found.");
      setState(() {
        isUpdating = false;
      });
      return;
    }

    if (nameController.text.trim().isEmpty ||
        usernameController.text.trim().isEmpty ||
        selectedProgram == null ||
        selectedSemester == null ||
        contactController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "All fields must be filled in.");
      setState(() {
        isUpdating = false;
      });
      return;
    }

    try {
      await _firestore.collection('users').doc(currentUser.uid).set({
        'name': nameController.text.trim(),
        'username': usernameController.text.trim(),
        'program': selectedProgram!,
        'semester': selectedSemester!,
        'contact': contactController.text.trim(),
      }, SetOptions(merge: true));

      Fluttertoast.showToast(msg: "Profile updated successfully.");
      setState(() {
        isEditing = false;
      });
    } catch (e) {
      Fluttertoast.showToast(msg: "Failed to update profile: $e");
      debugPrint("Error updating profile: $e");
    } finally {
      setState(() {
        isUpdating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      currentIndex: 2,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFFCE4EC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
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
                  child: const Center(
                    child: Icon(Icons.person, size: 70, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),

                // Editable Fields Section
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        _buildField(Icons.account_circle, "Name", nameController),
                        _buildDivider(),
                        _buildField(Icons.person, "Username", usernameController),
                        _buildDivider(),
                        _buildDropdownField(
                            Icons.school, "Program", selectedProgram, programOptions),
                        _buildDivider(),
                        _buildDropdownField(
                            Icons.calendar_today, "Semester", selectedSemester, semesterOptions),
                        _buildDivider(),
                        _buildField(Icons.phone, "Contact Info", contactController),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Edit/Save Button
                ElevatedButton(
                  onPressed: () {
                    if (isEditing) {
                      _updateUserData();
                    } else {
                      setState(() {
                        isEditing = true;
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9370DB),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isUpdating
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          isEditing ? 'Save Changes' : 'Edit Profile',
                          style: const TextStyle(color: Colors.white),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(IconData icon, String label, TextEditingController controller) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF9370DB)),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: isEditing
          ? TextField(
              controller: controller,
              decoration: InputDecoration(labelText: "Enter $label"),
            )
          : Text(controller.text.isNotEmpty ? controller.text : 'Not Specified'),
    );
  }

  Widget _buildDropdownField(IconData icon, String label, String? value, List<String> options) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF9370DB)),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: isEditing
          ? DropdownButtonFormField<String>(
              value: value,
              decoration: InputDecoration(labelText: "Select $label"),
              items: options.map((String option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  if (label == "Program") {
                    selectedProgram = newValue;
                  } else if (label == "Semester") {
                    selectedSemester = newValue;
                  }
                });
              },
            )
          : Text(value ?? 'Not Specified'),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 20, thickness: 1, indent: 16, endIndent: 16);
  }
}
