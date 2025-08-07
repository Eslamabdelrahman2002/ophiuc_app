part of 'auth_cubit.dart';

@immutable
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  // Changed to hold the full response data (patient and token)
  final Map<String, dynamic> responseData;

  AuthSuccess(this.responseData);
}

class AuthFailure extends AuthState {
  final String message;

  AuthFailure(this.message);
}
