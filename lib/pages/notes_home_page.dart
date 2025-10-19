import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../services/notes_service.dart';
import '../services/profile_service.dart';
import '../utils/fade_page_route.dart';
import 'settings_page.dart';
import '../l10n/app_localizations.dart';

// Conditional import for web-only package
import '../utils/image_picker_stub.dart'
    if (dart.library.js) '../utils/image_picker_web.dart';

enum LayoutStyle {
  grid,
  list,
  compact,
  masonry
}

// Helper function to determine if text is primarily Arabic
bool isArabicText(String text) {
  if (text.isEmpty) return false;
  
  // Count Arabic characters using Unicode ranges
  final arabicPattern = RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]');
  final arabicMatches = arabicPattern.allMatches(text);
  
  // If more than 30% of characters are Arabic, consider it Arabic text
  return arabicMatches.length / text.length > 0.3;
}

// Helper function to get the preferred Arabic font from settings
Future<String> getPreferredArabicFont() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('preferredArabicFont') ?? 'cairo'; // Default to Cairo
}

// Set the preferred Arabic font
Future<void> setPreferredArabicFont(String fontName) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('preferredArabicFont', fontName.toLowerCase());
}

// Cached font preference
String _cachedArabicFont = 'cairo';

// Helper to get appropriate text style based on content language
TextStyle getAppropriateTextStyle({
  required String text,
  required TextStyle defaultStyle,
}) {
  if (isArabicText(text)) {
    // Use the cached font preference
    switch (_cachedArabicFont) {
      case 'tajawal':
        return GoogleFonts.tajawal(
          textStyle: defaultStyle,
        );
      case 'almarai':
        return GoogleFonts.almarai(
          textStyle: defaultStyle,
        );
      case 'scheherazadeNew':
        return GoogleFonts.scheherazadeNew(
          textStyle: defaultStyle,
        );
      case 'cairo':
      default:
        return GoogleFonts.cairo(
          textStyle: defaultStyle,
        );
    }
  }
  // Return the default style for non-Arabic text
  return defaultStyle;
}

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
  late TextEditingController _customCategoryController;
  bool _isAddingCustomCategory = false;

  List<Map<String, dynamic>> _categories = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?['title'] ?? '');
    _contentController = TextEditingController(text: widget.note?['content'] ?? '');
    _selectedCategory = widget.note?['category'] ?? 'Personal';
    _customCategoryController = TextEditingController();

    if (widget.note != null && widget.note!['images'] != null) {
      _images.addAll(List<Uint8List>.from(widget.note!['images']));
      _imageNames.addAll(List<String>.from(widget.note!['imageNames'] ?? []));
    }
    
    // Initialize categories
    _initializeCategories();
    
    // Load custom categories if they exist
    _loadCustomCategories();
  }

  void _initializeCategories() {
    _categories = [
      {'name': 'Personal', 'icon': Icons.person_outline, 'color': const Color(0xFF6C63FF)},
      {'name': 'Work', 'icon': Icons.work_outline, 'color': const Color(0xFF4CAF50)},
      {'name': 'Ideas', 'icon': Icons.lightbulb_outline, 'color': const Color(0xFFFFC107)},
      {'name': 'Reminders', 'icon': Icons.alarm, 'color': const Color(0xFFFF5722)},
      {'name': 'Travel', 'icon': Icons.flight_outlined, 'color': const Color(0xFF03A9F4)},
      {'name': 'Shopping', 'icon': Icons.shopping_bag_outlined, 'color': const Color(0xFFE91E63)},
      {'name': 'Health', 'icon': Icons.favorite_border, 'color': const Color(0xFFFF4081)},
      {'name': 'Finance', 'icon': Icons.account_balance_wallet_outlined, 'color': const Color(0xFF009688)},
      {'name': 'Add New...', 'icon': Icons.add_circle_outline, 'color': const Color(0xFF6C63FF)},
    ];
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
      case 'Travel':
        return localizations.travel;
      case 'Shopping':
        return localizations.shopping;
      case 'Health':
        return localizations.health;
      case 'Finance':
        return localizations.finance;
      case 'Add New...':
        return localizations.addNew;
      default:
        return categoryName;
    }
  }
  
  void _loadCustomCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final customCategories = prefs.getStringList('customCategories');
    
    if (customCategories != null && customCategories.isNotEmpty) {
      setState(() {
        for (final categoryData in customCategories) {
          final parts = categoryData.split('|');
          if (parts.length >= 2) {
            final name = parts[0];
            final colorValue = int.tryParse(parts[1]) ?? 0xFF6C63FF;
            
            // Check if this category already exists
            if (!_categories.any((cat) => cat['name'] == name)) {
              _categories.insert(_categories.length - 1, {
                'name': name,
                'icon': Icons.label_outline,
                'color': Color(colorValue),
              });
            }
          }
        }
      });
    }
  }
  
  void _saveCustomCategory(String name, Color color) async {
    if (name.isEmpty) return;
    
    final prefs = await SharedPreferences.getInstance();
    final customCategories = prefs.getStringList('customCategories') ?? [];
    
    // Add the new category to the list
    customCategories.add('$name|${color.value}');
    await prefs.setStringList('customCategories', customCategories);
    
    setState(() {
      _categories.insert(_categories.length - 1, {
        'name': name,
        'icon': Icons.label_outline,
        'color': color,
      });
      _selectedCategory = name;
      _isAddingCustomCategory = false;
      _customCategoryController.clear();
    });
  }

  Future<void> _pickImage() async {
    try {
      Uint8List? result;
      
      if (kIsWeb) {
        // For web platform
        result = await ImagePickerWeb.getImageAsBytes();
      } else {
        // For mobile platforms
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(source: ImageSource.gallery);
        
        if (pickedFile != null) {
          result = await pickedFile.readAsBytes();
        }
      }
      
      if (result != null) {
        setState(() {
          _images.add(result!);
          _imageNames.add('image_${DateTime.now().millisecondsSinceEpoch}.jpg');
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
    
    // Show a custom animated notification instead of the simple SnackBar
    _showCustomSaveNotification(context);
  }

  void _showCustomSaveNotification(BuildContext context) {
    // Get the overlay context for showing the notification
    final overlay = Overlay.of(context);
    
    // Create an entry for the overlay - important to declare as non-nullable
    late final OverlayEntry entry;
    
    entry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 50,
        left: 0,
        right: 0,
        child: SafeArea(
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 400),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Opacity(
                    opacity: value,
                    child: child,
                  ),
                );
              },
              onEnd: () {
                // After showing fully, start the dismissal animation
                Future.delayed(const Duration(seconds: 2), () {
                  if (overlay.mounted) {
                    entry.remove();
                  }
                });
              },
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.85,
                  minWidth: 100,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF4A3B8A),  // Deep royal purple
                        Color(0xFF6C63FF),  // Original accent
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C63FF).withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Success icon
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_outline,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.noteSavedTitle,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              AppLocalizations.of(context)!.noteSavedMessage,
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    
    // Add the entry to the overlay
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(scrollbars: false),
      child: Scaffold(
        backgroundColor: const Color(0xFF1E1E2E),
        body: Stack(
          children: [
            // Add a gradient background container
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1E1E2E), // Deep space blue
                    Color(0xFF2B2B44), // Rich midnight
                    Color(0xFF252538), // Deep purple-blue
                  ],
                ),
              ),
            ),
            // Add subtle pattern overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF6C63FF).withOpacity(0.03), // Subtle accent
                    Colors.transparent,
                    const Color(0xFF2B2B44).withOpacity(0.1), // Subtle depth
                  ],
                ),
              ),
            ),
            Column(
              children: [
                // App bar with gradient
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF4A3B8A),  // Deep royal purple
                        Color(0xFF6C63FF),  // Original accent
                        Color(0xFF5B52D7),  // Rich indigo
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                widget.note == null ? AppLocalizations.of(context)!.newNote : AppLocalizations.of(context)!.editNote,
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
                    ),
                  ),
                ),
                // Content area
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title field with enhanced design
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF2C2C54),  // Deep purple-tinted dark
                                Color(0xFF252538),  // Deep dark blue
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                      Icons.title,
                                      color: Color(0xFF6C63FF),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    AppLocalizations.of(context)!.title,
                                    style: GoogleFonts.cairo(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF6C63FF),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _titleController,
                                style: getAppropriateTextStyle(
                                  text: _titleController.text,
                                  defaultStyle: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Enter Note Title',
                                  hintStyle: GoogleFonts.poppins(
                                    color: Colors.white60,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Enhanced Category selection
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF2C2C54),
                                Color(0xFF252538),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                      Icons.category,
                                      color: Color(0xFF6C63FF),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    AppLocalizations.of(context)!.category,
                                    style: GoogleFonts.cairo(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF6C63FF),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Show input field for custom category
                              if (_isAddingCustomCategory) ...[
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: TextField(
                                          controller: _customCategoryController,
                                          style: GoogleFonts.cairo(color: Colors.white),
                                          decoration: InputDecoration(
                                            hintText: AppLocalizations.of(context)!.enterNewCategory,
                                            hintStyle: GoogleFonts.cairo(color: Colors.white60),
                                            border: InputBorder.none,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    IconButton(
                                      icon: const Icon(Icons.check_circle, color: Colors.green),
                                      onPressed: () => _saveCustomCategory(
                                        _customCategoryController.text, 
                                        Color((Random().nextDouble() * 0xFFFFFF).toInt()).withOpacity(1.0)
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.cancel, color: Colors.red),
                                      onPressed: () => setState(() => _isAddingCustomCategory = false),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                              ],
                              // Category chips
                              Wrap(
                                spacing: 10,
                                runSpacing: 12,
                                children: _categories.map((category) {
                                  final name = category['name'];
                                  final icon = category['icon'];
                                  final color = category['color'];
                                  final isSelected = _selectedCategory == name;
                                  
                                  return InkWell(
                                    onTap: () {
                                      if (name == 'Add New...') {
                                        setState(() => _isAddingCustomCategory = true);
                                      } else {
                                        setState(() => _selectedCategory = name);
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      decoration: BoxDecoration(
                                        gradient: isSelected ? LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            color.withOpacity(0.8),
                                            color.withOpacity(0.6),
                                          ],
                                        ) : null,
                                        color: isSelected ? null : Colors.white.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: isSelected ? [
                                          BoxShadow(
                                            color: color.withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ] : null,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            icon,
                                            size: 18,
                                            color: isSelected ? Colors.white : color,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            _getCategoryDisplayName(name, context),
                                            style: GoogleFonts.cairo(
                                              color: isSelected ? Colors.white : Colors.white.withOpacity(0.9),
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Attached Images Section - MOVED ABOVE CONTENT
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF2C2C54),
                                Color(0xFF252538),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                    AppLocalizations.of(context)!.addImage,
                                    style: GoogleFonts.cairo(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF6C63FF),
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
                              if (_images.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                GridView.builder(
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
                                          child: InkWell(
                                            onTap: () => setState(() {
                                              _images.removeAt(index);
                                              _imageNames.removeAt(index);
                                            }),
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.delete,
                                                color: Colors.white,
                                                size: 14,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ] else ...[
                                const SizedBox(height: 16),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.1),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.image_outlined,
                                        size: 48,
                                        color: Colors.white.withOpacity(0.3),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No images attached',
                                        style: GoogleFonts.poppins(
                                          color: Colors.white.withOpacity(0.5),
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      TextButton.icon(
                                        onPressed: _pickImage,
                                        icon: const Icon(
                                          Icons.add_photo_alternate,
                                          color: Color(0xFF6C63FF),
                                        ),
                                        label: Text(
                                          'Add Image',
                                          style: GoogleFonts.poppins(
                                            color: const Color(0xFF6C63FF),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        style: TextButton.styleFrom(
                                          backgroundColor: const Color(0xFF6C63FF).withOpacity(0.1),
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Content field with enhanced design
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF2C2C54),
                                Color(0xFF1F1F3D),
                                Color(0xFF232338),
                              ],
                              stops: [0.0, 0.5, 1.0],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C63FF).withOpacity(0.1),
                                blurRadius: 20,
                                spreadRadius: -5,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6C63FF).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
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
                                  const SizedBox(width: 12),
                                  Text(
                                    AppLocalizations.of(context)!.noteContent,
                                    style: GoogleFonts.cairo(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF6C63FF),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _contentController,
                                maxLines: null,
                                style: getAppropriateTextStyle(
                                  text: _contentController.text,
                                  defaultStyle: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 16,
                                    height: 1.8,
                                  ),
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Start writing your note...',
                                  hintStyle: GoogleFonts.poppins(
                                    color: Colors.white60,
                                    fontSize: 16,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.all(0),
                                ),
                                minLines: 10,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    // Find the category in the list
    final categoryData = _categories.firstWhere(
      (cat) => cat['name'] == category,
      orElse: () => {'name': category, 'icon': Icons.label_outline, 'color': const Color(0xFF6C63FF)},
    );
    
    return categoryData['icon'];
  }
}

class NoteDetailsPage extends StatefulWidget {
  final Map<String, dynamic> note;

  const NoteDetailsPage({super.key, required this.note});

  @override
  State<NoteDetailsPage> createState() => _NoteDetailsPageState();
}

class _NoteDetailsPageState extends State<NoteDetailsPage> {
  late bool isFavorite;
  late Map<String, dynamic> currentNote;

  @override
  void initState() {
    super.initState();
    currentNote = Map<String, dynamic>.from(widget.note);
    isFavorite = currentNote['isFavorite'] ?? false;
  }

  void _toggleFavorite() async {
    await NotesService.toggleFavorite(currentNote);
    setState(() {
      isFavorite = !isFavorite;
      currentNote['isFavorite'] = isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box('notes').listenable(),
      builder: (context, box, _) {
        // Get the latest note data
        final updatedNote = NotesService.getNote(currentNote['createdAt'].toString());
        if (updatedNote != null) {
          currentNote = updatedNote;
        }

        return ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(scrollbars: false),
          child: Scaffold(
            extendBodyBehindAppBar: true,
            backgroundColor: const Color(0xFF1E1E2E), // Rich dark base color
            body: Stack(
              children: [
                // Add a gradient background container
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF1E1E2E), // Deep space blue
                        Color(0xFF2B2B44), // Rich midnight
                        Color(0xFF252538), // Deep purple-blue
                      ],
                    ),
                  ),
                ),
                // Add subtle pattern overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF6C63FF).withOpacity(0.03), // Subtle accent
                        Colors.transparent,
                        const Color(0xFF2B2B44).withOpacity(0.1), // Subtle depth
                      ],
                    ),
                  ),
                ),
                ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 30),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF4A3B8A),  // Deep royal purple
                                Color(0xFF6C63FF),  // Original accent
                                Color(0xFF5B52D7),  // Rich indigo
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
                          child: Column(  // Changed from Container to directly Column
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                                    onPressed: () => Navigator.push(
                                      context,
                                      FadePageRoute(page: NoteEditPage(note: widget.note)),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      isFavorite ? Icons.favorite : Icons.favorite_border,
                                      color: Colors.white,
                                    ),
                                    onPressed: _toggleFavorite,
                                  ),
                                  // Add delete button
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.white),
                                    onPressed: () => _deleteNote(context),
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
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _getCategoryIcon(currentNote['category'] ?? ''),
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      currentNote['category'] ?? 'Uncategorized',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Hero(
                                tag: 'note_title${currentNote['createdAt']}',
                                child: Text(
                                  currentNote['title'] ?? 'Untitled Note',
                                  style: getAppropriateTextStyle(
                                    text: currentNote['title'] ?? '',
                                    defaultStyle: GoogleFonts.poppins(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, size: 16, color: Colors.white70),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      DateFormat('MMMM d, yyyy • h:mm a').format(currentNote['createdAt']),
                                      style: GoogleFonts.poppins(color: Colors.white70),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (currentNote['images'] != null && 
                                    (currentNote['images'] as List).isNotEmpty) ...[
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 32),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Section Title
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
                                            Flexible(
                                              child: Text(
                                                'Attached Images',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF6C63FF),
                                                  letterSpacing: 0.5,
                                                ),
                                                overflow: TextOverflow.ellipsis,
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
                                                '${(currentNote['images'] as List).length}',
                                                style: GoogleFonts.poppins(
                                                  color: const Color(0xFF6C63FF),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        // Images Grid - Remove delete functionality
                                        Center(
                                          child: Container(
                                            constraints: const BoxConstraints(maxWidth: 800),
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(20),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.1),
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
                                                  crossAxisCount: (currentNote['images'] as List).length == 1 ? 1 : 2,
                                                  crossAxisSpacing: 12,
                                                  mainAxisSpacing: 12,
                                                  childAspectRatio: (currentNote['images'] as List).length == 1 ? 16/9 : 1,
                                                ),
                                                itemCount: (currentNote['images'] as List).length,
                                                itemBuilder: (context, index) {
                                                  return Hero(
                                                    tag: 'note_image_$index',
                                                    child: Material(
                                                      color: Colors.transparent,
                                                      child: InkWell(
                                                        onTap: () => Navigator.push(
                                                          context,
                                                          FadePageRoute(page: ImagePreviewPage(
                                                            imageData: currentNote['images'][index],
                                                            onDelete: null,
                                                          )),
                                                        ),
                                                        child: Container(
                                                          decoration: BoxDecoration(
                                                            borderRadius: BorderRadius.circular(12),
                                                            image: DecorationImage(
                                                              image: MemoryImage(currentNote['images'][index]),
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
                                    ),
                                  ),
                                ],
                                // Note Content with Original Description Design
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                                  decoration: BoxDecoration(
                                    // Replace the simple gradient with a more sophisticated one
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF2C2C54),  // Deep purple-tinted dark
                                        Color(0xFF1F1F3D),  // Rich dark blue
                                        Color(0xFF232338),  // Midnight blue
                                      ],
                                      stops: [0.0, 0.5, 1.0],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF6C63FF).withOpacity(0.1),
                                        blurRadius: 20,
                                        spreadRadius: -5,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Creative Note Content Header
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
                                            Flexible(
                                              child: Text(
                                                AppLocalizations.of(context)!.noteContent,
                                                style: GoogleFonts.cairo(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF6C63FF),
                                                  letterSpacing: 0.5,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Creative Content Display
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        child: Text(
                                          currentNote['content'] ?? '',
                                          style: getAppropriateTextStyle(
                                            text: currentNote['content'] ?? '',
                                            defaultStyle: GoogleFonts.poppins(
                                              fontSize: 16,
                                              height: 1.8,
                                              color: Colors.white,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          // No need for overflow handling as we want multiline text
                                          // but we'll add a reasonable limit for safety
                                          maxLines: 1000,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
      },
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Personal': return Icons.person_outline;
      case 'Work': return Icons.work_outline;
      case 'Ideas': return Icons.lightbulb_outline;
      case 'Reminders': return Icons.alarm;
      default: return Icons.folder_open;
    }
  }

  void _deleteNote(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C54),
        title: Text(
          'Delete Note',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.deleteConfirm,
          style: GoogleFonts.cairo(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
            child: Text(AppLocalizations.of(context)!.cancel, style: GoogleFonts.cairo()),
          ),
          TextButton(
            onPressed: () async {
              await NotesService.deleteNoteObject(currentNote);
              if (!mounted) return;
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to previous screen
              
              // Show custom delete notification
              _showCustomDeleteNotification(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade300),
            child: Text(AppLocalizations.of(context)!.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showCustomDeleteNotification(BuildContext context) {
    // Get the overlay context for showing the notification
    final overlay = Overlay.of(context);
    
    // Create an entry for the overlay
    late final OverlayEntry entry;
    
    entry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 50,
        left: 0,
        right: 0,
        child: SafeArea(
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 400),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Opacity(
                    opacity: value,
                    child: child,
                  ),
                );
              },
              onEnd: () {
                // After showing fully, start the dismissal animation
                Future.delayed(const Duration(seconds: 2), () {
                  if (overlay.mounted) {
                    entry.remove();
                  }
                });
              },
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.85,
                  minWidth: 100,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF8A3B3B),  // Deep red
                        Color(0xFFFF6363),  // Lighter red accent
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF6363).withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Delete icon
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Note Deleted',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Successfully removed from your collection',
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    
    // Add the entry to the overlay
    overlay.insert(entry);
  }
}

class ImagePreviewPage extends StatelessWidget {
  final Uint8List imageData;
  final Function? onDelete;
  
  const ImagePreviewPage({
    Key? key,
    required this.imageData,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(scrollbars: false),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.white),
                onPressed: () {
                  onDelete!();
                  Navigator.pop(context);
                },
              ),
          ],
        ),
        body: Center(
          child: InteractiveViewer(
            panEnabled: true,
            boundaryMargin: const EdgeInsets.all(20),
            minScale: 0.5,
            maxScale: 4,
            child: Hero(
              tag: 'note_image_preview',
              child: Image.memory(
                imageData,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  const NotesHomePage({super.key});

  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

// Custom clipper for the avatar - add outside the class
class AvatarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    // Create a circular path with a slight arc at the bottom
    path.addOval(Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2,
    ));
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return false;
  }
}

// Custom painter for diagonal lines - add outside the class
class DiagonalLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw several diagonal lines
    for (int i = 0; i < 10; i++) {
      final offset = i * 30.0;
      canvas.drawLine(
        Offset(offset, 0),
        Offset(offset + 100, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}

// Add this class after the DiagonalLinesPainter class
class AnimatedEditButton extends StatefulWidget {
  final VoidCallback onTap;
  
  const AnimatedEditButton({Key? key, required this.onTap}) : super(key: key);
  
  @override
  State<AnimatedEditButton> createState() => _AnimatedEditButtonState();
}

class _AnimatedEditButtonState extends State<AnimatedEditButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
    
    _rotateAnimation = Tween<double>(begin: 0, end: 0.1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _controller.forward(),
      onExit: (_) => _controller.reverse(),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Transform.rotate(
                angle: _rotateAnimation.value,
                child: Container(
                  margin: const EdgeInsets.only(left: 15),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.2 + (_controller.value * 0.2)),
                        const Color(0xFF6C63FF).withOpacity(0.2 + (_controller.value * 0.3)),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2 + (_controller.value * 0.3)),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    color: Colors.white.withOpacity(0.8 + (_controller.value * 0.2)),
                    size: 18,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotesHomePageState extends State<NotesHomePage> {
  late final Box notesBox;
  LayoutStyle _currentLayout = LayoutStyle.grid;
  final String _selectedCategory = 'All';
  bool _showOnlyFavorites = false;
  Uint8List? _profileImage;
  String _userName = 'Hadiş';
  List<Map<String, dynamic>> _filteredNotes = [];
  bool _isSearchActive = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    try {
      notesBox = Hive.box('notes');
    } catch (e) {
      print('Error initializing Hive box: $e');
      Future.delayed(Duration.zero, () async {
        try {
          await Hive.initFlutter();
          await Hive.openBox('notes');
          if (mounted) {
            setState(() {
              notesBox = Hive.box('notes');
            });
          }
        } catch (e) {
          print('Failed to recover from Hive error: $e');
        }
      });
    }
    
    _loadProfileData();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    final profileImage = await ProfileService.loadProfileImage();
    final userName = await ProfileService.loadUserName();
    
    if (mounted) {
      setState(() {
        _profileImage = profileImage;
        _userName = userName;
      });
    }
  }

  Future<void> _pickProfileImage() async {
    try {
      Uint8List? result;
      
      if (kIsWeb) {
        // For web platform
        result = await ImagePickerWeb.getImageAsBytes();
      } else {
        // For mobile platforms
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(source: ImageSource.gallery);
        
        if (pickedFile != null) {
          result = await pickedFile.readAsBytes();
        }
      }
      
      if (result != null) {
        // Save to persistent storage using the service first to ensure it's saved
        await ProfileService.saveProfileImage(result);
        
        // Update state after successful save
        if (mounted) {
          setState(() {
            _profileImage = result;
          });
        }
      }
    } catch (e) {
      print('Error picking image: $e');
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

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(scrollbars: false),
      child: Scaffold(
        backgroundColor: const Color(0xFF1E1E2E),
        body: ValueListenableBuilder(
          valueListenable: notesBox.listenable(),
          builder: (context, box, _) {
            final notes = NotesService.getNotes(
              category: _selectedCategory == 'All' ? null : _selectedCategory,
              favoritesOnly: _showOnlyFavorites,
            );
            
            // Initialize filtered notes with all notes if not already searching
            if (_filteredNotes.isEmpty && !_isSearchActive) {
              _filteredNotes = notes;
            }
            
            // Use filtered notes when searching, otherwise use all notes
            final displayNotes = _isSearchActive ? _filteredNotes : notes;
            
            return Column(
              children: [
                // Profile section
                _buildProfileSection(),
                
                // Search bar and layout selector
                _buildSearchBar(notes),
                
                // Notes list/grid
                Expanded(
                  child: displayNotes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.note_alt_outlined,
                                size: 80,
                                color: Colors.white.withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _isSearchActive ? AppLocalizations.of(context)!.noMatchesFound : AppLocalizations.of(context)!.noNotesFound,
                                style: GoogleFonts.cairo(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withOpacity(0.5),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _isSearchActive 
                                    ? AppLocalizations.of(context)!.tryDifferentSearch
                                    : AppLocalizations.of(context)!.tapPlusToCreate,
                                style: GoogleFonts.cairo(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                            ],
                          ),
                        )
                      : _buildNotesLayout(displayNotes),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFF6C63FF),
          onPressed: () {
            Navigator.push(
              context,
              FadePageRoute(page: const NoteEditPage()),
            );
          },
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
  
  // New compact search bar with layout button
  Widget _buildSearchBar(List<Map<String, dynamic>> notes) {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 16, top: 10),
      child: Row(
        children: [
          // Search field
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2C2C54),
                    Color(0xFF252538),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFF6C63FF).withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _searchController,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.searchNotes,
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF6C63FF),
                    size: 18,
                  ),
                  suffixIcon: _isSearchActive ? IconButton(
                    icon: Icon(
                      Icons.close,
                      color: Colors.white.withOpacity(0.7),
                      size: 16,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _isSearchActive = false;
                        _filteredNotes = NotesService.getNotes(
                          category: _selectedCategory == 'All' ? null : _selectedCategory,
                          favoritesOnly: _showOnlyFavorites,
                        );
                      });
                    },
                  ) : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onChanged: (value) {
                  setState(() {
                    if (value.trim().isEmpty) {
                      _isSearchActive = false;
                      _filteredNotes = NotesService.getNotes(
                        category: _selectedCategory == 'All' ? null : _selectedCategory,
                        favoritesOnly: _showOnlyFavorites,
                      );
                    } else {
                      _isSearchActive = true;
                      _filteredNotes = notes.where((note) {
                        final title = note['title']?.toString().toLowerCase() ?? '';
                        final content = note['content']?.toString().toLowerCase() ?? '';
                        final category = note['category']?.toString().toLowerCase() ?? '';
                        
                        return title.contains(value.toLowerCase()) || 
                               content.contains(value.toLowerCase()) ||
                               category.contains(value.toLowerCase());
                      }).toList();
                    }
                  });
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // Layout selector button
          _buildLayoutSelectorButton(),
          
          const SizedBox(width: 12),
          
          // Favorites filter toggle - Enhanced with animation
          _buildEnhancedFavoriteToggle(),
        ],
      ),
    );
  }
  
  // Enhanced favorite toggle button with animation
  Widget _buildEnhancedFavoriteToggle() {
    return TweenAnimationBuilder(
      tween: ColorTween(
        begin: const Color(0xFF2C2C54),
        end: _showOnlyFavorites ? const Color(0xFF6C63FF).withOpacity(0.2) : const Color(0xFF2C2C54),
      ),
      duration: const Duration(milliseconds: 300),
      builder: (context, color, child) {
        return Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: _showOnlyFavorites 
                  ? const Color(0xFF6C63FF).withOpacity(0.3) 
                  : const Color(0xFF6C63FF).withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _showOnlyFavorites 
                    ? const Color(0xFF6C63FF).withOpacity(0.2) 
                    : Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () {
                setState(() {
                  _showOnlyFavorites = !_showOnlyFavorites;
                });
              },
              splashColor: _showOnlyFavorites
                  ? const Color(0xFF6C63FF).withOpacity(0.1)
                  : const Color(0xFF6C63FF).withOpacity(0.1),
              highlightColor: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                    );
                  },
                  child: Icon(
                    _showOnlyFavorites
                        ? Icons.favorite
                        : Icons.favorite_border,
                    key: ValueKey<bool>(_showOnlyFavorites),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  // Layout selector button that opens a beautiful popup
  Widget _buildLayoutSelectorButton() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C54),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF6C63FF).withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: _showLayoutOptionsDialog,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(
              _getLayoutIcon(_currentLayout),
              color: const Color(0xFF6C63FF),
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
  
  // Show beautiful layout selection dialog
  void _showLayoutOptionsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 40),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2C2C54),
                  Color(0xFF3B3B6B),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(
                color: const Color(0xFF6C63FF).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.only(bottom: 16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.white.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.dashboard_customize,
                          color: Color(0xFF6C63FF),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        AppLocalizations.of(context)!.chooseLayout,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Layout options
                _buildLayoutOptionItem(
                  icon: Icons.grid_view_rounded,
                  title: AppLocalizations.of(context)!.gridView,
                  description: AppLocalizations.of(context)!.cardBasedGrid,
                  layout: LayoutStyle.grid,
                ),
                const SizedBox(height: 14),
                _buildLayoutOptionItem(
                  icon: Icons.view_agenda_rounded,
                  title: AppLocalizations.of(context)!.listView,
                  description: AppLocalizations.of(context)!.fullWidthList,
                  layout: LayoutStyle.list,
                ),
                const SizedBox(height: 14),
                _buildLayoutOptionItem(
                  icon: Icons.view_compact_rounded,
                  title: AppLocalizations.of(context)!.compactView,
                  description: AppLocalizations.of(context)!.spaceEfficient,
                  layout: LayoutStyle.compact,
                ),
                const SizedBox(height: 14),
                _buildLayoutOptionItem(
                  icon: Icons.view_module_rounded,
                  title: AppLocalizations.of(context)!.masonryView,
                  description: AppLocalizations.of(context)!.dynamicTile,
                  layout: LayoutStyle.masonry,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  // Individual layout option item in the dialog
  Widget _buildLayoutOptionItem({
    required IconData icon,
    required String title,
    required String description,
    required LayoutStyle layout,
  }) {
    final isSelected = _currentLayout == layout;
    const color = Color(0xFF6C63FF);
    
    return InkWell(
      onTap: () {
        setState(() {
          _currentLayout = layout;
        });
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color.withOpacity(0.3) : Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? color.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? color : Colors.white70,
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? color : Colors.white,
                    ),
                  ),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: color,
                  size: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  // Get the icon for the current layout
  IconData _getLayoutIcon(LayoutStyle layout) {
    switch (layout) {
      case LayoutStyle.grid:
        return Icons.grid_view_rounded;
      case LayoutStyle.list:
        return Icons.view_agenda_rounded;
      case LayoutStyle.compact:
        return Icons.view_compact_rounded;
      case LayoutStyle.masonry:
        return Icons.dashboard_rounded;
    }
  }
  
  Widget _buildNotesLayout(List<Map<String, dynamic>> notes) {
    switch (_currentLayout) {
      case LayoutStyle.grid:
        return _buildGridView(notes);
      case LayoutStyle.list:
        return _buildListView(notes);
      case LayoutStyle.compact:
        return _buildCompactView(notes);
      case LayoutStyle.masonry:
        return _buildMasonryView(notes);
    }
  }

  Widget _buildGridView(List<Map<String, dynamic>> notes) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          final hasImages = note['images'] != null && (note['images'] as List).isNotEmpty;
          final bool isFavorite = note['isFavorite'] ?? false;
          
          return InkWell(
            onTap: () => Navigator.push(
              context,
              FadePageRoute(page: NoteDetailsPage(note: note)),
            ),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2C2C54),
                    Color(0xFF252538),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getCategoryIcon(note['category'] ?? ''),
                              size: 12,
                              color: const Color(0xFF6C63FF),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              note['category'] ?? 'Uncategorized',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: const Color(0xFF6C63FF),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          await NotesService.toggleFavorite(note);
                          setState(() {}); // Refresh the UI
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (hasImages) ...[
                    const SizedBox(height: 12),
                    Container(
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: MemoryImage(note['images'][0]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    note['title'] ?? 'Untitled Note',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: getAppropriateTextStyle(
                      text: note['title'] ?? '',
                      defaultStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      note['content'] ?? '',
                      maxLines: hasImages ? 2 : 4,
                      overflow: TextOverflow.ellipsis,
                      style: getAppropriateTextStyle(
                        text: note['content'] ?? '',
                        defaultStyle: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  
                  // Footer with date
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: Colors.white.withOpacity(0.5),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          DateFormat('MMM d').format(note['createdAt']),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.5),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListView(List<Map<String, dynamic>> notes) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        final hasImages = note['images'] != null && (note['images'] as List).isNotEmpty;
        final bool isFavorite = note['isFavorite'] ?? false;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF2C2C54),
                Color(0xFF252538),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.push(
                context,
                FadePageRoute(page: NoteDetailsPage(note: note)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left section with category and optional image
                    if (hasImages)
                      Container(
                        width: 100,
                        height: 100,
                        margin: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: MemoryImage(note['images'][0]),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    
                    // Content section
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category and favorite
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6C63FF).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _getCategoryIcon(note['category'] ?? ''),
                                      size: 12,
                                      color: const Color(0xFF6C63FF),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      note['category'] ?? 'Uncategorized',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: const Color(0xFF6C63FF),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              InkWell(
                                onTap: () async {
                                  await NotesService.toggleFavorite(note);
                                  setState(() {}); // Refresh the UI
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    isFavorite ? Icons.favorite : Icons.favorite_border,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Title
                          Text(
                            note['title'] ?? 'Untitled Note',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: getAppropriateTextStyle(
                              text: note['title'] ?? '',
                              defaultStyle: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 12),
                          
                          // Content preview
                          Text(
                            note['content'] ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: getAppropriateTextStyle(
                              text: note['content'] ?? '',
                              defaultStyle: GoogleFonts.poppins(
                                fontSize: 15,
                                color: Colors.white70,
                                height: 1.6,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Date
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 14,
                                color: Colors.white.withOpacity(0.5),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  DateFormat('MMM d').format(note['createdAt']),
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildCompactView(List<Map<String, dynamic>> notes) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        final bool isFavorite = note['isFavorite'] ?? false;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C54),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF6C63FF).withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.push(
                context,
                FadePageRoute(page: NoteDetailsPage(note: note)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    // Category icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getCategoryIcon(note['category'] ?? ''),
                        size: 16,
                        color: const Color(0xFF6C63FF),
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Title and date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            note['title'] ?? 'Untitled Note',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: getAppropriateTextStyle(
                              text: note['title'] ?? '',
                              defaultStyle: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMM d, yyyy').format(note['createdAt']),
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Favorite icon
                    IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        size: 20,
                        color: Colors.white,
                      ),
                      onPressed: () async {
                        await NotesService.toggleFavorite(note);
                        setState(() {}); // Refresh the UI
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildMasonryView(List<Map<String, dynamic>> notes) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: MasonryGridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          final hasImages = note['images'] != null && (note['images'] as List).isNotEmpty;
          final bool isFavorite = note['isFavorite'] ?? false;
          // Vary the height based on content and images
          final contentLength = note['content']?.toString().length ?? 0;
          
          return InkWell(
            onTap: () => Navigator.push(
              context,
              FadePageRoute(page: NoteDetailsPage(note: note)),
            ),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2C2C54),
                    Color(0xFF252538),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getCategoryIcon(note['category'] ?? ''),
                              size: 12,
                              color: const Color(0xFF6C63FF),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              note['category'] ?? 'Uncategorized',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: const Color(0xFF6C63FF),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          await NotesService.toggleFavorite(note);
                          setState(() {}); // Refresh the UI
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (hasImages) ...[
                    const SizedBox(height: 12),
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: MemoryImage(note['images'][0]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    note['title'] ?? 'Untitled Note',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: getAppropriateTextStyle(
                      text: note['title'] ?? '',
                      defaultStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    note['content'] ?? '',
                    maxLines: contentLength > 100 ? 8 : 4,
                    overflow: TextOverflow.ellipsis,
                    style: getAppropriateTextStyle(
                      text: note['content'] ?? '',
                      defaultStyle: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Footer with date
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: Colors.white.withOpacity(0.5),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          DateFormat('MMM d').format(note['createdAt']),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.5),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4A3B8A),  // Deep royal purple
            Color(0xFF6C63FF),  // Original accent
            Color(0xFF5B52D7),  // Rich indigo
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: Column(
        children: [
          // Creative layout with avatar and user info side by side
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Enhanced profile avatar with pulsating animation - camera icon removed
              PulsatingProfileImage(
                profileImage: _profileImage,
                onTap: _pickProfileImage,
              ),
              const SizedBox(width: 12),
              // User welcome content with creative elements
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Enhanced creative welcome message with better font styling
                    ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return const LinearGradient(
                          colors: [
                            Colors.white, 
                            Color(0xFFD4CBFF),
                            Colors.white,
                          ],
                          stops: [0.0, 0.5, 1.0],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds);
                      },
                      child: Text(
                        AppLocalizations.of(context)!.welcomeBack,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          shadows: [
                            Shadow(
                              offset: const Offset(0, 1),
                              blurRadius: 2,
                              color: Colors.black.withOpacity(0.3),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    // Username with gradient effect - now clickable, but pencil icon removed
                    GestureDetector(
                      onTap: _showEnhancedNameDialog,
                      child: Container(
                        margin: const EdgeInsets.only(top: 5, bottom: 5),
                        child: Row(
                          children: [
                            // Username with gradient text
                            Expanded(
                              child: ShaderMask(
                                shaderCallback: (Rect bounds) {
                                  return const LinearGradient(
                                    colors: [Colors.white, Color(0xFFD4CBFF)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds);
                                },
                                child: Text(
                                  _userName,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                            // Pencil icon removed
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Status indicator with sparkle
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.greenAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppLocalizations.of(context)!.readyToCapture,
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Settings button
              IconButton(
                icon: const Icon(
                  Icons.settings_outlined,
                  color: Colors.white,
                  size: 26,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // Enhanced name dialog with beautiful design
  void _showEnhancedNameDialog() {
    final TextEditingController nameController = TextEditingController(text: _userName);
    bool isNameEmpty = false;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF2C2C54),
                      Color(0xFF3B3B6B),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(
                    color: const Color(0xFF6C63FF).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Dialog header
                    Container(
                      padding: const EdgeInsets.only(bottom: 15),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.white.withOpacity(0.1),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6C63FF).withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Color(0xFF6C63FF),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Change Your Name',
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Name input field
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isNameEmpty 
                              ? Colors.red.withOpacity(0.5) 
                              : Colors.white.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      child: TextField(
                        controller: nameController,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Enter your name',
                          hintStyle: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.3),
                          ),
                          errorText: isNameEmpty ? 'Name cannot be empty' : null,
                          errorStyle: GoogleFonts.poppins(
                            color: Colors.red.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                        onChanged: (value) {
                          if (isNameEmpty && value.trim().isNotEmpty) {
                            setState(() => isNameEmpty = false);
                          }
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 25),
                    
                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Cancel button
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white.withOpacity(0.6),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          child: Text(
                            AppLocalizations.of(context)!.cancel,
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 10),
                        
                        // Save button
                        ElevatedButton(
                          onPressed: () {
                            final newName = nameController.text.trim();
                            if (newName.isEmpty) {
                              setState(() => isNameEmpty = true);
                              return;
                            }
                            
                            _updateUserName(newName);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context)!.save,
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  
  Future<void> _updateUserName(String newName) async {
    // Save to persistent storage using the service first
    await ProfileService.saveUserName(newName);
    
    // Update state after successful save
    if (mounted) {
      setState(() {
        _userName = newName;
      });
    }
  }

  // Delete this old method as we're now using _showEnhancedNameDialog
  void _showEditNameDialog() {
    final TextEditingController nameController = TextEditingController(text: _userName);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C54),
        title: Text(
          'Edit Your Name',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: nameController,
          style: GoogleFonts.poppins(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter your name',
            hintStyle: GoogleFonts.poppins(color: Colors.white70),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF6C63FF)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
            child: Text(AppLocalizations.of(context)!.cancel, style: GoogleFonts.cairo()),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                _updateUserName(nameController.text.trim());
              }
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: const Color(0xFF6C63FF)),
            child: Text(AppLocalizations.of(context)!.save, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Personal': return Icons.person_outline;
      case 'Work': return Icons.work_outline;
      case 'Ideas': return Icons.lightbulb_outline;
      case 'Reminders': return Icons.alarm;
      default: return Icons.folder_open;
    }
  }
}

// Create a new class for the animated profile image
class PulsatingProfileImage extends StatefulWidget {
  final Uint8List? profileImage;
  final VoidCallback onTap;

  const PulsatingProfileImage({
    Key? key,
    required this.profileImage,
    required this.onTap,
  }) : super(key: key);

  @override
  State<PulsatingProfileImage> createState() => _PulsatingProfileImageState();
}

class _PulsatingProfileImageState extends State<PulsatingProfileImage> 
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: 110, // Larger size
              height: 110, // Larger size
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 3,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.2),
                    Colors.white.withOpacity(0.1),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(3.0),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF6C63FF).withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: ClipPath(
                    clipper: AvatarClipper(),
                    child: widget.profileImage != null
                      ? Image.memory(
                          widget.profileImage!,
                          fit: BoxFit.cover,
                          width: 104,
                          height: 104,
                        )
                      : Container(
                          width: 104,
                          height: 104,
                          color: const Color(0xFF2C2C54),
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}