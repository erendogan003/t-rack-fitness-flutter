import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyIsFirstTime = 'isFirstTime';
  static const String _keyGender = 'gender';
  static const String _keyWeight = 'weight';
  static const String _keyHeight = 'height';
  static const String _keyWater = 'water';
  static const String _keyCalories = 'calories';
  static const String _keyWaterDate = 'waterDate';
  static const String _keyHistory = 'history_list';
  static const String _keyWeightHistory = 'weight_history';

  static Future<void> saveOnboardingData(String gender, double weight, double height) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGender, gender);
    await prefs.setDouble(_keyWeight, weight);
    await prefs.setDouble(_keyHeight, height);
    await prefs.setBool(_keyIsFirstTime, false);

    await saveWeight(weight);
  }

  static Future<bool> isFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsFirstTime) ?? true;
  }

  static Future<void> saveWeight(double weight) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(_keyWeight, weight);

    List<String> history = prefs.getStringList(_keyWeightHistory) ?? [];
    String today = DateTime.now().toIso8601String().split('T')[0];


    history.removeWhere((element) => element.startsWith(today));


    history.add("$today:$weight");

    await prefs.setStringList(_keyWeightHistory, history);
  }


  static Future<List<String>> getWeightHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyWeightHistory) ?? [];
  }


  static Future<void> saveDailyProgress(int water, int calories) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyWater, water);
    await prefs.setInt(_keyCalories, calories);
    await prefs.setString(_keyWaterDate, DateTime.now().toIso8601String().split('T')[0]);
  }

  static Future<Map<String, dynamic>> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];
    String? savedDate = prefs.getString(_keyWaterDate);

    int water = 0;
    int calories = 0;

    if (savedDate != null && savedDate != today) {
      int oldWater = prefs.getInt(_keyWater) ?? 0;
      int oldCalories = prefs.getInt(_keyCalories) ?? 0;

      if (oldWater > 0 || oldCalories > 0) {
        List<String> history = prefs.getStringList(_keyHistory) ?? [];
        history.add("$savedDate:$oldWater:$oldCalories");
        await prefs.setStringList(_keyHistory, history);
      }
      await prefs.setString(_keyWaterDate, today);
      await prefs.setInt(_keyWater, 0);
      await prefs.setInt(_keyCalories, 0);
    } else {
      water = prefs.getInt(_keyWater) ?? 0;
      calories = prefs.getInt(_keyCalories) ?? 0;
    }

    return {
      'gender': prefs.getString(_keyGender) ?? 'Male',
      'weight': prefs.getDouble(_keyWeight) ?? 70.0,
      'height': prefs.getDouble(_keyHeight) ?? 170.0,
      'water': water,
      'calories': calories,
    };
  }

  static Future<List<String>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyHistory) ?? [];
  }
}