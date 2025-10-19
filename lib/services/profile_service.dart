import 'dart:typed_data';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileService {
  static const String _profileImageKey = 'profile_image';
  static const String _userNameKey = 'user_name';
  static const String _defaultUserName = 'Hadiş';

  // Load profile image with error handling
  static Future<Uint8List?> loadProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final imageStr = prefs.getString(_profileImageKey);
      
      if (imageStr != null) {
        try {
          return base64Decode(imageStr);
        } catch (e) {
          print('Error decoding profile image: $e');
          // Delete corrupted data
          await prefs.remove(_profileImageKey);
        }
      }
      return null;
    } catch (e) {
      print('Error loading profile image from storage: $e');
      return null;
    }
  }

  // Save profile image with error handling
  static Future<bool> saveProfileImage(Uint8List imageData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedImage = base64Encode(imageData);
      return await prefs.setString(_profileImageKey, encodedImage);
    } catch (e) {
      print('Error saving profile image to storage: $e');
      return false;
    }
  }

  // Load username with error handling
  static Future<String> loadUserName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_userNameKey) ?? _defaultUserName;
    } catch (e) {
      print('Error loading user name from storage: $e');
      return _defaultUserName;
    }
  }

  // Save username with error handling
  static Future<bool> saveUserName(String name) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(_userNameKey, name);
    } catch (e) {
      print('Error saving user name to storage: $e');
      return false;
    }
  }
} 