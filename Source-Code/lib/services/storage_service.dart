import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/civic_catalog.dart';
import '../models/document_item.dart';
import '../models/service_plan.dart';
import 'database_service.dart';

class StorageService {
  StorageService({DatabaseService? databaseService})
      : _db = databaseService ?? DatabaseService();

  final DatabaseService _db;

  static const _plansKey = 'civora_plans_v1';
  static const _docsKey = 'civora_docs_v1';
  static const _themeKey = 'civora_theme_v1';
  static const _onboardingKey = 'civora_onboarding_v1';
  static const _userEmailKey = 'civora_user_email_v1';
  static const _userNameKey = 'civora_user_name_v1';
  static const _userPhoneKey = 'civora_user_phone_v1';
  static const _remindersEnabledKey = 'civora_reminders_enabled_v1';
  static const _reminderLeadDaysKey = 'civora_reminder_lead_days_v1';

  Future<List<ServicePlan>> loadPlans() async {
    if (!kIsWeb) {
      try {
        final dbPlans = await _db.loadPlans();
        if (dbPlans.isNotEmpty) {
          return dbPlans;
        }
        final legacy = await _loadLegacyPrefsPlans();
        if (legacy.isNotEmpty) {
          await _db.saveAllPlans(legacy);
          return legacy;
        }
        final starter = _starterPlans();
        await _db.saveAllPlans(starter);
        return starter;
      } catch (_) {
        // Fall back to SharedPreferences in environments without SQLite plugin.
      }
    }

    final legacy = await _loadLegacyPrefsPlans();
    return legacy.isNotEmpty ? legacy : _starterPlans();
  }

  Future<List<ServicePlan>> _loadLegacyPrefsPlans() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_plansKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => ServicePlan.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePlans(List<ServicePlan> plans) async {
    if (!kIsWeb) {
      try {
        await _db.saveAllPlans(plans);
      } catch (_) {
        // Fall back to SharedPreferences if SQLite is unavailable.
      }
    }
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(plans.map((p) => p.toJson()).toList());
    await prefs.setString(_plansKey, encoded);
  }

  Future<List<DocumentItem>> loadDocuments() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_docsKey);
    if (raw == null || raw.isEmpty) {
      return CivicCatalog.defaultDocuments;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => DocumentItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return CivicCatalog.defaultDocuments;
    }
  }

  Future<void> saveDocuments(List<DocumentItem> docs) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(docs.map((d) => d.toJson()).toList());
    await prefs.setString(_docsKey, encoded);
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (m) => m.name == raw,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  Future<bool> loadOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  Future<void> saveOnboardingComplete(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, completed);
  }

  Future<String?> loadUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_userEmailKey);
    if (email == null || email.trim().isEmpty) return null;
    return email;
  }

  Future<void> saveUserEmail(String? email) async {
    final prefs = await SharedPreferences.getInstance();
    if (email == null || email.trim().isEmpty) {
      await prefs.remove(_userEmailKey);
    } else {
      await prefs.setString(_userEmailKey, email.trim());
    }
  }

  Future<String?> loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_userNameKey);
    if (name == null || name.trim().isEmpty) return null;
    return name;
  }

  Future<void> saveUserName(String? name) async {
    final prefs = await SharedPreferences.getInstance();
    if (name == null || name.trim().isEmpty) {
      await prefs.remove(_userNameKey);
    } else {
      await prefs.setString(_userNameKey, name.trim());
    }
  }

  Future<String?> loadUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString(_userPhoneKey);
    if (phone == null || phone.trim().isEmpty) return null;
    return phone;
  }

  Future<void> saveUserPhone(String? phone) async {
    final prefs = await SharedPreferences.getInstance();
    if (phone == null || phone.trim().isEmpty) {
      await prefs.remove(_userPhoneKey);
    } else {
      await prefs.setString(_userPhoneKey, phone.trim());
    }
  }

  Future<bool> loadRemindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_remindersEnabledKey) ?? true;
  }

  Future<void> saveRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_remindersEnabledKey, enabled);
  }

  Future<int> loadReminderLeadDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_reminderLeadDaysKey) ?? 1;
  }

  Future<void> saveReminderLeadDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_reminderLeadDaysKey, days);
  }

  List<ServicePlan> _starterPlans() {
    final passport = CivicCatalog.services.first;
    final now = DateTime.now();
    return [
      ServicePlan(
        id: 'starter_passport',
        serviceId: passport.id,
        title: passport.title,
        agency: passport.agency,
        category: passport.category,
        targetDate: now.add(const Duration(days: 14)),
        appointmentNote: 'Downtown Post Office — Window 3, 10:30 AM',
        requiredDocIds: passport.requiredDocIds,
        createdAt: now,
        steps: [
          for (var i = 0; i < passport.steps.length; i++)
            PlanStep(
              id: 'starter_step_$i',
              title: passport.steps[i],
              isCompleted: i == 0,
            ),
        ],
      ),
    ];
  }
}
