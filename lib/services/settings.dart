import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings extends ChangeNotifier {
  static const _kLang = 'lang';
  static const _kTextScale = 'textScale';
  static const _kTts = 'tts';
  static const _kHaptics = 'haptics';
  static const _kOnboarded = 'onboarded';
  static const _kLearned = 'learnedSigns';
  static const _kSaved = 'savedSigns';
  static const _kPracticeAttempts = 'practiceAttempts';
  static const _kPracticeCorrect = 'practiceCorrect';
  static const _kRecognitions = 'recognitions';
  static const _kRecent = 'recentActivity';

  late SharedPreferences _p;
  String lang = 'ar';
  double textScale = 1.0;
  bool tts = true;
  bool haptics = true;
  bool onboarded = false;
  Set<String> learnedSigns = {};
  List<String> savedSigns = [];
  int practiceAttempts = 0;
  int practiceCorrect = 0;
  int recognitions = 0;
  List<String> recentActivity = [];

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    lang = _p.getString(_kLang) ?? 'ar';
    textScale = _p.getDouble(_kTextScale) ?? 1.0;
    tts = _p.getBool(_kTts) ?? true;
    haptics = _p.getBool(_kHaptics) ?? true;
    onboarded = _p.getBool(_kOnboarded) ?? false;
    learnedSigns = (_p.getStringList(_kLearned) ?? []).toSet();
    savedSigns = _p.getStringList(_kSaved) ?? [];
    practiceAttempts = _p.getInt(_kPracticeAttempts) ?? 0;
    practiceCorrect = _p.getInt(_kPracticeCorrect) ?? 0;
    recognitions = _p.getInt(_kRecognitions) ?? 0;
    recentActivity = _p.getStringList(_kRecent) ?? [];
    notifyListeners();
  }

  Future<void> setLang(String v) async { lang = v; await _p.setString(_kLang, v); notifyListeners(); }
  Future<void> setTextScale(double v) async { textScale = v; await _p.setDouble(_kTextScale, v); notifyListeners(); }
  Future<void> setTts(bool v) async { tts = v; await _p.setBool(_kTts, v); notifyListeners(); }
  Future<void> setHaptics(bool v) async { haptics = v; await _p.setBool(_kHaptics, v); notifyListeners(); }
  Future<void> completeOnboarding() async { onboarded = true; await _p.setBool(_kOnboarded, true); notifyListeners(); }

  Future<void> markLearned(String key) async {
    learnedSigns.add(key);
    await _p.setStringList(_kLearned, learnedSigns.toList());
    addActivity('learned:$key');
    notifyListeners();
  }

  Future<void> toggleSaved(String key) async {
    savedSigns.contains(key) ? savedSigns.remove(key) : savedSigns.add(key);
    await _p.setStringList(_kSaved, savedSigns);
    notifyListeners();
  }

  Future<void> recordPractice(bool correct) async {
    practiceAttempts++;
    if (correct) practiceCorrect++;
    await _p.setInt(_kPracticeAttempts, practiceAttempts);
    await _p.setInt(_kPracticeCorrect, practiceCorrect);
    notifyListeners();
  }

  Future<void> recordRecognition(String key) async {
    recognitions++;
    await _p.setInt(_kRecognitions, recognitions);
    addActivity('recognized:$key');
    notifyListeners();
  }

  void addActivity(String item) {
    recentActivity.insert(0, item);
    if (recentActivity.length > 20) recentActivity = recentActivity.sublist(0, 20);
    _p.setStringList(_kRecent, recentActivity);
  }
}
