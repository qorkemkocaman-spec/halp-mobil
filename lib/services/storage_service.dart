import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/costumes_data.dart';

/// Halp Mobil — Çevrimdışı Kalıcı Kayıt & Çocuk İlerleme Deposu
/// - Tüm yıldızlar, isim, 6 yuvalı kostüm & Yıldız Işıltısı, oyun bölümleri ve
///   ebeveyn süre ayarları cihaz içinde güvenle saklanır.
/// - Reklam/takipçi yoktur; Ebeveyn Köşesi'nden tek dokunuşla tüm veriler silinebilir.
class HalpStorageService extends ChangeNotifier {
  HalpStorageService._internal();
  static final HalpStorageService instance = HalpStorageService._internal();

  static const _kPlayerName = 'halp_player_name';
  static const _kSoundEnabled = 'halp_sound_enabled';
  static const _kTotalStars = 'halp_total_stars';
  static const _kSpentStars = 'halp_spent_stars';
  static const _kEquipped = 'halp_equipped_v1';
  static const _kUnlockedParts = 'halp_unlocked_parts_v1';
  static const _kUpgrades = 'halp_upgrades_v1';
  static const _kDinoProgress = 'halp_dino_stars_v1';
  static const _kBoyamaDone = 'halp_boyama_done_v1';
  static const _kHafizaProgress = 'halp_hafiza_stars_v1';
  static const _kHafizaTheme = 'halp_hafiza_theme_v1';
  static const _kParentLimitMin = 'halp_parent_limit_min';
  static const _kParentMinutesToday = 'halp_parent_min_today';
  static const _kParentDate = 'halp_parent_date';

  SharedPreferences? _prefs;

  String _playerName = '';
  bool _soundEnabled = true;
  int _totalStars = 0;
  int _spentStars = 0;

  Map<String, String> _equipped = Map<String, String>.from(CostumesData.defaultEquipped);
  Set<String> _unlockedParts = Set<String>.from(CostumesData.defaultEquipped.values);
  Map<String, UpgradeLevel> _upgrades = {};

  Map<int, int> _dinoStars = {};
  Set<String> _boyamaCompleted = {};
  Map<int, int> _hafizaStars = {};
  String _hafizaTheme = 'hayvanlar';

  int _dailyLimitMinutes = 0;
  int _minutesToday = 0;
  String _lastActiveDate = '';

  String get playerName => _playerName;
  String get displayName => _playerName.trim().isEmpty ? 'Kaşif' : _playerName.trim();
  bool get soundEnabled => _soundEnabled;
  int get totalStars => _totalStars;
  int get spentStars => _spentStars;
  int get starBalance => (_totalStars - _spentStars).clamp(0, 999999);

  Map<String, String> get equipped => Map.unmodifiable(_equipped);
  Set<String> get unlockedParts => Set.unmodifiable(_unlockedParts);
  Map<String, UpgradeLevel> get upgrades => Map.unmodifiable(_upgrades);

  Map<int, int> get dinoStars => Map.unmodifiable(_dinoStars);
  Set<String> get boyamaCompleted => Set.unmodifiable(_boyamaCompleted);
  Map<int, int> get hafizaStars => Map.unmodifiable(_hafizaStars);
  String get hafizaTheme => _hafizaTheme;

  int get dailyLimitMinutes => _dailyLimitMinutes;
  int get minutesToday => _minutesToday;

  int get totalCompletedActivities =>
      _dinoStars.values.where((v) => v > 0).length +
      _boyamaCompleted.length +
      _hafizaStars.values.where((v) => v > 0).length;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromPrefs();
    notifyListeners();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  void _loadFromPrefs() {
    final p = _prefs;
    if (p == null) return;

    _playerName = p.getString(_kPlayerName) ?? '';
    _soundEnabled = p.getBool(_kSoundEnabled) ?? true;
    _totalStars = p.getInt(_kTotalStars) ?? 0;
    _spentStars = p.getInt(_kSpentStars) ?? 0;

    final eqRaw = p.getString(_kEquipped);
    if (eqRaw != null) {
      try {
        final decoded = Map<String, dynamic>.from(jsonDecode(eqRaw) as Map);
        _equipped = Map<String, String>.from(CostumesData.defaultEquipped);
        decoded.forEach((k, v) {
          if (v is String) _equipped[k] = v;
        });
      } catch (_) {}
    }

    final unlockedRaw = p.getStringList(_kUnlockedParts);
    _unlockedParts = Set<String>.from(CostumesData.defaultEquipped.values);
    if (unlockedRaw != null) {
      _unlockedParts.addAll(unlockedRaw);
    }

    final upRaw = p.getString(_kUpgrades);
    _upgrades = {};
    if (upRaw != null) {
      try {
        final decoded = Map<String, dynamic>.from(jsonDecode(upRaw) as Map);
        decoded.forEach((k, v) {
          if (v is Map) {
            _upgrades[k] = UpgradeLevel.fromJson(Map<String, dynamic>.from(v));
          }
        });
      } catch (_) {}
    }

    _dinoStars = _decodeIntMap(p.getString(_kDinoProgress));
    _boyamaCompleted = Set<String>.from(p.getStringList(_kBoyamaDone) ?? []);
    _hafizaStars = _decodeIntMap(p.getString(_kHafizaProgress));
    _hafizaTheme = p.getString(_kHafizaTheme) ?? 'hayvanlar';

    _dailyLimitMinutes = p.getInt(_kParentLimitMin) ?? 0;
    final today = _todayKey();
    _lastActiveDate = p.getString(_kParentDate) ?? today;
    _minutesToday = (_lastActiveDate == today) ? (p.getInt(_kParentMinutesToday) ?? 0) : 0;
  }

