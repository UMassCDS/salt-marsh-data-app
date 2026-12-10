import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/constants/habitat_constants.dart';
import 'package:mass_marsh_app/screens/form/widgets/habitat_field.dart';

Future<List<String>> pumpHabitat(WidgetTester tester, String value) async {
  final changes = <String>[];
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(child: Form(child: HabitatField(value: value, onChanged: changes.add))),
    ),
  ));
  return changes;
}

void main() {
  test('a listed habitat reads back as itself, anything else as Other', () {
    expect(habitatChoiceFor(''), isNull);
    expect(habitatChoiceFor('Mudflat'), 'Mudflat');
    expect(habitatChoiceFor('Salt pond'), kHabitatOther);
  });

  testWidgets('choosing Other asks for the habitat and saves what is typed', (tester) async {
    final changes = await pumpHabitat(tester, '');
    expect(find.text('Type the habitat'), findsNothing);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(kHabitatOther).last);
    await tester.pumpAndSettle();
    expect(changes.last, '');

    await tester.enterText(find.byType(TextFormField), ' Salt pond ');
    expect(changes.last, 'Salt pond');
  });

  testWidgets('a typed habitat reopens as Other with the text filled in', (tester) async {
    await pumpHabitat(tester, 'Salt pond');
    expect(find.text(kHabitatOther), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Salt pond'), findsOneWidget);
  });
}
