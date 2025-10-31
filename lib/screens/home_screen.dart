import 'package:flutter/material.dart';
import 'package:note_app/screens/auth_screen.dart';
import 'package:note_app/screens/create_screen.dart';
import 'package:note_app/services/auth.dart';
import 'package:note_app/utils/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/notes.dart';
import 'edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> notes = [];

  loadNotes() async {
    notes = await DataNotes().read();
    setState(() {});
  }

  @override
  void initState() {
    loadNotes();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        title: Text('Notes'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: IconButton(
              onPressed: () async {
                try {
                  await AuthSupa().logout(context);
                } on Exception catch (e) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              icon: Icon(Icons.logout, color: Colors.white),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          print(notes);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreateScreen()),
          );
        },
        child: Icon(Icons.add , color: Colors.white, size: 30,),
      ),
      body: RefreshIndicator(
        onRefresh: () => loadNotes(),
        child: StreamBuilder(
          stream: DataNotes().realTimeRead(),
          builder: (context, asyncSnapshot) {
            if (asyncSnapshot.hasData) {
              notes = asyncSnapshot.data!;
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final note = notes[index];
                return ListTile(
                  leading: note['image_path'] !=null ? CircleAvatar(
                    backgroundImage: NetworkImage(
                      DataNotes().getImageUrl(note['image_path']),
                    ),
                  ) : CircleAvatar(
                    child: Icon(Icons.note, color: Colors.white),
                  ),
                  title: Text(note['title'],overflow: TextOverflow.ellipsis,),
                  subtitle: Text(note['content'],overflow: TextOverflow.ellipsis,),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => CreateScreen(note: note)),
                          );
                          if (result == true) {
                            await loadNotes(); // refresh notes after returning
                          }
                        },
                      ),
            
                      IconButton(onPressed: () async {
                        await DataNotes().delete(note['id']);
                      }, icon: Icon(Icons.delete))
                    ],
                  ),
                  tileColor: primary,shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)
                ),
                );
              },
              separatorBuilder: (context, index) {
                return SizedBox(height: 8);
              },
              itemCount: notes.length,
            );
          }
        ),
      ),
    );
  }
}
