import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../constants/habitat_constants.dart';

class HabitatField extends StatefulWidget {
  const HabitatField({
    super.key,
    required this.value,
    required this.onChanged,
    this.isOptional = false,
    this.showMissing = false,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool isOptional;
  final bool showMissing;

  @override
  State<HabitatField> createState() => _HabitatFieldState();
}

class _HabitatFieldState extends State<HabitatField> {
  late bool _other = habitatChoiceFor(widget.value) == kHabitatOther;
  late final _otherText = TextEditingController(text: _other ? widget.value : '');

  @override
  void didUpdateWidget(HabitatField old) {
    super.didUpdateWidget(old);
    final choice = habitatChoiceFor(widget.value);
    if (choice == kHabitatOther && _otherText.text.trim() != widget.value) {
      _other = true;
      _otherText.text = widget.value;
    } else if (choice != null && choice != kHabitatOther) {
      _other = false;
    }
  }

  @override
  void dispose() {
    _otherText.dispose();
    super.dispose();
  }

  AutovalidateMode? get _autovalidate => widget.showMissing ? AutovalidateMode.always : null;

  @override
  Widget build(BuildContext context) {
    final choice = _other ? kHabitatOther : habitatChoiceFor(widget.value);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: choice,
            autovalidateMode: _autovalidate,
            items: [for (final option in kHabitatOptions) DropdownMenuItem(value: option, child: Text(option))],
            onChanged: (picked) {
              if (picked == null) return;
              setState(() => _other = picked == kHabitatOther);
              widget.onChanged(_other ? _otherText.text.trim() : picked);
            },
            decoration: const InputDecoration(
              labelText: 'Habitat Type',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.terrain),
            ),
            validator: (picked) => !widget.isOptional && picked == null ? 'This field is required' : null,
          ),
          if (_other) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: _otherText,
              autovalidateMode: _autovalidate,
              textCapitalization: TextCapitalization.sentences,
              // The server column holds 100 characters
              inputFormatters: [LengthLimitingTextInputFormatter(100)],
              decoration: const InputDecoration(
                labelText: 'Type the habitat',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              onChanged: (text) => widget.onChanged(text.trim()),
              validator: (text) => !widget.isOptional && (text == null || text.trim().isEmpty) ? 'Type the habitat' : null,
            ),
          ],
        ],
      ),
    );
  }
}
