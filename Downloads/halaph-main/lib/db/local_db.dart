import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:halaph/models/plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalDb {
  LocalDb._internal();
  static final LocalDb instance = LocalDb._internal();
  bool _initialized = false;

  Box<String>? _plansBox;
  Box<String>? _favoritesBox;
  Box<String>? _authBox;
  Box<int>? _schemaBox;
  static const int _kCurrentSchemaVersion = 2;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    _plansBox = await Hive.openBox<String>('plans');
    _favoritesBox = await Hive.openBox<String>('favorites');
    _authBox = await Hive.openBox<String>('auth');
    // Initialize schema versioning for a robust, scalable DB
    _schemaBox = await Hive.openBox<int>('db_schema');
    // Run migrations if needed
    await _migrateLegacyIfNeeded();
    // Bump schema version after migrations
    await _schemaBox?.put('version', _kCurrentSchemaVersion);
    // Migrate legacy JSON data if present (Phase A -> Phase C)
    _initialized = true;
  }

  Future<void> _migrateLegacyIfNeeded() async {
    try {
      final hasPlansBox = _plansBox != null;
      if (!hasPlansBox) return;
      final hasPlans = _plansBox?.containsKey('plans') ?? false;
      if (hasPlans) return;
      final prefs = await SharedPreferences.getInstance();
      final legacy = prefs.getString('halaph_plans');
      if (legacy == null) return;
      final List legacyList = json.decode(legacy);
      final plans = legacyList.map((e) => TravelPlan.fromJson(e as Map<String, dynamic>)).toList();
      final encoded = json.encode(plans.map((p) => p.toJson()).toList());
      await _plansBox?.put('plans', encoded);
      await prefs.remove('halaph_plans');
      // Migrate favorites if present in legacy prefs
      final legacyFav = prefs.getString('halaph_favorites');
      if (legacyFav != null) {
        final List<String> favList = List<String>.from(json.decode(legacyFav));
        await _favoritesBox?.put('ids', json.encode(favList));
        await prefs.remove('halaph_favorites');
      }
      // Also migrate to per-item plan storage for production-grade schema
      await _migratePlansToPerItemIfNeeded();
    } catch (e) {
      // If migration fails, we’ll keep going with existing data
    }
  }

  Future<void> _migratePlansToPerItemIfNeeded() async {
    try {
      // If already migrated to per-item, skip
      final countStr = _plansBox?.get('plan_count');
      if (countStr != null) return;
      // If legacy plans exist, migrate to plan_<idx> entries
      final legacyPlans = _plansBox?.get('plans');
      if (legacyPlans == null) return;
      final List decoded = json.decode(legacyPlans);
      int idx = 0;
      for (final item in decoded) {
        final TravelPlan tp = TravelPlan.fromJson(item as Map<String, dynamic>);
        await _plansBox?.put('plan_$idx', json.encode(tp.toJson()));
        idx++;
      }
      await _plansBox?.put('plan_count', idx.toString());
      await _plansBox?.delete('plans');
    } catch (e) {
      // If migration fails, ignore
    }
  }

  Future<List<TravelPlan>> loadPlans() async {
    await init();
    // Prefer per-item storage if migrated
    final countStr = _plansBox?.get('plan_count');
    if (countStr != null) {
      final int count = int.tryParse(countStr) ?? 0;
      final List<TravelPlan> plans = [];
      for (int i = 0; i < count; i++) {
        final String? s = _plansBox?.get('plan_$i');
        if (s != null) {
          final Map<String, dynamic> map = json.decode(s);
          plans.add(TravelPlan.fromJson(map));
        }
      }
      return plans;
    }
    // Fallback to legacy single JSON blob
    final jsonStr = _plansBox?.get('plans');
    if (jsonStr == null) return [];
    final List decoded = json.decode(jsonStr);
    return decoded.map((e) => TravelPlan.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> savePlans(List<TravelPlan> plans) async {
    await init();
    // Persist as per-item storage for better scalability
    int idx = 0;
    for (final p in plans) {
      await _plansBox?.put('plan_$idx', json.encode(p.toJson()));
      idx++;
    }
    await _plansBox?.put('plan_count', idx.toString());
    // Remove legacy blob if present
    await _plansBox?.delete('plans');
  }

  Future<List<String>> loadFavorites() async {
    await init();
    final jsonStr = _favoritesBox?.get('ids');
    if (jsonStr == null) return [];
    return List<String>.from(json.decode(jsonStr));
  }

  Future<void> saveFavorites(List<String> ids) async {
    await init();
    await _favoritesBox?.put('ids', json.encode(ids));
  }
}
