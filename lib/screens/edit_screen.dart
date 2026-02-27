import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../services/note_storage.dart';

class EditScreen extends StatefulWidget {
  static const routeName = '/edit';
  final Note? note;

  const EditScreen({super.key, this.note});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final storage = Provider.of<NoteStorage>(context, listen: false);
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();

    if (widget.note == null) {
      // New note
      if (title.isEmpty && content.isEmpty) return true; // don't save empty
      final note = Note(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        content: content,
        updatedAt: DateTime.now(),
      );
      await storage.addNote(note);
    } else {
      // Update existing
      if (title.isEmpty && content.isEmpty) {
        // If both empty, delete it
        await storage.deleteNote(widget.note!.id);
      } else {
        final updated = Note(
          id: widget.note!.id,
          title: title,
          content: content,
          updatedAt: DateTime.now(),
        );
        await storage.updateNote(updated);
      }
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    // Using WillPopScope for compatibility; PopScope API varies across SDKs.
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black87),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Column(
              children: [
                TextField(
                  controller: _titleCtrl,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration.collapsed(
                    hintText: 'Tiêu đề',
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: TextField(
                    controller: _contentCtrl,
                    decoration: const InputDecoration.collapsed(
                      hintText: 'Nội dung...',
                    ),
                    maxLines: null,
                    expands: true,
                    keyboardType: TextInputType.multiline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
