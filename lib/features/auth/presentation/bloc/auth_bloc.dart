import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_usecases.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckStatusRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;
  const AuthLoginRequested({required this.username, required this.password});

  @override
  List<Object?> get props => [username, password];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthUpdateProfileRequested extends AuthEvent {
  final String fullName;
  final String phone;
  const AuthUpdateProfileRequested({
    required this.fullName,
    required this.phone,
  });

  @override
  List<Object?> get props => [fullName, phone];
}

// States
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final UserEntity user;
  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final UpdateProfileUseCase updateProfileUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
    required this.updateProfileUseCase,
  }) : super(AuthInitial()) {
    on<AuthCheckStatusRequested>((event, emit) async {
      emit(AuthLoading());
      final result = await getCurrentUserUseCase();
      result.when(
        success: (user) {
          if (user != null) {
            emit(Authenticated(user));
          } else {
            emit(Unauthenticated());
          }
        },
        failure: (_) => emit(Unauthenticated()),
      );
    });

    on<AuthLoginRequested>((event, emit) async {
      emit(AuthLoading());
      final result = await loginUseCase(
        username: event.username,
        password: event.password,
      );
      result.when(
        success: (user) => emit(Authenticated(user)),
        failure: (failure) => emit(AuthError(failure.message)),
      );
    });

    on<AuthLogoutRequested>((event, emit) async {
      emit(AuthLoading());
      await logoutUseCase();
      emit(Unauthenticated());
    });

    on<AuthUpdateProfileRequested>((event, emit) async {
      final previousState = state;
      emit(AuthLoading());
      final result = await updateProfileUseCase(
        fullName: event.fullName,
        phone: event.phone,
      );
      result.when(
        success: (user) => emit(Authenticated(user)),
        failure: (failure) {
          emit(AuthError(failure.message));
          if (previousState is Authenticated) {
            emit(previousState);
          }
        },
      );
    });
  }
}
