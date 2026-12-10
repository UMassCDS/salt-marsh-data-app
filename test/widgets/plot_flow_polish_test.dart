import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/models/field_outing/plot_data.dart';
import 'package:mass_marsh_app/screens/form/widgets/delete_plot_dialog.dart';
import 'package:mass_marsh_app/screens/form/widgets/missing_outline.dart';
import 'package:mass_marsh_app/screens/form/widgets/plot_text_field.dart';
import 'package:mass_marsh_app/screens/form/widgets/species_cover_input.dart';
import 'package:mass_marsh_app/services/species_service.dart';
import 'package:mass_marsh_app/utils/plot_validation.dart';

PlotData plot(int number, {String? endState}) =>
    PlotData(transectId: 'T1', plotNumber: number, habitatType: '', distanceAlongTransect: null, latitude: 0, longitude: 0, species: [])
      ..endState = endState;

Future<void> openDeleteDialog(WidgetTester tester) async {
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () => confirmDeletePlot(context, 3),
        child: const Text('open'),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(find.text('Delete plot 3?'), findsOneWidget);
}

void main() {
  group('Add Plot checks the previous plot', () {
    test('no plots yet means nothing to end', () {
      expect(previousPlotToEnd([]), isNull);
    });

    test('an unended last plot must be ended first', () {
      final plots = [plot(1, endState: plotEnded), plot(2)];
      expect(previousPlotToEnd(plots), same(plots.last));
    });

    test('a last plot already ended, complete or not, lets the next one start', () {
      expect(previousPlotToEnd([plot(1, endState: plotEnded)]), isNull);
      expect(previousPlotToEnd([plot(1, endState: plotEndedIncomplete)]), isNull);
    });
  });

  group('deleting a plot asks first', () {
    testWidgets('Keep plot cancels the delete', (tester) async {
      await openDeleteDialog(tester);
      await tester.tap(find.text('Keep plot'));
      await tester.pumpAndSettle();
      expect(find.text('Delete plot 3?'), findsNothing);
    });

    testWidgets('Delete confirms, and dismissing the dialog does not', (tester) async {
      bool? result;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await confirmDeletePlot(context, 3),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(result, isTrue);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });
  });

  group('species section wording', () {
    test('only cover classes left out of the total say so', () {
      expect(coverRowLabel('WATER', 'WATER – Water'), 'WATER – Water (not counted in total)');
      expect(coverRowLabel('BARE', 'BARE – Bare ground'), 'BARE – Bare ground');
    });

    testWidgets('the header says cover classes and Water says it is not counted', (tester) async {
      final p = plot(1)..species.add(PlotSpeciesEntry(speciesCode: 'SPALT', percentageCover: 40));
      addTearDown(p.dispose);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SpeciesCoverInput(
              plot: p,
              allSpecies: const [
                SpeciesItem(code: 'SPALT', scientificName: 'Spartina alterniflora', commonName: 'Smooth Cordgrass'),
                SpeciesItem(code: 'WATER', scientificName: '', commonName: 'Water'),
              ],
              pinnedCodes: const ['SPALT', 'WATER'],
              onChanged: () {},
            ),
          ),
        ),
      ));
      expect(find.text('Cover classes in this plot (1)'), findsOneWidget);
      expect(find.textContaining('Water (not counted in total)'), findsOneWidget);
    });
  });

  group('missing values show red once a check found them', () {
    Future<void> pumpField(WidgetTester tester, {required bool showMissing}) => tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: Form(
              child: PlotTextField(field: 'canopyHeight', currentValue: '', label: 'Canopy', icon: Icons.grass, onChanged: (_, _) {}, showMissing: showMissing),
            ),
          ),
        ));

    testWidgets('an empty required field is not red before any check', (tester) async {
      await pumpField(tester, showMissing: false);
      expect(find.text('This field is required'), findsNothing);
    });

    testWidgets('after a check, an empty required field is red but a filled one is not', (tester) async {
      await pumpField(tester, showMissing: true);
      expect(find.text('This field is required'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '40');
      await tester.pump();
      expect(find.text('This field is required'), findsNothing);
    });

    test('the species outline names what is missing, and nothing once cover adds up', () {
      final p = plot(1);
      addTearDown(p.dispose);
      expect(speciesMissingMessage(p, null), 'Species cover');
      p.species.add(PlotSpeciesEntry(speciesCode: 'SPALT', percentageCover: 60));
      expect(speciesMissingMessage(p, null), 'Cover adds up to 60%, not 100%');
      p.species[0] = PlotSpeciesEntry(speciesCode: 'SPALT', percentageCover: 100);
      expect(speciesMissingMessage(p, null), isNull);
    });

    testWidgets('the species outline shows its message only when something is missing', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MissingOutline(message: 'Species cover', child: SizedBox())));
      expect(find.text('Species cover'), findsOneWidget);
      await tester.pumpWidget(const MaterialApp(home: MissingOutline(message: null, child: SizedBox())));
      expect(find.text('Species cover'), findsNothing);
    });
  });
}
