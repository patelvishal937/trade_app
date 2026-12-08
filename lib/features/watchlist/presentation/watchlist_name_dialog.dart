import 'package:flutter/material.dart';

import '../../../core/error/result.dart';
import '../domain/watchlist_name.dart';

/// Asks for a watchlist name and shows the save error inline.
///
/// [onSave] does the create or rename; the dialog closes only when it
/// succeeds, so a duplicate name can be corrected without retyping.
Future<bool> showWatchlistNameDialog(
  BuildContext context, {
  required String title,
  required String actionLabel,
  required Future<Result<Object?>> Function(String name) onSave,
  String initialName = '',
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) =>
        _WatchlistNameDialog(title: title, actionLabel: actionLabel, onSave: onSave, initialName: initialName),
  );
  return saved ?? false;
}

class _WatchlistNameDialog extends StatefulWidget {
  const _WatchlistNameDialog({
    required this.title,
    required this.actionLabel,
    required this.onSave,
    required this.initialName,
  });

  final String title;
  final String actionLabel;
  final Future<Result<Object?>> Function(String name) onSave;
  final String initialName;

  @override
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialName)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.initialName.length);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final result = await widget.onSave(_controller.text);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop(true);
      case Err(:final failure):
        setState(() {
          _saving = false;
          _error = failure.message;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: WatchlistName.maxLength,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(labelText: 'Name', errorText: _error),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
        FilledButton(onPressed: _saving ? null : _save, child: Text(widget.actionLabel)),
      ],
    );
  }
}
