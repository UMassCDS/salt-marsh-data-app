import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/screens/form/widgets/common_fields.dart';

Future<void> pumpSelector(WidgetTester tester, {required String visibility, required bool showPrivate}) =>
    tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: VisibilitySelector(
          visibility: visibility,
          embargoUntil: null,
          showPrivate: showPrivate,
          onVisibilityChanged: (_) {},
        ),
      ),
    ));

void main() {
  testWidgets('Private is hidden unless the org allows it', (tester) async {
    await pumpSelector(tester, visibility: 'public', showPrivate: false);
    expect(find.text('Private'), findsNothing);

    await pumpSelector(tester, visibility: 'public', showPrivate: true);
    expect(find.text('Private'), findsOneWidget);
  });

  testWidgets('a draft that is already private still shows it', (tester) async {
    await pumpSelector(tester, visibility: 'private', showPrivate: false);
    expect(find.text('Private'), findsOneWidget);
  });
}
