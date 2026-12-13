import 'package:flutter/foundation.dart';
import 'package:pocket_khata/database/database_helper.dart';
import 'package:pocket_khata/models/settings_model.dart';

class SettingsProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  SettingsModel? _settings;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  SettingsModel? get settings => _settings;

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      _settings = await _db.getSettings();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load settings: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateOpeningBalance(int amount) async {
    if (_settings == null) return;

    if (amount < 0) {
      throw ArgumentError('Opening balance cannot be negative');
    }

    final updatedSettings = SettingsModel(
      id: _settings!.id,
      openingBalance: amount,
      currency: _settings!.currency,
    );

    await updateSettings(updatedSettings);
  }

  Future<void> updateCurrency(String currency) async {
    if (_settings == null) return;

    final updatedSettings = SettingsModel(
      id: _settings!.id,
      openingBalance: _settings!.openingBalance,
      currency: currency,
    );

    await updateSettings(updatedSettings);
  }

  Future<void> resetSettings() async {
    if (_settings == null) return;

    final defaultSettings = SettingsModel(
      id: 1,
      openingBalance: 0,
      currency: 'PKR',
    );

    await updateSettings(defaultSettings);
  }

  Future<void> updateSettings(SettingsModel updatedSettings) async {
    await _db.updateSettings(updatedSettings);
    _settings = updatedSettings;
    notifyListeners();
  }
}
