import '../models/report.dart';
import 'format.dart';

String reportCsv(Report report) {
  final rows = <List<Object>>[
    ['Metric', 'Label', 'Clicks'],
  ];
  for (var i = 0; i < report.daily.length; i++) {
    final date = dateAt(report.start, i).toUtc().toIso8601String();
    rows.add(['UTC day', date.substring(0, 10), report.daily[i]]);
  }
  for (final entry in report.breakdown.entries) {
    final key = entry.key;
    final title = titles[key];
    if (title == null) continue;
    for (final item in entry.value) {
      rows.add([title, nameFor(key, item.name), item.count]);
    }
  }

  String cell(Object value) {
    var text = value.toString();
    if (RegExp(r'^\s*[=+@-]').hasMatch(text)) text = "'$text";
    return '"${text.replaceAll('"', '""')}"';
  }

  return rows.map((row) => row.map(cell).join(',')).join('\r\n');
}
