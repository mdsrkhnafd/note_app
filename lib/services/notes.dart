import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class DataNotes {
  final supa = Supabase.instance.client;

  Future<void> create(String title, String content , String? imageUrl) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      await supa.from('notes').insert({
        'title': title,
        'content': content,
        'image_path': imageUrl ?? '',
        'uuid': user.id, // 👈 Save logged-in user’s UUID
      });

      print('✅ Note created successfully for user: ${user.id}');
    } catch (e) {
      print('❌ Error creating note: $e');
    }
  }

  Future<List<Map<String, dynamic>>> read() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      final response = await supa
          .from('notes')
          .select()
          .eq('uuid', user.id); // 👈 Fetch only user’s notes

      print('📄 Notes fetched for ${user.id}: $response');
      return response;
    } catch (e) {
      print('❌ Error reading notes: $e');
      return [];
    }
  }

 Stream realTimeRead() {
    return supa.from('notes').stream(primaryKey: ['id']).order('created_at', ascending: false);
  }

  Future<void> update(String id, String title, String content, String? imageUrl) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      await supa
          .from('notes')
          .update({
            'title': title,
            'content': content,
            'image_path': imageUrl ?? '',
            'updated_at': DateTime.now().toString(),
          })
          .eq('id', id).eq('uuid', user.id);
      await read();
      print('✏️ Note updated');
    } catch (e) {
      print('❌ Error updating note: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await supa.from('notes').delete().eq('id', id);
      await read();
      print('🗑️ Note deleted');
    } catch (e) {
      print('❌ Error deleting note: $e');
    }
  }

  Future<String> uploadImage(File file) async {
    try {
      String uuid = const Uuid().v4();
      String ext = file.path.split('.').last;
      final path = 'public/$uuid.$ext';

      await supa.storage.from('notes').upload(path, file);

      // Get and return the public URL
      final publicUrl = supa.storage.from('notes').getPublicUrl(path);
      print('✅ Image uploaded: $publicUrl');
      return path;
    } on StorageException catch (e) {
      print('❌ Storage error: ${e.message}');
      return '';
    } catch (e) {
      print('❌ Unexpected error: $e');
      return '';
    }
  }

  String getImageUrl(String imagePath) {
    return supa.storage.from('notes').getPublicUrl(imagePath);
  }
}
