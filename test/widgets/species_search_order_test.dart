import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/models/field_outing/plot_data.dart';
import 'package:mass_marsh_app/screens/form/widgets/species_cover_input.dart';
import 'package:mass_marsh_app/services/species_service.dart';

const species = [
  SpeciesItem(code: 'SPALT', scientificName: 'Spartina alterniflora', commonName: 'Saltwater Cordgrass'),
  SpeciesItem(code: 'SPPAT', scientificName: 'Spartina patens', commonName: 'Salt Meadow Grass'),
];

Future<void> search(WidgetTester tester, String query) async {
  final plot = PlotData(transectId: 'T1', plotNumber: 1, habitatType: '', distanceAlongTransect: null, latitude: 42.7, longitude: -70.8, pinnedCodes: const ['SPALT']);
  addTearDown(plot.dispose);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: SpeciesCoverInput(
          plot: plot,
          allSpecies: species,
          onChanged: () {},
          pinnedCodes: const ['SPALT'],
          require100Percent: true,
        ),
      ),
    ),
  ));
  await tester.enterText(find.widgetWithText(TextField, 'Search to add more species...'), query);
  await tester.pumpAndSettle();
}

String titleOf(WidgetTester tester, Finder tile) => (tester.widget<ListTile>(tile).title as Text).data!;
String subtitleOf(WidgetTester tester, Finder tile) => (tester.widget<ListTile>(tile).subtitle as Text).data!;

void main() {
  testWidgets('a search result shows the scientific name first, then code and common name', (tester) async {
    await search(tester, 'meadow');

    final tile = find.byType(ListTile);
    expect(titleOf(tester, tile), 'Spartina patens');
    expect(subtitleOf(tester, tile), contains('SPPAT'));
    expect(subtitleOf(tester, tile), contains('Salt Meadow Grass'));
  });

  testWidgets('a pinned match also leads with the scientific name', (tester) async {
    await search(tester, 'SPALT');

    final tile = find.byType(ListTile).first;
    expect(titleOf(tester, tile), 'Spartina alterniflora');
    expect(subtitleOf(tester, tile), endsWith('(pinned)'));
  });
}
