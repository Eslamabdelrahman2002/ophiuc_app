// lib/Core/utils/service_locator.dart
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

// Import all abstract repository interfaces
import 'package:graduation_project/Feuatures/uathentication/data/repo/auth_repo.dart';
import 'package:graduation_project/Feuatures/profile/date/repo/profile_repo.dart';
import 'package:graduation_project/Feuatures/notification/data/repos/notification_repo.dart';
import 'package:graduation_project/Feuatures/profile/date/repo/appointment_repo.dart';

// Import all concrete repository implementations
import 'package:graduation_project/Feuatures/uathentication/data/repo/auth_repo_impl.dart';
import 'package:graduation_project/Feuatures/profile/date/repo/profile_repo_impl.dart';

// Import ApiService and SocketService
import 'package:graduation_project/Core/utils/api_service/api_service.dart';
import 'package:graduation_project/Core/utils/api_service/socket_service.dart';

import '../../../Feuatures/profile/date/repo/appointment_repo_imple.dart';


final getIt = GetIt.instance;

void setupServiceLocator() {
  // Ensure GetIt is reset before re-registering if hot reload is attempted (though full restart is best)
  if (getIt.isRegistered<Dio>()) {
    getIt.reset();
  }

  // Register Dio
  getIt.registerLazySingleton<Dio>(() => Dio());

  // Register ApiService (depends on Dio)
  getIt.registerLazySingleton<ApiService>(() => ApiService(getIt.get<Dio>()));

  // Register Repositories (depend on ApiService)
  // THESE ARE THE CRUCIAL REGISTRATIONS FOR YOUR ERROR
  getIt.registerLazySingleton<AuthRepo>(() => AuthRepoImpl(getIt.get<ApiService>()));
  getIt.registerLazySingleton<ProfileRepo>(() => ProfileRepoImpl(getIt.get<ApiService>())); // <--- THIS LINE IS KEY
  getIt.registerLazySingleton<NotificationRepo>(() => NotificationRepoImpl(getIt.get<ApiService>()));
  getIt.registerLazySingleton<AppointmentRepo>(() => AppointmentRepoImpl(getIt.get<ApiService>()));

  // Register SocketService
  getIt.registerLazySingleton<SocketService>(() => SocketService());
}
