import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/screens/form/widgets/plot_text_field.dart';

Future<List<bool>> pumpField(WidgetTester tester, {required bool notApplicable, bool withToggle = true}) async {
  final toggles = <bool>[];
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Form(
        child: PlotTextField(
          field: 'canopyHeight',
          currentValue: '',
          label: 'Canopy Height (cm)',
          icon: Icons.height,
          onChanged: (_, _) {},
          notApplicable: notApplicable,
          onNotApplicableChanged: withToggle ? toggles.add : null,
        ),
      ),
    ),
  ));
  return toggles;
}

void main() {
  testWidgets('tapping the N/A chip asks to mark the field not applicable', (tester) async {
    final toggles = await pumpField(tester, notApplicable: false);

    await tester.tap(find.widgetWithText(FilterChip, 'N/A'));

    expect(toggles, [true]);
    expect(tester.getSize(find.byType(FilterChip)).height, greaterThanOrEqualTo(48));
  });

  testWidgets('an N/A field shows N/A, cannot be typed in, and passes the required check', (tester) async {
    final toggles = await pumpField(tester, notApplicable: true);

    final input = tester.widget<TextField>(find.byType(TextField));
    expect(input.enabled, isFalse);
    expect(find.text('N/A'), findsNWidgets(2));
    expect(tester.state<FormState>(find.byType(Form)).validate(), isTrue);
    await tester.tap(find.widgetWithText(FilterChip, 'N/A'));
    expect(toggles, [false]);
  });

  testWidgets('a field without the option has no chip', (tester) async {
    await pumpField(tester, notApplicable: false, withToggle: false);

    expect(find.byType(FilterChip), findsNothing);
  });
}
