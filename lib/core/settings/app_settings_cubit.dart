import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../constants/hive_boxes.dart';

enum AppAppearance { light, sepia, dark }

class AppSettingsState extends Equatable {
  const AppSettingsState({
    this.appearance = AppAppearance.light,
    this.is24Hour = false,
    this.languageCode = 'en', // 'en' | 'bn' | 'ar'
    this.googleDriveEmail,
    this.autoBackup24h = false,
    this.lastBackupIso,
  });

  final AppAppearance appearance;
  final bool is24Hour;
  final String languageCode;
  final String? googleDriveEmail;
  final bool autoBackup24h;
  final String? lastBackupIso;

  Locale get locale => Locale(languageCode);
  bool get isRtl => languageCode == 'ar';
  bool get isDriveConnected =>
      googleDriveEmail != null && googleDriveEmail!.isNotEmpty;

  AppSettingsState copyWith({
    AppAppearance? appearance,
    bool? is24Hour,
    String? languageCode,
    String? googleDriveEmail,
    bool clearDriveEmail = false,
    bool? autoBackup24h,
    String? lastBackupIso,
  }) {
    return AppSettingsState(
      appearance: appearance ?? this.appearance,
      is24Hour: is24Hour ?? this.is24Hour,
      languageCode: languageCode ?? this.languageCode,
      googleDriveEmail: clearDriveEmail
          ? null
          : (googleDriveEmail ?? this.googleDriveEmail),
      autoBackup24h: autoBackup24h ?? this.autoBackup24h,
      lastBackupIso: lastBackupIso ?? this.lastBackupIso,
    );
  }

  @override
  List<Object?> get props => [
        appearance,
        is24Hour,
        languageCode,
        googleDriveEmail,
        autoBackup24h,
        lastBackupIso,
      ];
}

/// Global settings Cubit persisted in Hive `settings_box`.
/// Controls Appearance (Light/Sepia/Dark), Time Format (12h/24h), Language (EN/BN/AR),
/// and Google Drive 24-hour Auto-Backup preferences.
class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit() : super(const AppSettingsState());

  Timer? _autoBackupTimer;

  Box<dynamic> get _box => Hive.box<dynamic>(HiveBoxes.settingsBox);

  void loadSettings() {
    final appearanceName = _box.get('appearance', defaultValue: 'light') as String;
    final appearance = AppAppearance.values.firstWhere(
      (a) => a.name == appearanceName,
      orElse: () => AppAppearance.light,
    );
    final is24Hour = _box.get('is24Hour', defaultValue: false) as bool;
    final lang = _box.get('languageCode', defaultValue: 'en') as String;
    final driveEmail = _box.get('googleDriveEmail') as String?;
    final autoBackup = _box.get('autoBackup24h', defaultValue: false) as bool;
    final lastBackup = _box.get('lastBackupIso') as String?;

    emit(
      AppSettingsState(
        appearance: appearance,
        is24Hour: is24Hour,
        languageCode: lang,
        googleDriveEmail: driveEmail,
        autoBackup24h: autoBackup,
        lastBackupIso: lastBackup,
      ),
    );
    _configureAutoBackupTimer();
  }

  Future<void> setAppearance(AppAppearance appearance) async {
    await _box.put('appearance', appearance.name);
    emit(state.copyWith(appearance: appearance));
  }

  Future<void> set24Hour(bool value) async {
    await _box.put('is24Hour', value);
    emit(state.copyWith(is24Hour: value));
  }

  Future<void> setLanguage(String code) async {
    await _box.put('languageCode', code);
    emit(state.copyWith(languageCode: code));
  }

  Future<void> connectGoogleDrive(String email) async {
    await _box.put('googleDriveEmail', email);
    emit(state.copyWith(googleDriveEmail: email));
    _configureAutoBackupTimer();
  }

  Future<void> disconnectGoogleDrive() async {
    await _box.delete('googleDriveEmail');
    await _box.put('autoBackup24h', false);
    emit(state.copyWith(clearDriveEmail: true, autoBackup24h: false));
    _autoBackupTimer?.cancel();
  }

  Future<void> setAutoBackup24h(bool enabled) async {
    await _box.put('autoBackup24h', enabled);
    emit(state.copyWith(autoBackup24h: enabled));
    _configureAutoBackupTimer();
  }

  Future<void> recordBackupNow() async {
    final nowIso = DateTime.now().toIso8601String();
    await _box.put('lastBackupIso', nowIso);
    emit(state.copyWith(lastBackupIso: nowIso));
  }

  void _configureAutoBackupTimer() {
    _autoBackupTimer?.cancel();
    if (state.autoBackup24h && state.isDriveConnected) {
      _autoBackupTimer = Timer.periodic(
        const Duration(hours: 24),
        (_) => recordBackupNow(),
      );
    }
  }

  @override
  Future<void> close() {
    _autoBackupTimer?.cancel();
    return super.close();
  }
}
