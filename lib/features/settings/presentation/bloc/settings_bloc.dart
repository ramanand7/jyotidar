import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends Equatable {
  final String languageCode;
  final String? rashiId;
  final String? userName;
  final bool notificationsEnabled;
  final String themeMode; // 'light', 'dark', 'system'

  const AppSettings({
    this.languageCode = 'hi',
    this.rashiId,
    this.userName,
    this.notificationsEnabled = true,
    this.themeMode = 'light',
  });

  AppSettings copyWith({
    String? languageCode,
    String? rashiId,
    String? userName,
    bool? notificationsEnabled,
    String? themeMode,
  }) =>
      AppSettings(
        languageCode: languageCode ?? this.languageCode,
        rashiId: rashiId ?? this.rashiId,
        userName: userName ?? this.userName,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        themeMode: themeMode ?? this.themeMode,
      );

  bool get isHindi => languageCode == 'hi';

  @override
  List<Object?> get props => [languageCode, rashiId, userName, notificationsEnabled, themeMode];
}

// ── Events ──
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class SettingsLoadEvent extends SettingsEvent {
  const SettingsLoadEvent();
}

class SettingsChangeLanguageEvent extends SettingsEvent {
  final String code;
  const SettingsChangeLanguageEvent(this.code);
  @override
  List<Object?> get props => [code];
}

class SettingsSetRashiEvent extends SettingsEvent {
  final String rashiId;
  const SettingsSetRashiEvent(this.rashiId);
  @override
  List<Object?> get props => [rashiId];
}

class SettingsSetUserNameEvent extends SettingsEvent {
  final String name;
  const SettingsSetUserNameEvent(this.name);
  @override
  List<Object?> get props => [name];
}

class SettingsChangeThemeEvent extends SettingsEvent {
  final String themeMode;
  const SettingsChangeThemeEvent(this.themeMode);
  @override
  List<Object?> get props => [themeMode];
}

// ── States ──
abstract class SettingsState extends Equatable {
  const SettingsState();
  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

class SettingsLoaded extends SettingsState {
  final AppSettings settings;
  const SettingsLoaded(this.settings);
  @override
  List<Object?> get props => [settings];
}

// ── Bloc ──
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SharedPreferences _prefs;
  AppSettings _settings = const AppSettings();

  SettingsBloc(this._prefs) : super(const SettingsInitial()) {
    on<SettingsLoadEvent>(_onLoad);
    on<SettingsChangeLanguageEvent>(_onChangeLanguage);
    on<SettingsSetRashiEvent>(_onSetRashi);
    on<SettingsSetUserNameEvent>(_onSetUserName);
    on<SettingsChangeThemeEvent>(_onChangeTheme);
  }

  void _onLoad(SettingsLoadEvent event, Emitter<SettingsState> emit) {
    _settings = AppSettings(
      languageCode: _prefs.getString('language_code') ?? 'hi',
      rashiId: _prefs.getString('user_rashi_id'),
      userName: _prefs.getString('user_name'),
      notificationsEnabled: _prefs.getBool('notifications_enabled') ?? true,
      themeMode: _prefs.getString('theme_mode') ?? 'light',
    );
    emit(SettingsLoaded(_settings));
  }

  void _onChangeLanguage(SettingsChangeLanguageEvent event, Emitter<SettingsState> emit) {
    _settings = _settings.copyWith(languageCode: event.code);
    _prefs.setString('language_code', event.code);
    emit(SettingsLoaded(_settings));
  }

  void _onSetRashi(SettingsSetRashiEvent event, Emitter<SettingsState> emit) {
    _settings = _settings.copyWith(rashiId: event.rashiId);
    _prefs.setString('user_rashi_id', event.rashiId);
    emit(SettingsLoaded(_settings));
  }

  void _onSetUserName(SettingsSetUserNameEvent event, Emitter<SettingsState> emit) {
    _settings = _settings.copyWith(userName: event.name);
    _prefs.setString('user_name', event.name);
    emit(SettingsLoaded(_settings));
  }

  void _onChangeTheme(SettingsChangeThemeEvent event, Emitter<SettingsState> emit) {
    _settings = _settings.copyWith(themeMode: event.themeMode);
    _prefs.setString('theme_mode', event.themeMode);
    emit(SettingsLoaded(_settings));
  }
}
