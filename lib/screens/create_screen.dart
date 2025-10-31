import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:note_app/services/notes.dart';
import 'package:note_app/utils/colors.dart';

class CreateScreen extends StatefulWidget {
  final Map<String, dynamic>? note;
  const CreateScreen({super.key, this.note});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final _titleCon = TextEditingController();
  final _contentCon = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  File? pickedImage;

  @override
  void initState() {
    if (widget.note != null) {
      _titleCon.text = widget.note!['title'];
      _contentCon.text = widget.note!['content'];
    }
    super.initState();
  }

  pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        pickedImage = File(image.path);
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No image selected')));
    }
  }

  // @override
  // void dispose() {
  //   _titleCon.dispose();
  //   _contentCon.dispose();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        title: Text(widget.note != null ? 'Edit Note' : 'Create Note'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Form(
              key: _formKey,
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
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Enter a title' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contentCon,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Content',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Enter content' : null,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: pickedImage != null
                        ? Image.file(pickedImage!)
                        : widget.note != null && widget.note!['image_path'] != ''
                            ? Image.network(
                                fit: BoxFit.contain,
                                DataNotes().getImageUrl(widget.note!['image_path']),
                              )
                            : Placeholder(),
                  ),
                  const SizedBox(height: 8),
                  // Image.network(
                  //   DataNotes().getImageUrl(widget.note!['image_path']),
                  // ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.image),
                      label: const Text('pick image'),
                      onPressed: () {
                        pickImage();
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () async {
                        if (_formKey.currentState!.validate()) {
                          setState(() => _isLoading = true);

                          if (widget.note != null) {
                            // update note
                            await DataNotes().update(
                              widget.note!['id'],
                              _titleCon.text.trim(),
                              _contentCon.text.trim(),
                              pickedImage != null ? await DataNotes().uploadImage(pickedImage!) : widget.note!['image_path'],
                            );
                          } else {
                            // create note
                            String? imageUrl;

                            if (pickedImage != null) {
                              imageUrl = await DataNotes().uploadImage(pickedImage!);
                            }

                            await DataNotes().create(
                              _titleCon.text.trim(),
                              _contentCon.text.trim(),
                              imageUrl ?? '', // empty string if no image
                            );
                          }

                          if (mounted) Navigator.pop(context);
                          setState(() => _isLoading = false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: textColor,
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              widget.note != null ? 'Edit' :
                              'Create',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
