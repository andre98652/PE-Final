import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/activity.dart';

abstract class ActivityRepository {
  Future<List<Activity>> load();
  Future<void> save(List<Activity> activities);
}

class PreferencesActivityRepository implements ActivityRepository {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static const storageKey = 'agenda_academica.activities.v1';

  @override
  Future<List<Activity>> load() async {
    final raw = await _preferences.getString(storageKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    if (decoded['version'] != 1) {
      throw const FormatException('Versión de datos desconocida');
    }
    final activities = (decoded['activities'] as List)
        .map(
          (item) => Activity.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
    if (activities.map((item) => item.id).toSet().length != activities.length) {
      throw const FormatException('Identificadores duplicados');
    }
    return activities;
  }

  @override
  Future<void> save(List<Activity> activities) => _preferences.setString(
    storageKey,
    jsonEncode({
      'version': 1,
      'activities': activities.map((item) => item.toJson()).toList(),
    }),
  );
}
