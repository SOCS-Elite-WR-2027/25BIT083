String formatShortDate(DateTime d) {
  final local = d.toLocal();
  final m = local.month.toString().padLeft(2, "0");
  final day = local.day.toString().padLeft(2, "0");
  final h = local.hour.toString().padLeft(2, "0");
  final min = local.minute.toString().padLeft(2, "0");
  return "${local.year}-$m-$day $h:$min";
}
