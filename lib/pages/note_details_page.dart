import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/notes_service.dart' as service;
import '../utils/fade_page_route.dart' as route;
import 'note_edit_page.dart' as edit;
import 'image_preview_page.dart' as preview;
import 'dart:typed_data';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../services/locale_service.dart';

class NoteDetailsPage extends StatefulWidget {
  final Map<String, dynamic> note;

  const NoteDetailsPage({super.key, required this.note});

  @override
  State<NoteDetailsPage> createState() => _NoteDetailsPageState();
}

class _NoteDetailsPageState extends State<NoteDetailsPage> {
  bool _showImageGrid = true;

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
      case 'Travel':
        return localizations.travel;
      case 'Shopping':
        return localizations.shopping;
      case 'Health':
        return localizations.health;
      case 'Finance':
        return localizations.finance;
      default:
        return categoryName;
    }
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
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF4A3B8A),
                    Color(0xFF6C63FF),
                    Color(0xFF5B52D7),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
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
                            localizations.noteDetails,
                            style: GoogleFonts.cairo(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    Row(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFFFF).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () async {
                                await service.NotesService.toggleFavorite(widget.note);
                                setState(() {
                                  widget.note['isFavorite'] = !widget.note['isFavorite'];
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  transitionBuilder: (child, animation) {
                                    return ScaleTransition(scale: animation, child: child);
                                  },
                                  child: widget.note['isFavorite'] == true
                                      ? const Icon(
                                          Icons.favorite_rounded,
                                          key: ValueKey('fav'),
                                          color: Colors.red,
                                          size: 24,
                                        )
                                      : const Icon(
                                          Icons.favorite_border_rounded,
                                          key: ValueKey('not-fav'),
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFFFF).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => Navigator.push(
                                context,
                                route.FadePageRoute(
                                  page: edit.NoteEditPage(note: widget.note),
                                ),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Icon(
                                  Icons.edit_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFFFF).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _showDeleteDialog(context),
                              child: const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Icon(
                                  Icons.delete_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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
                  Hero(
                    tag: 'note_title${widget.note['createdAt']}',
                    child:                       Material(
                        color: Colors.transparent,
                        child: Text(
                          widget.note['title'] ?? localizations.untitledNote,
                          style: GoogleFonts.cairo(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getCategoryIcon(widget.note['category'] ?? 'Personal'),
                          color: Colors.white70,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getCategoryDisplayName(widget.note['category'] ?? 'Personal', context),
                          style: GoogleFonts.cairo(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (widget.note['images'] != null &&
                      (widget.note['images'] as List).isNotEmpty)
                    _buildImageSection(),
                  const SizedBox(height: 24),
                  Text(
                    widget.note['content'] ?? '',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      height: 1.8,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    final localizations = AppLocalizations.of(context)!;
    final images = widget.note['images'] as List;
    return Column(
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
                    '${images.length}',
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
                    crossAxisCount: images.length == 1 ? 1 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: images.length == 1 ? 16/9 : 1,
                  ),
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return Hero(
                      tag: 'note_image_$index',
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            route.FadePageRoute(
                              page: preview.ImagePreviewPage(
                                imageData: images[index] as Uint8List,
                                onDelete: () {
                                  setState(() {
                                    images.removeAt(index);
                                    (widget.note['imageNames'] as List).removeAt(index);
                                  });
                                  service.NotesService.saveNote(widget.note);
                                },
                              ),
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              image: DecorationImage(
                                image: MemoryImage(images[index] as Uint8List),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ],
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
  
  void _showDeleteDialog(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 8,
        title: Text(
          localizations.deleteNote,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          localizations.deleteConfirm,
          style: GoogleFonts.cairo(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
            child: Text(
              localizations.cancel, 
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextButton.icon(
              icon: const Icon(Icons.delete_rounded, color: Colors.red),
              label: Text(
                localizations.delete, 
                style: GoogleFonts.cairo(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              onPressed: () async {
                await service.NotesService.deleteNoteObject(widget.note);
                if (!context.mounted) return;
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Return to previous screen
              },
            ),
          ),
        ],
      ),
    );
  }
} 