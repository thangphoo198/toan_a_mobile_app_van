import 'package:flutter/material.dart';

import '../services/prefs_service.dart';

class LanguageProvider extends ChangeNotifier {
  LanguageProvider({required this.prefs}) {
    ready = _load();
  }

  final PrefsService prefs;
  late final Future<void> ready;
  String _code = 'vi';
  String get code => _code;
  bool get isEnglish => _code == 'en';
  int _revision = 0;

  Future<void> _load() async {
    final revision = _revision;
    final saved = await prefs.getLanguageCode();
    if (revision != _revision) return;
    _code = saved == 'en' ? 'en' : 'vi';
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (code != 'vi' && code != 'en') return;
    _revision++;
    _code = code;
    notifyListeners();
    await prefs.setLanguageCode(code);
  }
}
