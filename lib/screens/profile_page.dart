import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/user_provider.dart';
import '../providers/coding_profile_provider.dart';
import '../models/coding_profile_model.dart';
import '../utils/app_colors.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.updateProfileImage(pickedFile.path);
    }
  }

  void _showImagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.orange),
              title: const Text('Gallery', style: TextStyle(color: AppColors.textMain)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.orange),
              title: const Text('Camera', style: TextStyle(color: AppColors.textMain)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(context, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, UserProvider provider) {
    final nameController = TextEditingController(text: provider.username);
    final emailController = TextEditingController(text: provider.email);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Edit Profile', style: TextStyle(color: AppColors.textMain)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: AppColors.textMain),
              decoration: const InputDecoration(
                labelText: 'Name',
                labelStyle: TextStyle(color: AppColors.textDim),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.orange)),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: emailController,
              style: const TextStyle(color: AppColors.textMain),
              decoration: const InputDecoration(
                labelText: 'Email',
                labelStyle: TextStyle(color: AppColors.textDim),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.orange)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textDim)),
          ),
          ElevatedButton(
            onPressed: () {
              provider.updateUserInfo(nameController.text, emailController.text);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddProfileDialog(BuildContext context, CodingProfileProvider provider) {
    CodingPlatform selectedPlatform = CodingPlatform.leetcode;
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Add Coding Profile', style: TextStyle(color: AppColors.textMain)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<CodingPlatform>(
                value: selectedPlatform,
                dropdownColor: AppColors.surface,
                style: const TextStyle(color: AppColors.textMain),
                decoration: const InputDecoration(
                  labelText: 'Platform',
                  labelStyle: TextStyle(color: AppColors.textDim),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.orange)),
                ),
                items: CodingPlatform.values.map((p) => DropdownMenuItem(
                  value: p,
                  child: Text(p.name.toUpperCase()),
                )).toList(),
                onChanged: (val) => setState(() => selectedPlatform = val!),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: controller,
                style: const TextStyle(color: AppColors.textMain),
                decoration: const InputDecoration(
                  labelText: 'Username / ID',
                  labelStyle: TextStyle(color: AppColors.textDim),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.orange)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textDim)),
            ),
            ElevatedButton(
              onPressed: () {
                final username = controller.text.trim();
                if (username.isNotEmpty && !username.contains(' ')) {
                  provider.addProfile(selectedPlatform, username);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid username format')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                const SizedBox(height: 40),
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.orange, width: 3),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, spreadRadius: 2),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: AppColors.surface,
                          backgroundImage: userProvider.profileImagePath != null
                              ? (kIsWeb 
                                  ? NetworkImage(userProvider.profileImagePath!) 
                                  : FileImage(File(userProvider.profileImagePath!)) as ImageProvider)
                              : null,
                          child: userProvider.profileImagePath == null
                              ? const Icon(Icons.person, size: 70, color: AppColors.textDim)
                              : null,
                        ),
                      ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => _showImagePicker(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Colors.orange,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                          ),
                        ),
                      ).animate().fadeIn(delay: 400.ms),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      userProvider.username,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textMain),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18, color: Colors.orange),
                      onPressed: () => _showEditProfileDialog(context, userProvider),
                    ),
                  ],
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
                Text(
                  userProvider.email,
                  style: const TextStyle(fontSize: 14, color: AppColors.textDim),
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1),
                const SizedBox(height: 40),
                const SizedBox(height: 40),
                _buildSectionHeader('Coding Profiles'),
                const SizedBox(height: 10),
                Consumer<CodingProfileProvider>(
                  builder: (context, codingProvider, child) {
                    return Column(
                      children: [
                        ...codingProvider.profiles.map((profile) => _buildCodingProfileTile(context, codingProvider, profile)),
                        _buildProfileTile(
                          'Add New Profile', 
                          Icons.add_circle_outline,
                          onTap: () => _showAddProfileDialog(context, codingProvider),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 30),
                _buildSectionHeader('Personal'),
                const SizedBox(height: 10),
                _buildProfileTile('Account Settings', Icons.settings_outlined),
                _buildProfileTile('Notifications', Icons.notifications_none),
                _buildProfileTile('Security', Icons.lock_outline),
                const SizedBox(height: 30),
                _buildLogoutButton(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
      ),
    ).animate().fadeIn(delay: 650.ms);
  }

  Widget _buildProfileTile(String title, IconData icon, {String? subtitle, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(title, style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w500)),
        subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: AppColors.textDim, fontSize: 12)) : null,
        trailing: const Icon(Icons.chevron_right, color: AppColors.textDim, size: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        tileColor: AppColors.surface,
        onTap: onTap ?? () {},
      ),
    ).animate().fadeIn(delay: 700.ms).slideX(begin: 0.05);
  }

  Widget _buildCodingProfileTile(BuildContext context, CodingProfileProvider provider, CodingProfile profile) {
    bool hasError = profile.status == 'error';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: hasError ? Border.all(color: Colors.redAccent.withOpacity(0.5)) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _buildPlatformIcon(profile.platform),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.username,
                    style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w500, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Text(profile.platform.name.toUpperCase(), style: const TextStyle(color: AppColors.textDim, fontSize: 10)),
                      if (hasError)
                        const Padding(
                          padding: EdgeInsets.only(left: 8.0),
                          child: Text('• Sync Error', style: TextStyle(color: Colors.redAccent, fontSize: 10)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.sync, color: provider.isLoading ? Colors.grey : Colors.orange, size: 20),
              onPressed: provider.isLoading ? null : () => provider.refreshProfile(profile.id),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(8),
            ),
            SizedBox(
              width: 40,
              child: Switch(
                value: profile.isActive,
                onChanged: (val) => provider.toggleProfileActive(profile.id),
                activeColor: Colors.orange,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
              onPressed: () => provider.deleteProfile(profile.id),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(8),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.05);
  }

  Widget _buildPlatformIcon(CodingPlatform platform) {
    IconData iconData;
    switch (platform) {
      case CodingPlatform.leetcode: iconData = Icons.code; break;
      case CodingPlatform.codeforces: iconData = Icons.assessment; break;
      case CodingPlatform.codechef: iconData = Icons.restaurant_menu; break;
      case CodingPlatform.skillrack: iconData = Icons.school; break;
    }
    return Icon(iconData, color: Colors.orange);
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.logout),
        label: const Text('Logout'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent,
          side: const BorderSide(color: Colors.redAccent),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    ).animate().fadeIn(delay: 800.ms);
  }
}
