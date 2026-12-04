import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app_strings.dart';

// Events
abstract class LanguageEvent extends Equatable {
  const LanguageEvent();
  @override
  List<Object?> get props => [];
}

class ToggleLanguageEvent extends LanguageEvent {}

class ChangeLanguageEvent extends LanguageEvent {
  final AppLanguage language;
  const ChangeLanguageEvent(this.language);
  @override
  List<Object?> get props => [language];
}

// State
class LanguageState extends Equatable {
  final AppLanguage language;
  final AppStrings strings;

  LanguageState(this.language) : strings = AppStrings(language);

  @override
  List<Object?> get props => [language];
}

// Bloc
class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  LanguageBloc({AppLanguage initialLanguage = AppLanguage.english})
    : super(LanguageState(initialLanguage)) {
    on<ToggleLanguageEvent>((event, emit) {
      final newLang = state.language == AppLanguage.english
          ? AppLanguage.tamil
          : AppLanguage.english;
      emit(LanguageState(newLang));
    });

    on<ChangeLanguageEvent>((event, emit) {
      emit(LanguageState(event.language));
    });
  }
}
