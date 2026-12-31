import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'app_utils.dart';
import 'location_picker_screen.dart';

class ReportStrayScreen extends StatefulWidget {
  const ReportStrayScreen({super.key});

  @override
  State<ReportStrayScreen> createState() => _ReportStrayScreenState();
}

class _ReportStrayScreenState extends State<ReportStrayScreen> {
  static const List<String> _conditions = [
    'Injured',
    'Sick',
    'Hungry or weak',
    'Abandoned',
    'Healthy but stray',
  ];

  final _formKey = GlobalKey<FormState>();
  final _landmark = TextEditingController();
  final _description = TextEditingController();
  final _phone = TextEditingController();
  final List<String> _photos = [];
  String _type = kAnimalTypes.first;
  String _condition = _conditions.first;
  LatLng? _pinned;
  bool _saving = false;

  @override
  void dispose() {
    _landmark.dispose();
    _description.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(builder: (_) => LocationPickerScreen(initial: _pinned)),
    );
    if (result != null) setState(() => _pinned = result);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pinned == null) {
      showSnack(context, 'Please pin the exact location on the map.');
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('stray_reports').add({
        'type': _type,
        'condition': _condition,
        'landmark': _landmark.text.trim(),
        'description': _description.text.trim(),
        'phone': _phone.text.trim(),
        'photos': _photos,
        'latitude': _pinned!.latitude,
        'longitude': _pinned!.longitude,
        'reporterId': user.uid,
        'reporterEmail': user.email,
        'status': 'reported',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      showSnack(context, 'Report submitted. Thank you for helping!');
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Could not submit the report. Please try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Report a Stray Animal')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Animal type'),
              items: [for (final t in kAnimalTypes) DropdownMenuItem(value: t, child: Text(t))],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _condition,
              decoration: const InputDecoration(labelText: 'Condition'),
              items: [for (final c in _conditions) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => setState(() => _condition = v ?? _condition),
            ),
            const SizedBox(height: 16),
            // Required map pin
            Card(
              color: _pinned == null ? scheme.errorContainer : scheme.primaryContainer,
              child: ListTile(
                leading: Icon(_pinned == null ? Icons.location_off : Icons.location_on),
                title: Text(_pinned == null ? 'Pin the exact location (required)' : 'Location pinned'),
                subtitle: _pinned == null
                    ? const Text('Rescuers use this pin to find the animal.')
                    : Text('${_pinned!.latitude.toStringAsFixed(5)}, '
                        '${_pinned!.longitude.toStringAsFixed(5)}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickLocation,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _landmark,
              decoration: const InputDecoration(labelText: 'Landmark or street'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a landmark or street' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Describe the animal and situation' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Your phone number (optional)'),
            ),
            const SizedBox(height: 16),
            PhotoPickerField(photos: _photos),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Submit report'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
