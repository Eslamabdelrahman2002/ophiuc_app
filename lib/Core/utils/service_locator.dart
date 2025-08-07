// import 'package:dio/dio.dart';
// import 'package:get_it/get_it.dart';
//
// import '../../Feuatures/notification/data/repos/notification_repo.dart';
// import '../../Feuatures/profile/date/repo/appointment_repo.dart';
// import 'api_service/api_service.dart';
// import 'api_service/socket_service.dart';
//
// final getIt = GetIt.instance;
//
// void setupServiceLocator() {
//   // Register Dio
//   getIt.registerLazySingleton<Dio>(() => Dio());
//
//   // Register ApiService
//   getIt.registerLazySingleton<ApiService>(() => ApiService(getIt.get<Dio>()));
//
//   // Register Repositories
//   getIt.registerLazySingleton<NotificationRepo>(() => NotificationRepoImpl(getIt.get<ApiService>()));
//   getIt.registerLazySingleton<AppointmentRepo>(() => AppointmentRepoImpl(getIt.get<ApiService>()));
//
//   // Register SocketService
//   getIt.registerLazySingleton<SocketService>(() => SocketService()); // Register SocketService
// }
