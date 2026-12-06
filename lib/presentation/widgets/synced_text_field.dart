import 'package:flutter/material.dart';

/// A text field bound to an external value. It keeps its own controller and
/// only adopts a new [value] when it differs from what the user typed (undo,
/// regeneration, …), so typing never jumps the cursor.
class SyncedTextField extends StatefulWidget {
  const SyncedTextField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.maxLines = 1,
    this.english = true,
    this.dense = false,
    this.keyboardType,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? label;
  final int maxLines;

  /// English content is edited left-to-right with the Latin font.
  final bool english;
  final bool dense;
  final TextInputType? keyboardType;

  @override
  State<SyncedTextField> createState() => _SyncedTextFieldState();
}

class _SyncedTextFieldState extends State<SyncedTextField> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(SyncedTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      minLines: 1,
      maxLines: widget.maxLines,
      keyboardType: widget.keyboardType ?? (widget.maxLines > 1 ? TextInputType.multiline : TextInputType.text),
      textDirection: widget.english ? TextDirection.ltr : TextDirection.rtl,
      style: widget.english
          ? const TextStyle(fontFamily: 'Arimo', fontFamilyFallback: <String>['Cairo'])
          : null,
      decoration: InputDecoration(
        labelText: widget.label,
        isDense: widget.dense,
      ),
      onChanged: widget.onChanged,
    );
  }
}