  Map<int, int> _decodeIntMap(String? raw) {
    final result = <int, int>{};
    if (raw == null || raw.isEmpty) return result;
    try {
      final decoded = jsonDecode(raw) as Map;
      decoded.forEach((k, v) {
        final key = int.tryParse(k.toString());
        final val = (v as num?)?.toInt();
        if (key != null && val != null) result[key] = val;
      });
    } catch (_) {}
    return result;
  }

  String _encodeIntMap(Map<int, int> map) {
    final out = <String, int>{};
    map.forEach((k, v) => out[k.toString()] = v);
    return jsonEncode(out);
  }

  Future<void> setPlayerName(String name) async {
    _playerName = name.trim();
    await _prefs?.setString(_kPlayerName, _playerName);
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    await _prefs?.setBool(_kSoundEnabled, enabled);
    notifyListeners();
  }

  Future<void> addStars(int amount) async {
    if (amount <= 0) return;
    _totalStars += amount;
    await _prefs?.setInt(_kTotalStars, _totalStars);
    notifyListeners();
  }

  Future<bool> spendStars(int amount) async {
    if (amount < 0 || starBalance < amount) return false;
    _spentStars += amount;
    await _prefs?.setInt(_kSpentStars, _spentStars);
    notifyListeners();
    return true;
  }

  // ===== KOSTÜM & YILDIZ IŞILTISI =====

  UpgradeLevel upgradeFor(String partId) {
    if (partId.endsWith('_klasik')) return const UpgradeLevel();
    return _upgrades[partId] ?? const UpgradeLevel();
  }

  bool isPartUnlocked(String partId) => _unlockedParts.contains(partId);

  Future<bool> unlockAndEquipPart(CostumePart part) async {
    if (!isPartUnlocked(part.id)) {
      if (starBalance < part.price) return false;
      final ok = await spendStars(part.price);
      if (!ok) return false;
      _unlockedParts.add(part.id);
      await _prefs?.setStringList(_kUnlockedParts, _unlockedParts.toList());
    }
    _equipped[part.slotId] = part.id;
    await _prefs?.setString(_kEquipped, jsonEncode(_equipped));
    notifyListeners();
    return true;
  }

  Future<void> resetSlotToClassic(String slotId) async {
    final classic = CostumesData.defaultEquipped[slotId];
    if (classic == null) return;
    _equipped[slotId] = classic;
    await _prefs?.setString(_kEquipped, jsonEncode(_equipped));
    notifyListeners();
  }

  Future<void> resetAllToClassic() async {
    _equipped = Map<String, String>.from(CostumesData.defaultEquipped);
    await _prefs?.setString(_kEquipped, jsonEncode(_equipped));
    notifyListeners();
  }

  Future<bool> equipFullSetIfUnlocked(String setId) async {
    final setParts = CostumesData.forSet(setId);
    if (setParts.isEmpty) return false;
    int missingCost = 0;
    for (final part in setParts) {
      if (!isPartUnlocked(part.id)) missingCost += part.price;
    }
    if (missingCost > starBalance) return false;
    if (missingCost > 0) {
      await spendStars(missingCost);
      for (final part in setParts) {
        _unlockedParts.add(part.id);
      }
      await _prefs?.setStringList(_kUnlockedParts, _unlockedParts.toList());
    }
    for (final part in setParts) {
      _equipped[part.slotId] = part.id;
    }
    await _prefs?.setString(_kEquipped, jsonEncode(_equipped));
    notifyListeners();
    return true;
  }

