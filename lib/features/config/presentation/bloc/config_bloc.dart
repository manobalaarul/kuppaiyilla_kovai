import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../data/models/config_model.dart';
import '../../domain/repositories/config_repository.dart';

// Events
abstract class ConfigEvent extends Equatable {
  const ConfigEvent();
  @override
  List<Object?> get props => [];
}

class LoadConfigRequested extends ConfigEvent {}

class RefetchConfigRequested extends ConfigEvent {}

// States
abstract class ConfigState extends Equatable {
  const ConfigState();
  @override
  List<Object?> get props => [];
}

class ConfigInitial extends ConfigState {}

class ConfigLoading extends ConfigState {}

class ConfigLoaded extends ConfigState {
  final AppConfigModel config;
  final DateTime? lastSynced;
  final bool isRefetching;
  final String? feedbackMessage;

  const ConfigLoaded({
    required this.config,
    this.lastSynced,
    this.isRefetching = false,
    this.feedbackMessage,
  });

  ConfigLoaded copyWith({
    AppConfigModel? config,
    DateTime? lastSynced,
    bool? isRefetching,
    String? feedbackMessage,
  }) {
    return ConfigLoaded(
      config: config ?? this.config,
      lastSynced: lastSynced ?? this.lastSynced,
      isRefetching: isRefetching ?? this.isRefetching,
      feedbackMessage: feedbackMessage,
    );
  }

  @override
  List<Object?> get props => [
    config,
    lastSynced,
    isRefetching,
    feedbackMessage,
  ];
}

class ConfigError extends ConfigState {
  final String message;
  const ConfigError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class ConfigBloc extends Bloc<ConfigEvent, ConfigState> {
  static AppConfigModel? currentConfig;

  static ConfigStatusItem? findInspectionStatus(String key) {
    final normalized = key.toLowerCase().trim();
    final statuses = currentConfig?.inspectionStatuses ?? const [];
    for (final item in statuses) {
      if (item.key.toLowerCase().trim() == normalized) {
        return item;
      }
    }
    return null;
  }

  final ConfigRepository configRepository;

  ConfigBloc({required this.configRepository}) : super(ConfigInitial()) {
    on<LoadConfigRequested>(_onLoadConfig);
    on<RefetchConfigRequested>(_onRefetchConfig);
  }

  Future<void> _onLoadConfig(
    LoadConfigRequested event,
    Emitter<ConfigState> emit,
  ) async {
    // If we already have a loaded config, keep it
    if (state is! ConfigLoaded) {
      emit(ConfigLoading());
    }

    final result = await configRepository.fetchAndCacheConfig(
      forceRefresh: false,
    );

    if (result is Success<AppConfigModel>) {
      ConfigBloc.currentConfig = result.data;
      emit(
        ConfigLoaded(
          config: result.data,
          lastSynced: configRepository.getLastSyncedTime(),
        ),
      );
    } else if (result is FailureResult<AppConfigModel>) {
      emit(ConfigError(result.failure.message));
    }
  }

  Future<void> _onRefetchConfig(
    RefetchConfigRequested event,
    Emitter<ConfigState> emit,
  ) async {
    final currentConfig = state is ConfigLoaded
        ? (state as ConfigLoaded).config
        : null;

    if (state is ConfigLoaded) {
      emit(
        (state as ConfigLoaded).copyWith(
          isRefetching: true,
          feedbackMessage: null,
        ),
      );
    } else {
      emit(ConfigLoading());
    }

    final result = await configRepository.fetchAndCacheConfig(
      forceRefresh: true,
    );

    if (result is Success<AppConfigModel>) {
      ConfigBloc.currentConfig = result.data;
      emit(
        ConfigLoaded(
          config: result.data,
          lastSynced: configRepository.getLastSyncedTime(),
          isRefetching: false,
          feedbackMessage:
              'Configuration updated and saved to local storage successfully!',
        ),
      );
    } else if (result is FailureResult<AppConfigModel>) {
      if (currentConfig != null) {
        emit(
          ConfigLoaded(
            config: currentConfig,
            lastSynced: configRepository.getLastSyncedTime(),
            isRefetching: false,
            feedbackMessage: 'Failed to update: ${result.failure.message}',
          ),
        );
      } else {
        emit(ConfigError(result.failure.message));
      }
    }
  }
}
