import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// A single field in a plot card that mutates plot state by field name via
// [onChanged] - keeps PlotCard's field list a plain data-driven list rather
// than one bespoke setState callback per field.
class PlotTextField extends StatelessWidget {
  final String field;
  final String currentValue;
  final String label;
  final IconData icon;
  final bool isNumber;
  final bool isDropdown;
  final bool isOptional;
  final bool allowNegative;
  final bool wholeNumber;
  final int maxLines;
  final List<String>? dropdownOptions;
  final TextEditingController? controller;
  final void Function(String field, String value) onChanged;
  final bool notApplicable;
  final ValueChanged<bool>? onNotApplicableChanged;
  final bool showMissing;

  const PlotTextField({
    super.key,
    required this.field,
    required this.currentValue,
    required this.label,
    required this.icon,
    required this.onChanged,
    this.isNumber = false,
    this.isDropdown = false,
    this.isOptional = false,
    this.allowNegative = true,
    this.wholeNumber = false,
    this.maxLines = 1,
    this.dropdownOptions,
    this.controller,
    this.notApplicable = false,
    this.onNotApplicableChanged,
    this.showMissing = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isDropdown && dropdownOptions != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          initialValue: currentValue.isEmpty ? null : currentValue,
          autovalidateMode: _autovalidate,
          items: dropdownOptions!.map((option) {
            return DropdownMenuItem(
              value: option,
              child: Text(option),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onChanged(field, value);
          },
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            prefixIcon: Icon(icon),
          ),
          validator: (value) {
            if (!isOptional && (value == null || value.isEmpty)) {
              return 'This field is required';
            }
            return null;
          },
        ),
      );
    }

    final input = notApplicable
        ? TextFormField(
            key: ValueKey('$field-not-applicable'),
            initialValue: 'N/A',
            enabled: false,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              prefixIcon: Icon(icon),
            ),
          )
        : _valueField();
    final toggle = onNotApplicableChanged;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: toggle == null
          ? input
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: input),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Tooltip(
                    message: notApplicable ? '$label: enter a value instead' : '$label: not applicable',
                    child: FilterChip(
                      label: const Text('N/A'),
                      selected: notApplicable,
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      onSelected: toggle,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  AutovalidateMode? get _autovalidate => showMissing ? AutovalidateMode.always : null;

  Widget _valueField() {
    return TextFormField(
      key: ValueKey('$field-value'),
      controller: controller,
      initialValue: controller != null ? null : currentValue,
      autovalidateMode: _autovalidate,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
      ),
      keyboardType: isNumber
          ? TextInputType.numberWithOptions(decimal: !wholeNumber, signed: allowNegative)
          : TextInputType.text,
      inputFormatters: wholeNumber
          ? [FilteringTextInputFormatter.digitsOnly]
          : isNumber && !allowNegative
              ? [FilteringTextInputFormatter.deny(RegExp(r'-'))]
              : null,
      maxLines: maxLines,
      onChanged: (value) => onChanged(field, value),
      validator: (value) {
        if (!isOptional && (value == null || value.isEmpty)) {
          return 'This field is required';
        }
        if (!allowNegative && value != null) {
          final parsed = double.tryParse(value);
          if (parsed != null && parsed < 0) {
            return 'Cannot be negative';
          }
        }
        return null;
      },
    );
  }
}
