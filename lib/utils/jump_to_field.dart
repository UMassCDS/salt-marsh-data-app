import 'package:flutter/widgets.dart';

// Brings a field on screen and, if it is a text box, puts the cursor in it so the crew can type straight away
Future<void> jumpToField(BuildContext? fieldContext) async {
  if (fieldContext == null || !fieldContext.mounted) return;
  await Scrollable.ensureVisible(fieldContext, duration: const Duration(milliseconds: 300), alignment: 0.2);
  if (!fieldContext.mounted) return;
  EditableTextState? text;
  void visit(Element element) {
    if (text != null) return;
    if (element is StatefulElement && element.state is EditableTextState) {
      text = element.state as EditableTextState;
      return;
    }
    element.visitChildElements(visit);
  }

  (fieldContext as Element).visitChildElements(visit);
  text?.requestKeyboard();
}
