import '../../constants/species_constants.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'additional_photo.dart';
import 'not_applicable.dart';

// Mutable, unlike the persisted SpeciesObservation in vegetation_record.dart
class PlotSpeciesEntry {
  String speciesCode;
  int percentageCover;

  PlotSpeciesEntry({
    required this.speciesCode,
    required this.percentageCover,
  });
}

class PlotData {
  // Assigned once, never regenerated - the server dedupes on this
  final String localId;
  String transectId;
  int plotNumber;
  String plotId;
  bool plotIdManuallySet;
  String habitatType;
  double? distanceAlongTransect;
  double? latitude;
  double? longitude;
  double? accuracyM;
  String? locationQuality;
  int? canopyHeightCm;
  int? thatchHeightCm;
  double? elevation;
  String? notes;
  File? photoFile;
  String? photoPath;
  List<PlotSpeciesEntry> species;
  String? subclass;
  String? rtkPointNumber;
  DateTime? plotStartTime;
  DateTime? plotEndTime;
  // null until End Plot is pressed: 'ended' or 'ended_incomplete'
  String? endState;
  List<AdditionalPhoto> additionalPhotos;
  double? quadratWidthM;
  double? quadratLengthM;
  Set<String> notApplicable;
  // Kept only in memory so tapping N/A by mistake and back again does not lose the value
  final Map<String, Object> valuesBeforeNotApplicable = {};
  // Set once a check found this plot incomplete, so its empty fields show red
  bool showMissing = false;
  final TextEditingController latController;
  final TextEditingController lngController;
  final TextEditingController plotIdController;
  final TextEditingController rtkPointNumberController;
  final Map<String, TextEditingController> pinnedControllers;
  final Map<String, TextEditingController> extraControllers;

  PlotData({
    String? localId,
    required this.transectId,
    required this.plotNumber,
    this.plotId = '',
    this.plotIdManuallySet = false,
    required this.habitatType,
    required this.distanceAlongTransect,
    this.latitude,
    this.longitude,
    this.accuracyM,
    this.locationQuality,
    this.canopyHeightCm,
    this.thatchHeightCm,
    this.elevation,
    this.notes,
    this.photoFile,
    this.photoPath,
    this.species = const [],
    this.subclass,
    this.rtkPointNumber,
    this.plotStartTime,
    this.plotEndTime,
    this.endState,
    List<AdditionalPhoto>? additionalPhotos,
    this.quadratWidthM,
    this.quadratLengthM,
    Set<String>? notApplicable,
    List<String> pinnedCodes = kDefaultPinnedSpecies,
  })  : localId = localId ?? 'veg_${const Uuid().v4()}',
        additionalPhotos = additionalPhotos ?? [],
        notApplicable = notApplicable ?? {},
        latController = TextEditingController(text: latitude?.toString() ?? ''),
        lngController = TextEditingController(text: longitude?.toString() ?? ''),
        plotIdController = TextEditingController(text: plotId),
        rtkPointNumberController = TextEditingController(text: rtkPointNumber ?? ''),
        pinnedControllers = Map.fromEntries(
          pinnedCodes.map((code) {
            final existing = species.where((s) => s.speciesCode == code);
            final text = existing.isNotEmpty ? existing.first.percentageCover.toString() : '';
            return MapEntry(code, TextEditingController(text: text));
          }),
        ),
        extraControllers = Map.fromEntries(
          species
              .where((s) => !Set.from(pinnedCodes).contains(s.speciesCode))
              .map((s) => MapEntry(
                    s.speciesCode,
                    TextEditingController(text: s.percentageCover.toString()),
                  )),
        );

  // Maps a vegetation_records DB row (as loaded when resuming a draft) into
  // a PlotData. photoPath alone isn't enough for the thumbnail to render -
  // that reads photoFile, which a freshly loaded draft never had a chance to
  // set, so this resolves it from disk here.
  factory PlotData.fromDraftRow(
    Map<String, dynamic> record, {
    List<String> pinnedCodes = kDefaultPinnedSpecies,
  }) {
    List<PlotSpeciesEntry> species = [];
    if (record['species_observations'] != null) {
      final speciesJson = jsonDecode(record['species_observations'] as String) as List;
      species = speciesJson
          .map((s) => PlotSpeciesEntry(
                speciesCode: s['species_code'] as String,
                percentageCover: s['percentage_cover'] as int,
              ))
          .toList();
    }

    final photoPath = record['photo_local_path'] as String?;
    final photoFile = photoPath != null && File(photoPath).existsSync()
        ? File(photoPath)
        : null;

    return PlotData(
      localId: record['local_id'] as String?,
      transectId: record['transect_id'] as String? ?? '',
      plotNumber: record['plot_number'] as int? ?? 1,
      plotId: record['plot_id'] as String? ?? '',
      plotIdManuallySet: (record['plot_id'] as String?)?.isNotEmpty ?? false,
      habitatType: record['habitat_type'] as String? ?? '',
      distanceAlongTransect: (record['distance_along_transect_m'] as num?)?.toDouble(),
      latitude: (record['latitude'] as num?)?.toDouble(),
      longitude: (record['longitude'] as num?)?.toDouble(),
      accuracyM: (record['accuracy_m'] as num?)?.toDouble(),
      locationQuality: record['location_quality'] as String?,
      canopyHeightCm: (record['canopy_height_cm'] as num?)?.round(),
      thatchHeightCm: (record['thatch_height_cm'] as num?)?.round(),
      elevation: (record['elevation_m'] as num?)?.toDouble(),
      notes: record['notes'] as String?,
      photoPath: photoPath,
      photoFile: photoFile,
      species: species,
      subclass: record['subclass'] as String?,
      rtkPointNumber: record['rtk_point_number'] as String?,
      plotStartTime: DateTime.tryParse(record['plot_start_time'] as String? ?? ''),
      plotEndTime: DateTime.tryParse(record['plot_end_time'] as String? ?? ''),
      endState: record['plot_end_state'] as String?,
      additionalPhotos: decodeAdditionalPhotos(record['additional_photos']),
      quadratWidthM: (record['quadrat_width_m'] as num?)?.toDouble(),
      quadratLengthM: (record['quadrat_length_m'] as num?)?.toDouble(),
      notApplicable: decodeNotApplicable(record['not_applicable_fields']),
      pinnedCodes: pinnedCodes,
    );
  }

  bool get hasLocation => latitude != null && longitude != null;

  void dispose() {
    latController.dispose();
    lngController.dispose();
    plotIdController.dispose();
    rtkPointNumberController.dispose();
    for (final c in pinnedControllers.values) {
      c.dispose();
    }
    for (final c in extraControllers.values) {
      c.dispose();
    }
  }
}
