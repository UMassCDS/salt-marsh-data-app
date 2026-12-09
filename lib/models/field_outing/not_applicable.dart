import 'dart:convert';

// Same ids as the upload payload keys, so the server and export can name the field
const naTransect = 'transect_id';
const naDistance = 'distance_along_transect_m';
const naCanopyHeight = 'canopy_height_cm';
const naThatchHeight = 'thatch_height_cm';
const kNotApplicableFields = {naTransect, naDistance, naCanopyHeight, naThatchHeight};

String? encodeNotApplicable(Set<String> fields) {
  final known = fields.where(kNotApplicableFields.contains).toList()..sort();
  return known.isEmpty ? null : jsonEncode(known);
}

Set<String> decodeNotApplicable(Object? stored) {
  if (stored is! String || stored.isEmpty) return {};
  try {
    final decoded = jsonDecode(stored);
    return decoded is List ? decoded.whereType<String>().where(kNotApplicableFields.contains).toSet() : {};
  } catch (_) {
    return {};
  }
}
