import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AvatarPicker extends StatelessWidget {
  final File? avatar;
  final String? imageUrl;
  final bool enabled;
  final ValueChanged<File> onPicked;

  const AvatarPicker({
    super.key,
    this.avatar,
    this.imageUrl,
    required this.enabled,
    required this.onPicked,
  });

  Future<void> _pick(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked == null) return;

    onPicked(File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final url = imageUrl;
    final ImageProvider? image = avatar != null
        ? FileImage(avatar!)
        : (url != null && url.isNotEmpty ? NetworkImage(url) : null);

    return GestureDetector(
      onTap: enabled ? () => _pick(context) : null,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 52,
            backgroundColor: colorScheme.primaryContainer,
            backgroundImage: image,
            child: image == null
                ? Icon(
                    Icons.person,
                    size: 52,
                    color: colorScheme.onPrimaryContainer,
                  )
                : null,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: colorScheme.primary,
              child: Icon(
                Icons.camera_alt,
                size: 18,
                color: colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
