// The server clamps to its own EMBARGO_MONTHS, so this only decides what the crew sees before upload
const kEmbargoMonths = 12;

String oneYearEmbargo(DateTime today) {
  final lastDay = DateTime(today.year, today.month + kEmbargoMonths + 1, 0).day;
  final target = DateTime(today.year, today.month + kEmbargoMonths, today.day > lastDay ? lastDay : today.day);
  return target.toIso8601String().substring(0, 10);
}
