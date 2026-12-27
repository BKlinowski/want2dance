import 'package:flutter/material.dart';

String defaultVideoDisplayName([DateTime? now]) {
  final date = now ?? DateTime.now();
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  final y = date.year.toString().padLeft(4, '0');
  return 'Nagranie $d.$m.$y';
}

bool isGeneratedPickerVideoName(String? rawName) {
  if (rawName == null) return true;
  final trimmed = rawName.trim().toLowerCase();
  if (trimmed.isEmpty) return true;
  return trimmed.startsWith('image_picker') ||
      trimmed.startsWith('scaled_image_picker') ||
      RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-').hasMatch(trimmed);
}

/// Shows a dialog to name or rename a video attachment.
/// Returns the trimmed custom name, or `null` when dismissed/skipped.
Future<String?> showVideoNameDialog({
  required BuildContext context,
  required String title,
  required String confirmLabel,
  String cancelLabel = 'Anuluj',
  String initialValue = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _VideoNameDialog(
      title: title,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      initialValue: initialValue,
    ),
  );
}

class _VideoNameDialog extends StatefulWidget {
  const _VideoNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.initialValue,
  });

  final String title;
  final String confirmLabel;
  final String cancelLabel;
  final String initialValue;

  @override
  State<_VideoNameDialog> createState() => _VideoNameDialogState();
}

class _VideoNameDialogState extends State<_VideoNameDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Nazwa nagrania',
            hintText: 'Np. Z zajęć — tempo wolne',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Podaj nazwę nagrania';
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
