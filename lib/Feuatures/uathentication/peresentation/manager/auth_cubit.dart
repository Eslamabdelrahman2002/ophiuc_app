import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../../data/model/patient_model.dart'; // Still needed for PatientModel if used elsewhere in cubit
import '../../data/repo/auth_repo.dart'; // This is the updated interface

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo authRepo;

  AuthCubit(this.authRepo) : super(AuthInitial());

  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    // authRepo.login now returns Either<Failure, Map<String, dynamic>>
    final result = await authRepo.login(email, password);
    result.fold(
          (failure) => emit(AuthFailure(failure.message)),
      // Pass the raw response data (Map<String, dynamic>) to AuthSuccess
          (responseData) => emit(AuthSuccess(responseData)),
    );
  }

  Future<void> signup(Map<String, dynamic> data) async {
    emit(AuthLoading());
    // authRepo.signup now returns Either<Failure, Map<String, dynamic>>
    final result = await authRepo.signup(data);
    result.fold(
          (failure) => emit(AuthFailure(failure.message)),
      // Pass the raw response data (Map<String, dynamic>) to AuthSuccess
          (responseData) => emit(AuthSuccess(responseData)),
    );
  }
}
