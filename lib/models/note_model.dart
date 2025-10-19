import 'dart:typed_data';

class NoteModel {
  final String? id;
  final String title;
  final String content;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorite;
  final String type;
  final List<Uint8List>? images;
  final List<String>? imageNames;

  NoteModel({
    this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
    this.type = 'text',
    this.images,
    this.imageNames,
  });

  // Convert to Map for Hive storage
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isFavorite': isFavorite,
      'type': type,
      'images': images,
      'imageNames': imageNames,
    };
  }

  // Create from Map
  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      category: map['category'] ?? 'Personal',
      createdAt: map['createdAt'] is DateTime 
          ? map['createdAt'] 
          : DateTime.parse(map['createdAt'].toString()),
      updatedAt: map['updatedAt'] is DateTime 
          ? map['updatedAt'] 
          : DateTime.parse(map['updatedAt'].toString()),
      isFavorite: map['isFavorite'] ?? false,
      type: map['type'] ?? 'text',
      images: map['images'] != null ? List<Uint8List>.from(map['images']) : null,
      imageNames: map['imageNames'] != null ? List<String>.from(map['imageNames']) : null,
    );
  }

  // Create a copy with modified fields
  NoteModel copyWith({
    String? title,
    String? content,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFavorite,
    String? type,
    List<Uint8List>? images,
    List<String>? imageNames,
  }) {
    return NoteModel(
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
      type: type ?? this.type,
      images: images ?? this.images,
      imageNames: imageNames ?? this.imageNames,
    );
  }

  // Get word count
  int get wordCount {
    if (content.isEmpty) return 0;
    return content.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length;
  }

  // Get character count
  int get characterCount {
    return content.length;
  }

  // Get character count without spaces
  int get characterCountWithoutSpaces {
    return content.replaceAll(RegExp(r'\s+'), '').length;
  }

  // Check if note has images
  bool get hasImages {
    return images != null && images!.isNotEmpty;
  }

  // Get image count
  int get imageCount {
    return images?.length ?? 0;
  }
}


