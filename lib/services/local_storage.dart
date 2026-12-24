import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/plan_model.dart';

class LocalStorage {
  static const String _key = 'architect_plans';

  static Future<List<Plan>> getPlans() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_key);
    if (jsonString == null || jsonString.isEmpty) return [];
    final List<dynamic> list = jsonDecode(jsonString);
    return list.map((e) => Plan.fromMap(e)).toList();
  }

  static Future<void> savePlan(Plan plan) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getPlans();
    existing.add(plan);
    final jsonString = jsonEncode(existing.map((e) => e.toMap()).toList());
    await prefs.setString(_key, jsonString);
  }

  static Future<void> deletePlan(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getPlans();
    existing.removeWhere((p) => p.id == id);
    final jsonString = jsonEncode(existing.map((e) => e.toMap()).toList());
    await prefs.setString(_key, jsonString);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
