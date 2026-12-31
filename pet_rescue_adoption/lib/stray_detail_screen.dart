import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'app_utils.dart';
import 'stray_status_chip.dart';

class StrayDetailScreen extends StatefulWidget {
  final String reportId;
  final Map<String, dynamic> report;
  const StrayDetailScreen({super.key, required this.reportId, required this.report});

  @override
  State<StrayDetailScreen> createState() => _StrayDetailScreenState();
}

class _StrayDetailScreenState extends State<StrayDetailScreen> {
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = (widget.report['status'] ?? 'reported') as String;
  }

  bool get _isReporter =>
      widget.report['reporterId'] == FirebaseAuth.instance.currentUser?.uid;

  Future<void> _updateStatus(String status) async {
    final old = _status;
    setState(() => _status = status);
    try {
      await FirebaseFirestore.instance
          .collection('stray_reports')
          .doc(widget.reportId)
          .update({'status': status});
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = old);
      showSnack(context, 'Could not update the status.');
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this report?'),
        content: const Text('It will be removed permanently.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await FirebaseFirestore.instance
          .collection('stray_reports')
          .doc(widget.reportId)
          .delete();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) showSnack(context, 'Could not delete the report.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.report;
    final lat = (r['latitude'] as num?)?.toDouble();
    final lng = (r['longitude'] as num?)?.toDouble();
    final point = (lat != null && lng != null) ? LatLng(lat, lng) : null;
    final phone = (r['phone'] ?? '') as String;

    return Scaffold(
      appBar: AppBar(
        title: Text('${r['type'] ?? 'Stray'} report'),
        actions: [
          if (_isReporter)
            IconButton(
              tooltip: 'Delete report',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        children: [
          PhotoGallery(photos: photosOf(r)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('${r['condition'] ?? ''}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ),
                    StrayStatusChip(status: _status),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 18),
                    const SizedBox(width: 4),
                    Expanded(child: Text('${r['landmark'] ?? ''}')),
                  ],
                ),
                const SizedBox(height: 12),
                Text('${r['description'] ?? ''}'),
                const SizedBox(height: 6),
                Text('Reported on ${formatDate(r['createdAt'])}',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                if (point != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 200,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: point,
                          initialZoom: 16,
                          interactionOptions:
                              const InteractionOptions(flags: InteractiveFlag.none),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.madlab.petrescue.pet_rescue_adoption',
                          ),
                          MarkerLayer(markers: [
                            Marker(
                              point: point,
                              width: 44,
                              height: 44,
                              alignment: Alignment.topCenter,
                              child: const Icon(Icons.location_on, color: Colors.red, size: 44),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => openUrl(context,
                              'https://www.google.com/maps/search/?api=1&query=$lat,$lng'),
                          icon: const Icon(Icons.map_outlined),
                          label: const Text('Open in Maps'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => openUrl(context,
                              'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'),
                          icon: const Icon(Icons.directions),
                          label: const Text('Get directions'),
                        ),
                      ),
                    ],
                  ),
                ],
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => openUrl(context, 'tel:$phone'),
                      icon: const Icon(Icons.call),
                      label: const Text('Call reporter'),
                    ),
                  ),
                ],
                if (_isReporter) ...[
                  const SizedBox(height: 24),
                  Text('Update status', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'reported', label: Text('Needs help')),
                        ButtonSegment(value: 'in_progress', label: Text('In progress')),
                        ButtonSegment(value: 'rescued', label: Text('Rescued')),
                      ],
                      selected: {_status},
                      onSelectionChanged: (s) => _updateStatus(s.first),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
