import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker_web/image_picker_web.dart';
import 'dart:typed_data';
import '../services/notes_service.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../services/locale_service.dart';

class NoteEditPage extends StatefulWidget {
  final Map<String, dynamic>? note;
  
  const NoteEditPage({super.key, this.note});
  
  @override
  State<NoteEditPage> createState() => _NoteEditPageState();
}

class _NoteEditPageState extends State<NoteEditPage> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late String _selectedCategory;
  final List<Uint8List> _images = [];
  final List<String> _imageNames = [];
  bool _showImageGrid = true;

  final List<String> _categories = ['Personal', 'Work', 'Ideas', 'Reminders'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?['title'] ?? '');
    _contentController = TextEditingController(text: widget.note?['content'] ?? '');
    _selectedCategory = widget.note?['category'] ?? 'Personal';

    if (widget.note != null && widget.note!['images'] != null) {
      _images.addAll(List<Uint8List>.from(widget.note!['images']));
      _imageNames.addAll(List<String>.from(widget.note!['imageNames'] ?? []));
    }
  }

  String _getCategoryDisplayName(String categoryName, BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    switch (categoryName) {
      case 'Personal':
        return localizations.personal;
      case 'Work':
        return localizations.work;
      case 'Ideas':
        return localizations.ideas;
      case 'Reminders':
        return localizations.reminders;
      default:
        return categoryName;
    }
  }

  Future<void> _pickImage() async {
    try {
      final result = await ImagePickerWeb.getImageAsBytes();
      if (result != null) {
        setState(() {
          _images.add(result);
          _imageNames.add('image_${DateTime.now().millisecondsSinceEpoch}.jpg');
          _showImageGrid = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.couldNotLoadImage, style: GoogleFonts.cairo()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveNote() async {
    final note = {
      'title': _titleController.text,
      'content': _contentController.text,
      'category': _selectedCategory,
      'createdAt': widget.note?['createdAt'] ?? DateTime.now(),
      'updatedAt': DateTime.now(),
      'isFavorite': widget.note?['isFavorite'] ?? false,
      'type': 'text',
      'images': _images,
      'imageNames': _imageNames,
    };

    await NotesService.saveNote(note);
    if (!mounted) return;

    Navigator.pop(context);
    
    final localizations = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizations.noteSaved, style: GoogleFonts.cairo()),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final localeService = Provider.of<LocaleService>(context);
    final isArabic = localeService.locale.languageCode == 'ar';
    
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF1E1E2E),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF4A3B8A),
                    Color(0xFF6C63FF),
                    Color(0xFF5B52D7),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4A3B8A).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.2),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
                                  color: Colors.white,
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                widget.note == null ? localizations.newNote : localizations.editNote,
                                style: GoogleFonts.cairo(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        IconButton(
                          icon: const Icon(Icons.save_rounded, color: Colors.white),
                          onPressed: _saveNote,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedCategory,
                          dropdownColor: const Color(0xFF2C2C54),
                          style: GoogleFonts.cairo(color: Colors.white),
                          icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                          items: _categories.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getCategoryIcon(value),
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(_getCategoryDisplayName(value, context)),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedCategory = value!),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _titleController,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      hintText: localizations.noteTitle,
                      hintStyle: GoogleFonts.cairo(
                        color: Colors.white70,
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_images.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6C63FF).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.photo_library_outlined,
                                      color: Color(0xFF6C63FF),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    localizations.attachedImages,
                                    style: GoogleFonts.cairo(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6C63FF).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${_images.length}',
                                      style: GoogleFonts.poppins(
                                        color: const Color(0xFF6C63FF),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: Icon(
                                  _showImageGrid ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                  color: Colors.grey[400],
                                ),
                                onPressed: () => setState(() => _showImageGrid = !_showImageGrid),
                              ),
                            ],
                          ),
                          if (_showImageGrid) ...[
                            const SizedBox(height: 16),
                            Center(
                              child: Container(
                                constraints: const BoxConstraints(maxWidth: 800),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: GridView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(2),
                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: _images.length == 1 ? 1 : 2,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: _images.length == 1 ? 16/9 : 1,
                                    ),
                                    itemCount: _images.length,
                                    itemBuilder: (context, index) {
                                      return Stack(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(12),
                                              image: DecorationImage(
                                                image: MemoryImage(_images[index]),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.black.withOpacity(0.5),
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: IconButton(
                                                icon: const Icon(Icons.close, color: Colors.white, size: 20),
                                                onPressed: () {
                                                  setState(() {
                                                    _images.removeAt(index);
                                                    _imageNames.removeAt(index);
                                                  });
                                                },
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF6C63FF).withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.description_outlined,
                            size: 20,
                            color: Color(0xFF6C63FF),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          localizations.noteContent,
                          style: GoogleFonts.cairo(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6C63FF),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextFormField(
                      controller: _contentController,
                      maxLines: null,
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        height: 1.8,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                      decoration: InputDecoration(
                        hintText: localizations.startWriting,
                        hintStyle: GoogleFonts.cairo(
                          color: Colors.white70,
                          fontSize: 16,
                          height: 1.8,
                          letterSpacing: 0.3,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C54),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.image, color: Color(0xFF6C63FF)),
                    onPressed: _pickImage,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '${_images.length} ${localizations.imagesAttached}',
                  style: GoogleFonts.cairo(
                    color: Colors.white70,
                    fontSize: 14,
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

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Personal':
        return Icons.person_outline;
      case 'Work':
        return Icons.work_outline;
      case 'Ideas':
        return Icons.lightbulb_outline;
      case 'Reminders':
        return Icons.alarm;
      default:
        return Icons.folder_open;
    }
  }
} 