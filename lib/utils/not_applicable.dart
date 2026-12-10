import '../models/field_outing/draft_snapshot.dart' show generatePlotId;
import '../models/field_outing/not_applicable.dart';
import '../models/field_outing/plot_data.dart';

// Marking a field N/A empties it, so a value and N/A can never both be saved
void setNotApplicable(PlotData plot, String field, bool notApplicable) {
  if (!kNotApplicableFields.contains(field)) return;
  if (!notApplicable) {
    if (plot.notApplicable.remove(field)) _restoreValue(plot, field);
    return;
  }
  if (!plot.notApplicable.add(field)) return;
  final previous = _currentValue(plot, field);
  if (previous != null) plot.valuesBeforeNotApplicable[field] = previous;
  switch (field) {
    case naTransect:
      _setTransect(plot, '');
    case naDistance:
      plot.distanceAlongTransect = null;
    case naCanopyHeight:
      plot.canopyHeightCm = null;
    case naThatchHeight:
      plot.thatchHeightCm = null;
  }
}

Object? _currentValue(PlotData plot, String field) => switch (field) {
      naTransect => plot.transectId.trim().isEmpty ? null : plot.transectId,
      naDistance => plot.distanceAlongTransect,
      naCanopyHeight => plot.canopyHeightCm,
      naThatchHeight => plot.thatchHeightCm,
      _ => null,
    };

void _restoreValue(PlotData plot, String field) {
  final previous = plot.valuesBeforeNotApplicable.remove(field);
  if (previous == null) return;
  switch (field) {
    case naTransect:
      _setTransect(plot, previous as String);
    case naDistance:
      plot.distanceAlongTransect = previous as double;
    case naCanopyHeight:
      plot.canopyHeightCm = previous as int;
    case naThatchHeight:
      plot.thatchHeightCm = previous as int;
  }
}

void _setTransect(PlotData plot, String transectId) {
  plot.transectId = transectId;
  if (!plot.plotIdManuallySet) {
    plot.plotId = generatePlotId(transectId, plot.plotNumber);
    plot.plotIdController.text = plot.plotId;
  }
}
