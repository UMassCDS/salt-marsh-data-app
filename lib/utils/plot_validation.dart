import '../constants/species_constants.dart';
import '../models/field_outing/not_applicable.dart';
import '../models/field_outing/plot_data.dart';
import '../services/protocol_service.dart';

const plotEnded = 'ended';
const plotEndedIncomplete = 'ended_incomplete';

int plotCoverTotal(PlotData plot) => plot.species
    .where((s) => !kCoverExcludedSpeciesCodes.contains(s.speciesCode))
    .fold<int>(0, (sum, s) => sum + s.percentageCover);

// field is the plot card field to jump to; label is what the crew reads
typedef MissingField = ({String field, String label});

List<String> missingPlotFields(PlotData plot, ProtocolDefinition? protocol) =>
    [for (final missing in missingPlotFieldList(plot, protocol)) missing.label];

// Mirrors what the form requires at submit; a field marked N/A counts as answered
List<MissingField> missingPlotFieldList(PlotData plot, ProtocolDefinition? protocol) {
  bool shown(String id) => !(protocol?.isFieldHidden(id) ?? false);
  final require100 = protocol?.speciesConfig.require100Percent ?? true;
  final total = plotCoverTotal(plot);
  bool na(String field) => plot.notApplicable.contains(field);
  return [
    if (shown('transect_id') && plot.transectId.trim().isEmpty && !na(naTransect)) (field: 'transectId', label: 'Transect ID'),
    if (shown('habitat_type') && plot.habitatType.isEmpty) (field: 'habitatType', label: 'Habitat type'),
    if (shown('distance_along_transect_m') && plot.distanceAlongTransect == null && !na(naDistance))
      (field: 'distanceAlongTransect', label: 'Distance along transect'),
    if (plot.latitude == 0 && plot.longitude == 0) (field: 'latitude', label: 'GPS location'),
    if (shown('canopy_height_m') && plot.canopyHeightCm == null && !na(naCanopyHeight)) (field: 'canopyHeight', label: 'Canopy height'),
    if (shown('thatch_height_m') && plot.thatchHeightCm == null && !na(naThatchHeight)) (field: 'thatchHeight', label: 'Thatch height'),
    if (plot.species.isEmpty) (field: 'species', label: 'Species cover'),
    if (plot.species.isNotEmpty && require100 && total != 100) (field: 'species', label: 'Cover adds up to $total%, not 100%'),
  ];
}

// Every press moves the end time to now; later edits never do
void endPlot(PlotData plot, DateTime now, {required bool complete}) {
  plot.plotStartTime ??= now;
  plot.plotEndTime = now;
  plot.endState = complete ? plotEnded : plotEndedIncomplete;
}

// Add Plot runs the End Plot check on this one so a plot is never left behind unended
PlotData? previousPlotToEnd(List<PlotData> plots) => plots.isNotEmpty && plots.last.endState == null ? plots.last : null;

String coverRowLabel(String code, String label) =>
    kCoverExcludedSpeciesCodes.contains(code) ? '$label (not counted in total)' : label;

String? speciesMissingMessage(PlotData plot, ProtocolDefinition? protocol) {
  for (final missing in missingPlotFieldList(plot, protocol)) {
    if (missing.field == 'species') return missing.label;
  }
  return null;
}
