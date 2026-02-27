import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

class NoteStorage extends ChangeNotifier {
  static const _kNotesKey = 'notes_json_v1';

  final List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);

  Future<void> loadNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString(_kNotesKey);
      if (str != null && str.isNotEmpty) {
        final list = Note.listFromJson(str);
        _notes.clear();
        _notes.addAll(list);
      }
      notifyListeners();
    } catch (e) {
      // ignore errors but keep empty list
      if (kDebugMode) print('Failed to load notes: $e');
    }
  }

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final str = Note.listToJson(_notes);
    await prefs.setString(_kNotesKey, str);
  }

  Future<void> addNote(Note note) async {
    _notes.insert(0, note);
    await saveNotes();
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      _notes[idx] = note;
      await saveNotes();
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await saveNotes();
    notifyListeners();
  }

  Note? getById(String id) {
    try {
      return _notes.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }
}
