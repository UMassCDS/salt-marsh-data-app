import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/models/field_outing/draft_snapshot.dart';
import 'package:mass_marsh_app/models/field_outing/not_applicable.dart';
import 'package:mass_marsh_app/models/field_outing/plot_data.dart';
import 'package:mass_marsh_app/utils/not_applicable.dart';
import 'package:mass_marsh_app/utils/plot_timing.dart';
import 'package:mass_marsh_app/utils/plot_validation.dart';

PlotData filledPlot() => PlotData(
      transectId: 'T2',
      plotNumber: 3,
      habitatType: 'High Marsh',
      distanceAlongTransect: 12.5,
      latitude: 42.1,
      longitude: -71.2,
      canopyHeightCm: 40,
      thatchHeightCm: 6,
      species: [PlotSpeciesEntry(speciesCode: 'SPALT', percentageCover: 100)],
    );

void main() {
  test('only known fields are stored, in a stable order, and bad text reads as none', () {
    expect(encodeNotApplicable({naThatchHeight, 'bogus', naCanopyHeight}), '["canopy_height_cm","thatch_height_cm"]');
    expect(encodeNotApplicable({}), isNull);
    expect(decodeNotApplicable('["thatch_height_cm","bogus"]'), {naThatchHeight});
    expect(decodeNotApplicable('not json'), isEmpty);
    expect(decodeNotApplicable(null), isEmpty);
  });

  test('marking a field N/A empties its value, and unmarking brings the typed value back', () {
    final plot = filledPlot()..plotId = generatePlotId('T2', 3);
    addTearDown(plot.dispose);

    for (final field in kNotApplicableFields) {
      setNotApplicable(plot, field, true);
    }
    expect((plot.transectId, plot.distanceAlongTransect, plot.canopyHeightCm, plot.thatchHeightCm), ('', null, null, null));
    expect(plot.notApplicable, kNotApplicableFields);

    for (final field in kNotApplicableFields) {
      setNotApplicable(plot, field, false);
    }
    expect((plot.transectId, plot.distanceAlongTransect, plot.canopyHeightCm, plot.thatchHeightCm), ('T2', 12.5, 40, 6));
    expect(plot.notApplicable, isEmpty);
    expect(plot.plotId, generatePlotId('T2', 3));
  });

  test('a field that was empty before N/A is still empty after unmarking, and a second N/A tap keeps the saved value', () {
    final plot = filledPlot()..canopyHeightCm = null;
    addTearDown(plot.dispose);

    setNotApplicable(plot, naCanopyHeight, true);
    setNotApplicable(plot, naCanopyHeight, false);
    expect(plot.canopyHeightCm, isNull);

    setNotApplicable(plot, naThatchHeight, true);
    setNotApplicable(plot, naThatchHeight, true);
    setNotApplicable(plot, naThatchHeight, false);
    expect(plot.thatchHeightCm, 6);
  });

  test('an N/A transect regenerates an automatic plot ID but keeps a typed one', () {
    final automatic = filledPlot()..plotId = 'T2_P3';
    final typed = filledPlot()
      ..plotId = 'MY-ID'
      ..plotIdManuallySet = true;
    addTearDown(automatic.dispose);
    addTearDown(typed.dispose);

    setNotApplicable(automatic, naTransect, true);
    setNotApplicable(typed, naTransect, true);

    expect(automatic.plotId, generatePlotId('', 3));
    expect(typed.plotId, 'MY-ID');
  });

  test('N/A fields survive saving a draft and opening it again, and a blank distance stays blank', () {
    final plot = filledPlot();
    addTearDown(plot.dispose);
    setNotApplicable(plot, naThatchHeight, true);
    setNotApplicable(plot, naDistance, true);

    final row = DraftSnapshot(monitoringType: 'vegetation', singleRecordLocalId: 'x', plots: [plot]).toChildRows().single;
    final reopened = PlotData.fromDraftRow(row);
    addTearDown(reopened.dispose);

    expect(row['not_applicable_fields'], '["distance_along_transect_m","thatch_height_cm"]');
    expect(reopened.notApplicable, {naThatchHeight, naDistance});
    expect(reopened.distanceAlongTransect, isNull);
  });

  test('a measured distance of 0 is kept as 0', () {
    final plot = filledPlot()..distanceAlongTransect = 0;
    addTearDown(plot.dispose);

    final row = DraftSnapshot(monitoringType: 'vegetation', singleRecordLocalId: 'x', plots: [plot]).toChildRows().single;

    expect(row['distance_along_transect_m'], 0);
    expect(missingPlotFields(plot, null), isNot(contains('Distance along transect')));
  });

  test('a field marked N/A counts as answered for End Plot', () {
    final plot = filledPlot();
    addTearDown(plot.dispose);
    for (final field in kNotApplicableFields) {
      setNotApplicable(plot, field, true);
    }

    expect(missingPlotFields(plot, null), isEmpty);
  });

  test('marking a field N/A counts as starting the plot', () {
    final plot = PlotData(transectId: '', plotNumber: 1, habitatType: '', distanceAlongTransect: null, latitude: 0, longitude: 0);
    addTearDown(plot.dispose);
    expect(plotHasEnteredData(plot), isFalse);

    setNotApplicable(plot, naThatchHeight, true);

    expect(plotHasEnteredData(plot), isTrue);
  });
}
