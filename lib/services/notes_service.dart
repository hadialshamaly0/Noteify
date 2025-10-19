import 'package:hive_flutter/hive_flutter.dart';

class NotesService {
  static final Box _notesBox = Hive.box('notes');

  static List<Map<String, dynamic>> get notes {
    final List<Map<String, dynamic>> notes = [];
    for (var key in _notesBox.keys) {
      final note = Map<String, dynamic>.from(_notesBox.get(key));
      notes.add(note);
    }
    // Sort notes by createdAt in descending order (newest first)
    notes.sort((a, b) => b['createdAt'].compareTo(a['createdAt']));
    return notes;
  }

  // Get a single note by createdAt time
  static Map<String, dynamic>? getNote(String createdAt) {
    final data = _notesBox.get(createdAt);
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  // Get notes with optional filtering by category and favorites
  static List<Map<String, dynamic>> getNotes({String? category, bool favoritesOnly = false}) {
    final allNotes = notes;
    
    return allNotes.where((note) {
      // Filter by category if specified
      final categoryMatch = category == null || note['category'] == category;
      
      // Filter by favorites if required
      final favoriteMatch = !favoritesOnly || (note['isFavorite'] == true);
      
      return categoryMatch && favoriteMatch;
    }).toList()
      ..sort((a, b) => b['createdAt'].compareTo(a['createdAt'])); // Sort by createdAt in descending order
  }

  static Future<void> saveNote(Map<String, dynamic> note) async {
    final createdAt = note['createdAt'].toString();
    await _notesBox.put(createdAt, note);
  }

  static Future<void> deleteNote(String createdAt) async {
    await _notesBox.delete(createdAt);
  }

  // Delete note by providing the note object instead of just the key
  static Future<void> deleteNoteObject(Map<String, dynamic> note) async {
    final createdAt = note['createdAt'].toString();
    await _notesBox.delete(createdAt);
  }

  // Toggle favorite by key
  static Future<void> toggleFavoriteByKey(String createdAt) async {
    final note = Map<String, dynamic>.from(_notesBox.get(createdAt));
    note['isFavorite'] = !(note['isFavorite'] ?? false);
    await _notesBox.put(createdAt, note);
  }
  
  // Toggle favorite with a note object
  static Future<void> toggleFavorite(Map<String, dynamic> note) async {
    final createdAt = note['createdAt'].toString();
    note['isFavorite'] = !(note['isFavorite'] ?? false);
    await _notesBox.put(createdAt, note);
  }
}

class Note {
  final String id;
  final String title;
  final String content;

  Note({
    required this.id,
    required this.title,
    required this.content,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      content: json['content'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
    };
  }
}
