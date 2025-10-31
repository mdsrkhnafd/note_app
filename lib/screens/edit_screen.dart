import 'package:flutter/material.dart';
import 'package:note_app/services/notes.dart';
import 'package:note_app/utils/colors.dart';

class EditScreen extends StatefulWidget {
  final Map<String, dynamic> note;
  const EditScreen({super.key, required this.note});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late TextEditingController _titleCon;
  late TextEditingController _contentCon;
  bool _isLoading = false;

  @override
  void initState() {
    _titleCon = TextEditingController(text: widget.note['title']);
    _contentCon = TextEditingController(text: widget.note['content']);
    super.initState();
  }

  @override
  void dispose() {
    _titleCon.dispose();
    _contentCon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        title: const Text('Edit Note'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _titleCon,
              decoration: InputDecoration(
                hintText: 'Title',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentCon,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Content',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () async {
                        setState(() => _isLoading = true);
                        await DataNotes().update(
                          widget.note['id'],
                          _titleCon.text.trim(),
                          _contentCon.text.trim(),
                          widget.note['image_path'],
                        );
                        setState(() => _isLoading = false);
                        Navigator.pop(context, true); // return true to refresh
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: textColor,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Update Note'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
