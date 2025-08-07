import 'package:dartz/dartz.dart'; // For Either (Success or Failure)
import 'package:dio/dio.dart';
// Assuming this path is correct
import '../../../../Core/utils/api_service/api_service.dart';
import '../../../../Core/utils/failure/server_failure.dart';
import '../models/notification_model.dart';

abstract class NotificationRepo {
  Future<Either<ServerFailure, List<NotificationModel>>> fetchMyNotifications({required String token});
  Future<Either<ServerFailure, void>> markNotificationAsSeen({required int notificationId, required String token});
}

class NotificationRepoImpl implements NotificationRepo {
  final ApiService apiService;

  NotificationRepoImpl(this.apiService);

  @override
  Future<Either<ServerFailure, List<NotificationModel>>> fetchMyNotifications({required String token}) async {
    try {
      final response = await apiService.get(
        '/api/notifications/', // Endpoint for fetching user's notifications
        token: token,
      );
      if (response == null) {
        return left(ServerFailure('No notifications found or empty response.'));
      }
      // CORRECTED: Access 'notifications' list inside the 'data' map
      final List<NotificationModel> notifications = (response['data']['notifications'] as List) // <--- CHANGED THIS LINE
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return right(notifications);
    } on DioException catch (e) {
      return left(ServerFailure.fromDioException(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<ServerFailure, void>> markNotificationAsSeen({required int notificationId, required String token}) async {
    try {
      await apiService.patch(
        '/api/notifications/$notificationId/seen', // Endpoint to mark as seen
        data: {}, // PATCH request typically sends an empty body or a status
        token: token,
      );
      return right(null); // Return void on success
    } on DioException catch (e) {
      return left(ServerFailure.fromDioException(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }
}
