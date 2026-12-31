import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/civic_catalog.dart';
import '../models/document_item.dart';
import '../models/service_plan.dart';

class StorageService {
  static const _plansKey = 'civora_plans_v1';
  static const _docsKey = 'civora_docs_v1';
  static const _themeKey = 'civora_theme_v1';
  static const _onboardingKey = 'civora_onboarding_v1';
  static const _userEmailKey = 'civora_user_email_v1';

  Future<List<ServicePlan>> loadPlans() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_plansKey);
    if (raw == null || raw.isEmpty) {
      return _starterPlans();
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => ServicePlan.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _starterPlans();
    }
  }

  Future<void> savePlans(List<ServicePlan> plans) async {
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
