import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/auth_service.dart';

// Auth State
abstract class AuthState {
  const AuthState();

  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final String userId;
  final String email;
  final String? displayName;

  const AuthAuthenticated({
    required this.userId,
    required this.email,
    this.displayName,
  });

  @override
  List<Object?> get props => [userId, email, displayName];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

// Auth Cubit
class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit(this._authService) : super(AuthInitial()) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    emit(AuthLoading());

    try {
      // Listen to the auth state changes
      _authService.authStateChanges.listen((user) {
        if (user != null) {
          emit(
            AuthAuthenticated(
              userId: user.uid,
              email: user.email ?? '',
              displayName: user.displayName,
            ),
          );
        } else {
          emit(AuthUnauthenticated());
        }
      });
    } catch (e) {
      emit(AuthError('Failed to check auth status: ${e.toString()}'));
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(AuthLoading());

    try {
      await _authService.signInWithEmailAndPassword(email, password);
      // The listener will handle state changes
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    emit(AuthLoading());

    try {
      await _authService.createUserWithEmailAndPassword(email, password, name);
      // The listener will handle state changes
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> signOut() async {
    emit(AuthLoading());

    try {
      await _authService.signOut();
      // The listener will handle state changes
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> resetPassword(String email) async {
    emit(AuthLoading());

    try {
      await _authService.resetPassword(email);
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
