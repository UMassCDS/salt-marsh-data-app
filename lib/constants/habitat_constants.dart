const kHabitatOther = 'Other';

const List<String> kHabitatOptions = [
  'Low Marsh',
  'Transition',
  'High Marsh',
  'Panne',
  'Pool',
  'Ditch',
  'Upper Edge',
  'Upland',
  'Dune',
  'Phragmites',
  'Mudflat',
  kHabitatOther,
];

// A habitat typed under Other is stored as typed, so anything off the list reads back as Other
String? habitatChoiceFor(String value) {
  if (value.isEmpty) return null;
  return kHabitatOptions.contains(value) && value != kHabitatOther ? value : kHabitatOther;
}
