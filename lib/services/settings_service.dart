import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan batas anggaran bulanan (data kecil) di shared_preferences.
class SettingsService {
  static const _budgetKey = 'monthly_budget';

  Future<int> getBudget() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_budgetKey) ?? 0;
  }

  Future<void> setBudget(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_budgetKey, value);
  }
}