  /// Parçayı güvenli biçimde +1..+7 veya ★1..★5 Yıldız Işıltısı yükseltir (asla yanmaz).
  Future<bool> upgradePart(String partId) async {
    if (partId.endsWith('_klasik') || !isPartUnlocked(partId)) return false;
    final current = upgradeFor(partId);
    if (current.plus < 7) {
      final cost = CostumesData.normalUpgradeCosts[current.plus + 1];
      if (!await spendStars(cost)) return false;
      _upgrades[partId] = UpgradeLevel(plus: current.plus + 1, isilti: current.isilti);
    } else if (current.isilti < 5) {
      final cost = CostumesData.isiltiUpgradeCosts[current.isilti + 1];
      if (!await spendStars(cost)) return false;
      _upgrades[partId] = UpgradeLevel(plus: 7, isilti: current.isilti + 1);
    } else {
      return false;
    }
    await _saveUpgrades();
    notifyListeners();
    return true;
  }

  Future<void> _saveUpgrades() async {
    final map = <String, dynamic>{};
    _upgrades.forEach((k, v) => map[k] = v.toJson());
    await _prefs?.setString(_kUpgrades, jsonEncode(map));
  }

  // ===== OYUN İLERLEMELERİ =====

  Future<int> recordDinoLevel(int level, int stars) async {
    final clamped = stars.clamp(1, 3);
    final old = _dinoStars[level] ?? 0;
    final diff = (clamped - old).clamp(0, 3);
    if (clamped > old) {
      _dinoStars[level] = clamped;
      await _prefs?.setString(_kDinoProgress, _encodeIntMap(_dinoStars));
    }
    if (diff > 0) await addStars(diff);
    notifyListeners();
    return diff;
  }

  Future<bool> recordBoyamaPage(String pageId, int rewardStars) async {
    final isNew = pageId == 'serbest' || pageId == 'simetri' || !_boyamaCompleted.contains(pageId);
    if (pageId != 'serbest' && pageId != 'simetri' && !_boyamaCompleted.contains(pageId)) {
      _boyamaCompleted.add(pageId);
      await _prefs?.setStringList(_kBoyamaDone, _boyamaCompleted.toList());
    }
    if (isNew) {
      await addStars(rewardStars);
    }
    notifyListeners();
    return isNew;
  }

  Future<int> recordHafizaLevel(int level, int stars) async {
    final clamped = stars.clamp(1, 3);
    final old = _hafizaStars[level] ?? 0;
    final diff = (clamped - old).clamp(0, 3);
    if (clamped > old) {
      _hafizaStars[level] = clamped;
      await _prefs?.setString(_kHafizaProgress, _encodeIntMap(_hafizaStars));
    }
    if (diff > 0) await addStars(diff);
    notifyListeners();
    return diff;
  }

  Future<void> setHafizaTheme(String themeId) async {
    _hafizaTheme = themeId;
    await _prefs?.setString(_kHafizaTheme, themeId);
    notifyListeners();
  }

  // ===== EBEVEYN SÜRE KONTROLÜ & VERİ SİLME =====

  Future<void> setDailyLimitMinutes(int minutes) async {
    _dailyLimitMinutes = minutes;
    await _prefs?.setInt(_kParentLimitMin, minutes);
    notifyListeners();
  }

  Future<void> incrementActiveMinute() async {
    final today = _todayKey();
    if (_lastActiveDate != today) {
      _lastActiveDate = today;
      _minutesToday = 0;
    }
    _minutesToday += 1;
    await _prefs?.setString(_kParentDate, _lastActiveDate);
    await _prefs?.setInt(_kParentMinutesToday, _minutesToday);
    notifyListeners();
  }

  bool get isTimeLimitReached =>
      _dailyLimitMinutes > 0 && _minutesToday >= _dailyLimitMinutes;

  /// Uygulama içi hesap ve tüm yerel verileri kalıcı olarak siler (Mağaza politikası uyumlu).
  Future<void> deleteAllAccountAndData() async {
    await _prefs?.clear();
    _playerName = '';
    _soundEnabled = true;
    _totalStars = 0;
    _spentStars = 0;
    _equipped = Map<String, String>.from(CostumesData.defaultEquipped);
    _unlockedParts = Set<String>.from(CostumesData.defaultEquipped.values);
    _upgrades = {};
    _dinoStars = {};
    _boyamaCompleted = {};
    _hafizaStars = {};
    _hafizaTheme = 'hayvanlar';
    _dailyLimitMinutes = 0;
    _minutesToday = 0;
    _lastActiveDate = _todayKey();
    notifyListeners();
  }
}
