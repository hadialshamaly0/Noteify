import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoryFilterDropdown extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final Function(String?) onChanged;

  const CategoryFilterDropdown({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: selectedCategory,
        dropdownColor: const Color(0xFF2C2C54),
        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 16,
        ),
        items: categories.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Row(
              children: [
                Icon(
                  _getCategoryIcon(value),
                  color: Colors.white70,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(value),
              ],
            ),
          );
        }).toList(),
        onChanged: onChanged,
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