import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_utils.dart';

class InquiryScreen extends StatefulWidget {
  final String petId;
  final String petName;
  final String ownerId;
  const InquiryScreen({
    super.key,
    required this.petId,
    required this.petName,
    required this.ownerId,
  });

  @override
  State<InquiryScreen> createState() => _InquiryScreenState();
}

class _InquiryScreenState extends State<InquiryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _message = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _sending = true);
    try {
      // One inquiry per user per pet: the document id is petId_uid.
      await FirebaseFirestore.instance
          .collection('adoption_inquiries')
          .doc('${widget.petId}_${user.uid}')
          .set({
        'petId': widget.petId,
        'petName': widget.petName,
        'ownerId': widget.ownerId,
        'senderId': user.uid,
        'senderEmail': user.email,
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'message': _message.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      showSnack(context, 'Inquiry sent. The owner will contact you.');
      Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      showSnack(
          context,
          e.code == 'permission-denied'
              ? 'You have already sent an inquiry for this pet.'
              : 'Could not send the inquiry. Please try again.');
    } catch (_) {
      if (mounted) {
        setState(() => _sending = false);
        showSnack(context, 'Could not send the inquiry. Please try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Adopt ${widget.petName}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Tell the owner a little about yourself. They will contact you using the details below.'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Your name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a phone number' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _message,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Message',
                hintText: 'Why would you be a good home for this pet?',
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Write a short message' : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: _sending ? null : _send,
                child: _sending
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Send inquiry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
