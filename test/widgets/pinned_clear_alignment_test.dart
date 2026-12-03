import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/models/field_outing/plot_data.dart';
import 'package:mass_marsh_app/screens/form/widgets/species_cover_input.dart';
import 'package:mass_marsh_app/services/species_service.dart';

const species = [
  SpeciesItem(code: 'SPALT', scientificName: 'Spartina alterniflora', commonName: 'Saltwater Cordgrass'),
  SpeciesItem(code: 'SPPAT', scientificName: 'Spartina patens', commonName: 'Salt Meadow Grass'),
  SpeciesItem(code: 'BARE', scientificName: 'Bare Ground'),
];

Future<PlotData> pumpCover(WidgetTester tester, {int coverIncrement = 1}) async {
  final plot = PlotData(
    transectId: 'T1',
    plotNumber: 1,
    habitatType: '',
    distanceAlongTransect: null,
    latitude: 0,
    longitude: 0,
    species: [PlotSpeciesEntry(speciesCode: 'SPALT', percentageCover: 45)],
    pinnedCodes: const ['SPALT', 'SPPAT', 'BARE'],
  );
  addTearDown(plot.dispose);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: SpeciesCoverInput(
          plot: plot,
          allSpecies: species,
          onChanged: () {},
          pinnedCodes: const ['SPALT', 'SPPAT', 'BARE'],
          coverIncrement: coverIncrement,
          require100Percent: true,
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return plot;
}

Finder percentBoxes() => find.byWidgetPredicate((w) => w is TextField && w.decoration?.suffixText == '%');

void main() {
  testWidgets('pinned % boxes line up whether or not their row has a value', (tester) async {
    await pumpCover(tester);

    final lefts = {for (final box in percentBoxes().evaluate()) tester.getTopLeft(find.byWidget(box.widget)).dx};

    expect(percentBoxes(), findsNWidgets(3));
    expect(lefts, hasLength(1));
  });

  testWidgets('only a row with a value shows a clear button you can tap', (tester) async {
    await pumpCover(tester);

    expect(find.byTooltip('Reset to 0%').hitTestable(), findsOneWidget);
  });

  testWidgets('rows keep the same height when one has a value, in the steps-of-10 layout too', (tester) async {
    await pumpCover(tester, coverIncrement: 10);

    final heights = {
      for (final code in ['SPALT', 'SPPAT', 'BARE']) tester.getSize(find.ancestor(of: find.textContaining('$code –'), matching: find.byType(Row)).first).height,
    };
    expect(heights, hasLength(1));
  });
}
