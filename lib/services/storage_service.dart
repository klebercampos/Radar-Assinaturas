import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/subscription_model.dart';

class StorageService {
  static const _subsKey = 'radar_subscriptions_v2';
  static const _categoriesKey = 'radar_categories_v1';
  static const _statusesKey = 'radar_statuses_v1';
  static const _profileKey = 'radar_profile_v1';
  static const _planKey = 'radar_plan_v1';
  static const _seededKey = 'radar_demo_seeded_v2';

  Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  Future<List<Subscription>> loadSubscriptions() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_subsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Subscription.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSubscriptions(List<Subscription> items) async {
    final prefs = await _prefs;
    await prefs.setString(
      _subsKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<CategoryItem>> loadCategories() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_categoriesKey);
    if (raw == null || raw.isEmpty) return CategoryItem.defaults();
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => CategoryItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCategories(List<CategoryItem> items) async {
    final prefs = await _prefs;
    await prefs.setString(
      _categoriesKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<StatusItem>> loadStatuses() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_statusesKey);
    if (raw == null || raw.isEmpty) return StatusItem.defaults();
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => StatusItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveStatuses(List<StatusItem> items) async {
    final prefs = await _prefs;
    await prefs.setString(
      _statusesKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<UserProfile> loadProfile() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return UserProfile();
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await _prefs;
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<PlanType> loadPlan() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_planKey);
    if (raw == 'premium') return PlanType.premium;
    return PlanType.free;
  }

  Future<void> savePlan(PlanType plan) async {
    final prefs = await _prefs;
    await prefs.setString(_planKey, plan.name);
  }

  Future<bool> isDemoSeeded() async {
    final prefs = await _prefs;
    return prefs.getBool(_seededKey) ?? false;
  }

  Future<void> setDemoSeeded(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_seededKey, value);
  }

  Future<String> exportBackup({
    required List<Subscription> subscriptions,
    required List<CategoryItem> categories,
    required List<StatusItem> statuses,
    required UserProfile profile,
    required PlanType plan,
  }) async {
    return jsonEncode({
      'version': 1,
      'subscriptions': subscriptions.map((e) => e.toJson()).toList(),
      'categories': categories.map((e) => e.toJson()).toList(),
      'statuses': statuses.map((e) => e.toJson()).toList(),
      'profile': profile.toJson(),
      'plan': plan.name,
    });
  }

  Future<Map<String, dynamic>?> importBackup(String raw) async {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      return data;
    } catch (_) {
      return null;
    }
  }
}
