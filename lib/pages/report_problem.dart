import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

Future<void> showReportDialog(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final user = FirebaseAuth.instance.currentUser;

  // Security: only signed-in users can submit a report.
  if (user == null) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Please log in to report a problem.')),
    );
    return;
  }

  final text = await showDialog<String>(
    context: context,
    builder: (_) => const _ReportDialog(),
  );

  // User cancelled.
  if (text == null) return;

  try {
    await FirebaseFirestore.instance.collection('reports').add({
      'uid': user.uid,
      'email': user.email,
      'message': text,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    messenger.showSnackBar(const SnackBar(content: Text('Report sent.')));
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Unable to send the report.')),
    );
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.length < 10) {
      setState(() => _error = 'Please describe the problem (at least 10 characters).');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report a problem'),
      content: TextField(
        controller: _controller,
        maxLines: 4,
        maxLength: 1000,
        decoration: InputDecoration(
          hintText: 'Describe the problem or suspicious activity',
          errorText: _error,
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Send'),
        ),
      ],
    );
  }
}