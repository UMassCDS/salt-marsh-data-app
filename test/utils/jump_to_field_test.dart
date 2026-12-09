import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/utils/jump_to_field.dart';

// The plot card is one scroll item built whole, so the target field always exists when End Plot is pressed
Future<GlobalKey> pumpForm(WidgetTester tester, Widget field) async {
  final target = GlobalKey();
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 2000),
            KeyedSubtree(key: target, child: field),
            const SizedBox(height: 600),
          ],
        ),
      ),
    ),
  ));
  return target;
}

// The scroll animation only advances when frames are pumped, so the jump is started first and awaited after
Future<void> jump(WidgetTester tester, GlobalKey target) async {
  final done = jumpToField(target.currentContext);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await done;
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('a field far down the form is scrolled into view and gets the cursor', (tester) async {
    final target = await pumpForm(tester, const TextField(decoration: InputDecoration(labelText: 'Canopy Height (cm)')));
    expect(find.byType(TextField).hitTestable(), findsNothing);

    await jump(tester, target);

    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
  });

  testWidgets('a field without a text box is still scrolled into view', (tester) async {
    final target = await pumpForm(tester, const SizedBox(height: 60, child: Text('Species cover')));

    await jump(tester, target);

    expect(find.text('Species cover').hitTestable(), findsOneWidget);
  });

  testWidgets('a field that is no longer on screen is ignored', (tester) async {
    await jumpToField(null);
  });
}
