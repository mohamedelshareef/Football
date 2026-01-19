import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/biometric_service.dart';

// Events
abstract class SettingsEvent {}

class LoadSettings extends SettingsEvent {}

class ToggleTheme extends SettingsEvent {} // Optional

class ChangeLocale extends SettingsEvent {
  final Locale locale;
  ChangeLocale(this.locale);
}

class ToggleBiometric extends SettingsEvent {
  final bool enabled;
  ToggleBiometric(this.enabled);
}

// State
class SettingsState {
  final Locale locale;
  final bool isBiometricEnabled;
  final bool isDarkMode; // Optional

  const SettingsState({
    required this.locale,
    this.isBiometricEnabled = false,
    this.isDarkMode = false,
  });

  SettingsState copyWith({
    Locale? locale,
    bool? isBiometricEnabled,
    bool? isDarkMode,
  }) {
    return SettingsState(
      locale: locale ?? this.locale,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}

// Bloc
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final BiometricService _biometricService;

  SettingsBloc(this._biometricService)
    : super(const SettingsState(locale: Locale('en'))) {
    on<LoadSettings>(_onLoadSettings);
    on<ChangeLocale>(_onChangeLocale);
    on<ToggleBiometric>(_onToggleBiometric);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    final isBiometric = await _biometricService.isBiometricEnabled();
    // Todo: Load locale from storage if needed
    emit(state.copyWith(isBiometricEnabled: isBiometric));
  }

  void _onChangeLocale(ChangeLocale event, Emitter<SettingsState> emit) {
    emit(state.copyWith(locale: event.locale));
    // Todo: Persist locale
  }

  Future<void> _onToggleBiometric(
    ToggleBiometric event,
    Emitter<SettingsState> emit,
  ) async {
    await _biometricService.setBiometricEnabled(event.enabled);
    emit(state.copyWith(isBiometricEnabled: event.enabled));
  }
}
