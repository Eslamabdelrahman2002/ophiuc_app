import 'package:dartz/dartz.dart';
import 'package:graduation_project/Core/utils/failure/failure.dart'; // Assuming this import path

abstract class AuthRepo {
  // Changed return type to Map<String, dynamic>
  Future<Either<Failure, Map<String, dynamic>>> login(String email, String password);
  Future<Either<Failure, Map<String, dynamic>>> signup(Map<String, dynamic> data);
}
