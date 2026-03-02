import 'dart:convert';
import 'dart:io';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;


import 'auth_service.dart';

class AddQuestion extends StatefulWidget {
  const AddQuestion({super.key});

  @override
  _AddQuestionState createState() => _AddQuestionState();
}

class _AddQuestionState extends State<AddQuestion> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final ValueNotifier<TextStyle> _currentTextStyle =
      ValueNotifier(TextStyle(fontSize: 16, color: Colors.black));
  final ValueNotifier<TextAlign> _currentTextAlign =
      ValueNotifier(TextAlign.left);
  String? _selectedSubject;
  String? _base64Image;
  String? _localImagePath;

  List<String> subjects = [
    "CSC402", "CSC413", "CSC429", "CTU552", "HBU111", "MAT421", "STA416",
    "CSC404", "CSC510", "ELC501", "HBU121", "ICT450", "ITT400", "MAT423",
    "CSC435", "CSC520", "CTU554", "HBU131", "ICT504", "ICT602", "TMC401",
    "CSC577", "CSC578", "CSC660", "ELC650", "ICT551", "MGT400", "TMC451",
    "CSC575", "CSC661", "CSP600", "ENT600", "HRM533", "ISP642", "TMC501",
    "CSC579", "CSC584", "CSP650", "EET699", "ICT652"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF9370DB),
                Color(0xFF87B7D7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          "Post a Question",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFF3E5F5),
                        Color(0xFFEDE7F6),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSubjectDropdown(),
                        const SizedBox(height: 16),
                        _buildFormattingToolbar(),
                        const SizedBox(height: 16),
                        _buildQuestionInput(),
                        const SizedBox(height: 16),
                        _buildNotesInput(),
                        const SizedBox(height: 16),
                        _buildImagePicker(),
                        const SizedBox(height: 16),
                        _buildSubmitButton(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubjectDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownSearch<String>(
        popupProps: const PopupProps.menu(
          showSelectedItems: true,
          showSearchBox: true,
        ),
        items: subjects,
        dropdownDecoratorProps: const DropDownDecoratorProps(
          dropdownSearchDecoration: InputDecoration(
            labelText: "Choose Subject",
            hintText: "Search or select subject",
            border: InputBorder.none,
          ),
        ),
        onChanged: (value) {
          setState(() {
            _selectedSubject = value;
          });
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a subject';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildFormattingToolbar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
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
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            _toolbarIcon(Icons.format_bold, () {
              _updateTextStyle(
                fontWeight: _currentTextStyle.value.fontWeight == FontWeight.bold
                    ? FontWeight.normal
                    : FontWeight.bold,
              );
            }),
            _toolbarIcon(Icons.format_italic, () {
              _updateTextStyle(
                fontStyle: _currentTextStyle.value.fontStyle == FontStyle.italic
                    ? FontStyle.normal
                    : FontStyle.italic,
              );
            }),
            _toolbarIcon(Icons.format_underline, () {
              _updateTextStyle(
                underline: _currentTextStyle.value.decoration !=
                    TextDecoration.underline,
              );
            }),
            _toolbarIcon(
                Icons.format_align_left, () => _updateTextAlign(TextAlign.left)),
            _toolbarIcon(Icons.format_align_center,
                () => _updateTextAlign(TextAlign.center)),
            _toolbarIcon(Icons.format_align_right,
                () => _updateTextAlign(TextAlign.right)),
          ],
        ),
      ),
    );
  }

  Widget _toolbarIcon(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: IconButton(
        icon: Icon(icon, size: 20, color: Colors.grey[700]),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildQuestionInput() {
    return ValueListenableBuilder<TextStyle>(
      valueListenable: _currentTextStyle,
      builder: (context, style, child) {
        return ValueListenableBuilder<TextAlign>(
          valueListenable: _currentTextAlign,
          builder: (context, align, child) {
            return TextFormField(
              controller: _questionController,
              maxLines: 5,
              style: style,
              textAlign: align,
              decoration: InputDecoration(
                labelText: "Write your question...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your question';
                }
                return null;
              },
            );
          },
        );
      },
    );
  }

  Widget _buildNotesInput() {
    return TextFormField(
      controller: _notesController,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: "Add notes (optional)...",
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Upload Image (optional)", style: TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _pickImage,
          child: const Text("Select Image"),
        ),
        if (_base64Image != null) // Show image preview if available
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Image.memory(base64Decode(_base64Image!), height: 100),
          ),
      ],
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      // Convert the image to a base64 string
      final bytes = await File(image.path).readAsBytes();
      setState(() {
        _base64Image = base64Encode(bytes);
      });
    }

    // Save the image locally
    final directory = await getApplicationDocumentsDirectory();
    final String imagePath = '${directory.path}/${image?.name}';
    await File(image!.path).copy(imagePath);

    // Store the local image path as needed
    setState(() {
      _localImagePath = imagePath; // Add this as a new variable
    });
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.zero,
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onPressed: () async {
        if (_formKey.currentState?.validate() ?? false) {
          String questionText = _questionController.text;
          String selectedSubject = _selectedSubject!;
          String notes = _notesController.text;

          await AuthService().addQuestion(
            subject: selectedSubject,
            questionText: questionText,
            notes: notes.isNotEmpty ? notes : null,
            base64Image: _base64Image,
            localImagePath: _localImagePath
          );

          _questionController.clear();
          _notesController.clear();
          setState(() {
            _selectedSubject = null;
            _base64Image = null;
            _localImagePath = null;
          });

          Navigator.pop(context);
        }
      },
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF9370DB),
              Color(0xFF87B7D7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: Container(
          height: 50,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.telegram, color: Colors.white),
              const SizedBox(width: 8),
              const Text(
                "Post Question",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateTextStyle(
      {FontWeight? fontWeight, bool? underline, FontStyle? fontStyle}) {
    _currentTextStyle.value = _currentTextStyle.value.copyWith(
      fontWeight: fontWeight ?? _currentTextStyle.value.fontWeight,
      fontStyle: fontStyle ?? _currentTextStyle.value.fontStyle,
      decoration: underline == true
          ? TextDecoration.underline
          : underline == false
              ? null
              : _currentTextStyle.value.decoration,
    );
  }

  void _updateTextAlign(TextAlign align) {
    _currentTextAlign.value = align;
  }
}
