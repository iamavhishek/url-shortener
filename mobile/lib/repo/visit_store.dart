import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/visit_record.dart';

/// Remembers the click counts of the last visit, for "new since last time".
class VisitStore {
  static const _key = 'visit';

  Future<VisitRecord?> read() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    return raw == null ? null : VisitRecord.tryParse(raw);
  }

  Future<void> save(VisitRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(record.toJson()));
  }
}
