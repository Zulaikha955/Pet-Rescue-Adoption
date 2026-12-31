import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

const List<String> kAnimalTypes = ['Dog', 'Cat', 'Bird', 'Rabbit', 'Other'];
const int kMaxPhotos = 3;

/// Photos are stored as base64 text inside Firestore documents (1 MB limit per
/// document), so the total size of all photos is kept under this many characters.
const int kMaxPhotoChars = 900000;

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Opens a link (Google Maps, phone dialer...) in another app.
Future<void> openUrl(BuildContext context, String url) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) {
    showSnack(context, 'Could not open this link.');
  }
}

String formatDate(Object? ts) {
  if (ts is! Timestamp) return '';
  final d = ts.toDate();
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

List<String> photosOf(Map<String, dynamic> data) =>
    List<String>.from(data['photos'] ?? const []);

/// Millisecond value of a createdAt field (0 while the server time is pending).
int createdMillis(Map<String, dynamic> data) {
  final t = data['createdAt'];
  return t is Timestamp ? t.millisecondsSinceEpoch : 0;
}

class PhotoPickerField extends StatefulWidget {
  /// The parent keeps this list and reads it when saving.
  final List<String> photos;
  const PhotoPickerField({super.key, required this.photos});

  @override
  State<PhotoPickerField> createState() => _PhotoPickerFieldState();
}

class _PhotoPickerFieldState extends State<PhotoPickerField> {
  int get _total => widget.photos.fold(0, (sum, p) => sum + p.length);

  Future<void> _add() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 700,
      imageQuality: 50,
    );
    if (picked == null) return;
    final b64 = base64Encode(await picked.readAsBytes());
    if (!mounted) return;
    if (_total + b64.length > kMaxPhotoChars) {
      showSnack(context, 'Photos are too large. Remove one or pick a smaller image.');
      return;
    }
    setState(() => widget.photos.add(b64));
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Photos (${photos.length}/$kMaxPhotos)',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SizedBox(
          height: 90,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var i = 0; i < photos.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(base64Decode(photos[i]),
                            width: 90, height: 90, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: InkWell(
                          onTap: () => setState(() => photos.removeAt(i)),
                          child: const CircleAvatar(
                            radius: 11,
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (photos.length < kMaxPhotos)
                InkWell(
                  onTap: _add,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).colorScheme.outline),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add_a_photo_outlined),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Swipeable photos for a detail screen (shows an icon when there are none).
class PhotoGallery extends StatefulWidget {
  final List<String> photos;
  final double height;
  const PhotoGallery({super.key, required this.photos, this.height = 240});

  @override
  State<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.photos.isEmpty) {
      return Container(
        height: widget.height,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Center(child: Icon(Icons.pets, size: 64)),
      );
    }
    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Image.memory(
              base64Decode(widget.photos[i]),
              fit: BoxFit.cover,
              width: double.infinity,
              gaplessPlayback: true,
            ),
          ),
          if (widget.photos.length > 1)
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${_page + 1}/${widget.photos.length}',
                    style: const TextStyle(color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small square thumbnail for list rows.
Widget thumbnail(BuildContext context, List<String> photos, {double size = 56}) {
  if (photos.isEmpty) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.pets),
    );
  }
  return ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Image.memory(base64Decode(photos.first),
        width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true),
  );
}
