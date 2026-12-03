import '../models/field_outing/draft_snapshot.dart' show generatePlotId;
import '../models/field_outing/not_applicable.dart';
import '../models/field_outing/plot_data.dart';

// Marking a field N/A empties it, so a value and N/A can never both be saved
void setNotApplicable(PlotData plot, String field, bool notApplicable) {
  if (!kNotApplicableFields.contains(field)) return;
  if (!notApplicable) {
    plot.notApplicable.remove(field);
    return;
  }
  plot.notApplicable.add(field);
  switch (field) {
    case naTransect:
      plot.transectId = '';
      if (!plot.plotIdManuallySet) {
        plot.plotId = generatePlotId('', plot.plotNumber);
        plot.plotIdController.text = plot.plotId;
      }
    case naDistance:
      plot.distanceAlongTransect = null;
    case naCanopyHeight:
      plot.canopyHeightCm = null;
    case naThatchHeight:
      plot.thatchHeightCm = null;
  }
}
