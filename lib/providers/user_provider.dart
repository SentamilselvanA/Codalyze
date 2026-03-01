import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class UserProvider with ChangeNotifier {
  late Box _box;
  String? _profileImagePath;
  String _username = 'Sentamil Selvan';
  String _email = 'sentamil@example.com';
  String? _leetcodeUsername;

  String? get profileImagePath => _profileImagePath;
  String get username => _username;
  String get email => _email;
  String? get leetcodeUsername => _leetcodeUsername;

  Future<void> init() async {
    _box = await Hive.openBox('user_settings');
    _profileImagePath = _box.get('profile_image_path');
    _username = _box.get('username', defaultValue: 'Sentamil Selvan');
    _email = _box.get('email', defaultValue: 'sentamil@example.com');
    _leetcodeUsername = _box.get('leetcode_username');
    notifyListeners();
  }

  Future<void> updateProfileImage(String path) async {
    _profileImagePath = path;
    await _box.put('profile_image_path', path);
    notifyListeners();
  }

  Future<void> updateUserInfo(String name, String email) async {
    _username = name;
    _email = email;
    await _box.put('username', name);
    await _box.put('email', email);
    notifyListeners();
  }

  Future<void> updateLeetCodeUsername(String? username) async {
    _leetcodeUsername = username;
    await _box.put('leetcode_username', username);
    notifyListeners();
  }
}
