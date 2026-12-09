import 'package:material_ui/material_ui.dart';
import '../../helper/file_utils.dart';

Future<String?> showNameInputDialog(
  BuildContext context, {
  required String title,
  required String hintText,
  required String confirmLabel,
  String initialValue = '',
  bool selectWithoutExtension = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _NameInputDialog(
      title: title,
      hintText: hintText,
      confirmLabel: confirmLabel,
      initialValue: initialValue,
      selectWithoutExtension: selectWithoutExtension,
    ),
  );
}

class _NameInputDialog extends StatefulWidget {
  const _NameInputDialog({
    required this.title,
    required this.hintText,
    required this.confirmLabel,
    required this.initialValue,
    required this.selectWithoutExtension,
  });

  final String title;
  final String hintText;
  final String confirmLabel;
  final String initialValue;
  final bool selectWithoutExtension;

  @override
  State<_NameInputDialog> createState() => _NameInputDialogState();
}

class _NameInputDialogState extends State<_NameInputDialog> {
  late final TextEditingController _textController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialValue);
    if (widget.initialValue.isNotEmpty) {
      final dotIndex = widget.initialValue.lastIndexOf('.');
      final end = (widget.selectWithoutExtension && dotIndex > 0)
          ? dotIndex
          : widget.initialValue.length;
      _textController.selection = TextSelection(baseOffset: 0, extentOffset: end);
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _textController.text.trim();
    final error = FileUtils.validateName(value);
    if (error != null) {
      setState(() => _errorText = error);
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _textController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: widget.hintText,
          errorText: _errorText,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) {
          if (_errorText != null) setState(() => _errorText = null);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
