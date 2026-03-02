import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReplyScreen extends StatefulWidget {
  final String questionId;

  const ReplyScreen({required this.questionId, Key? key}) : super(key: key);

  @override
  _ReplyScreenState createState() => _ReplyScreenState();
}

class _ReplyScreenState extends State<ReplyScreen> {
  final TextEditingController _replyController = TextEditingController();
  final ValueNotifier<TextStyle> _currentTextStyle =
      ValueNotifier(TextStyle(fontSize: 16, color: Colors.black));
  TextAlign _currentTextAlign = TextAlign.left;

  // Undo/Redo History
  final List<String> _undoStack = [];
  final List<String> _redoStack = [];

  @override
  void initState() {
    super.initState();

    // Add initial empty state to the undo stack
    _undoStack.add(_replyController.text);

    // Listen to text changes to manage undo stack
    _replyController.addListener(() {
      final currentText = _replyController.text;
      if (_undoStack.isEmpty || _undoStack.last != currentText) {
        _undoStack.add(currentText);
        _redoStack.clear(); // Clear redo stack on new input
      }
    });
  }

  void _undo() {
    if (_undoStack.length > 1) {
      final currentText = _undoStack.removeLast();
      _redoStack.add(currentText);
      _replyController.text = _undoStack.last;
      _replyController.selection = TextSelection.collapsed(
        offset: _replyController.text.length,
      );
    }
  }

  void _redo() {
    if (_redoStack.isNotEmpty) {
      final redoText = _redoStack.removeLast();
      _undoStack.add(redoText);
      _replyController.text = redoText;
      _replyController.selection = TextSelection.collapsed(
        offset: _replyController.text.length,
      );
    }
  }

  void _applyBulletPoints() {
    final currentText = _replyController.text;
    _replyController.text = currentText.split('\n').map((line) {
      if (line.startsWith('- ')) {
        return line.substring(2); // Remove the bullet
      } else {
        return '- $line'; // Add the bullet
      }
    }).join('\n');
    _replyController.selection = TextSelection.collapsed(
        offset: _replyController.text.length); // Keep cursor at the end
  }

  void _chooseTextColor(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose a text colour'),
        content: SingleChildScrollView(
          child: Wrap(
            spacing: 10,
            children: [
              _colorOption(Colors.black, "Black"),
              _colorOption(Colors.red, "Red"),
              _colorOption(Colors.blue, "Blue"),
              _colorOption(Colors.green, "Green"),
              _colorOption(Colors.purple, "Purple"),
              _colorOption(Colors.orange, "Orange"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _colorOption(Color color, String label) {
    return GestureDetector(
      onTap: () {
        _updateTextColor(color);
        Navigator.pop(context);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey.shade300),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF9370DB),
        title: const Text(
          'Write Your Answer',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                // Formatting Toolbar with horizontal scrolling
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.format_bold),
                          tooltip: 'Bold',
                          onPressed: () {
                            _updateTextStyle(
                              fontWeight: _currentTextStyle.value.fontWeight == FontWeight.bold
                                  ? FontWeight.normal
                                  : FontWeight.bold,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.format_italic),
                          tooltip: 'Italic',
                          onPressed: () {
                            _updateTextStyle(
                              fontStyle: _currentTextStyle.value.fontStyle == FontStyle.italic
                                  ? FontStyle.normal
                                  : FontStyle.italic,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.format_underline),
                          tooltip: 'Underline',
                          onPressed: () {
                            _updateTextStyle(
                              underline: _currentTextStyle.value.decoration != TextDecoration.underline,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.undo),
                          tooltip: 'Undo',
                          onPressed: _undo,
                        ),
                        IconButton(
                          icon: const Icon(Icons.redo),
                          tooltip: 'Redo',
                          onPressed: _redo,
                        ),
                        IconButton(
                          icon: const Icon(Icons.format_list_bulleted),
                          tooltip: 'Bullet Points',
                          onPressed: _applyBulletPoints,
                        ),
                        IconButton(
                          icon: const Icon(Icons.color_lens),
                          tooltip: 'Text Color',
                          onPressed: () {
                            _chooseTextColor(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Reply Box
                ValueListenableBuilder<TextStyle>(
                  valueListenable: _currentTextStyle,
                  builder: (context, style, child) {
                    return Container(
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
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: _replyController,
                        maxLines: 8,
                        textAlign: _currentTextAlign,
                        style: style,
                        decoration: InputDecoration(
                          hintText: 'Write your answer here...',
                          hintStyle: const TextStyle(color: Colors.grey),
                          border: InputBorder.none,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                // Character Counter
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${_replyController.text.length} / 500 characters',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 16),
                // Post Reply Button
                Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9370DB),
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: () async {
                      final replyText = _replyController.text.trim();
                      if (replyText.isNotEmpty) {
                        await FirebaseFirestore.instance
                            .collection('questions')
                            .doc(widget.questionId)
                            .collection('replies')
                            .add({
                          'userId': FirebaseAuth.instance.currentUser!.uid,
                          'replyText': replyText,
                          'createdAt': FieldValue.serverTimestamp(),
                        });

                        _replyController.clear();

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Reply posted successfully!')),
                        );
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Reply cannot be empty')),
                        );
                      }
                    },
                    icon: const Icon(Icons.send, color: Colors.white),
                    label: const Text(
                      'Post Reply',
                      style: TextStyle(color: Colors.white),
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

  void _updateTextStyle({FontWeight? fontWeight, bool? underline, FontStyle? fontStyle}) {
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

  void _updateTextColor(Color color) {
    _currentTextStyle.value = _currentTextStyle.value.copyWith(color: color);
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }
}
