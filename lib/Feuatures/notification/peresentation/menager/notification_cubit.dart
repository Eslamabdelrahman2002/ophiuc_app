// lib/Feuatures/notification/peresentation/menager/notification_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../data/models/notification_model.dart';
import '../../data/repos/notification_repo.dart';
// Assuming NotificationModel is here

part 'notification_state.dart'; // Ensure this part directive is correct

class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepo notificationRepo;

  NotificationCubit(this.notificationRepo) : super(NotificationInitial());

  Future<void> fetchMyNotifications({required String token}) async {
    // REMOVE THIS BLOCK: The UI (NotificationBody) should control when to call this.
    // if (state is NotificationDisabledState) {
    //   print('DEBUG: Not fetching notifications because they are disabled.');
    //   return;
    // }

    emit(NotificationLoading());
    final result = await notificationRepo.fetchMyNotifications(token: token);
    result.fold(
          (failure) => emit(NotificationFailure(failure.errorMessage)),
          (notifications) => emit(NotificationSuccess(notifications: notifications)),
    );
  }

  Future<void> markNotificationAsSeen({required int notificationId, required String token}) async {
    final result = await notificationRepo.markNotificationAsSeen(notificationId: notificationId, token: token);
    result.fold(
          (failure) => emit(NotificationMarkAsSeenFailure(notificationId: notificationId, errMessage: failure.errorMessage)),
          (_) => emit(NotificationMarkAsSeenSuccess(notificationId: notificationId)),
    );
  }

  // Keep these methods if you want the cubit to be able to *directly* transition
  // to these states, but typically the UI layer decides to *emit* them
  // based on its own checks (like the CacheHelper value).
  void setNotificationsDisabled() {
    emit(const NotificationDisabledState());
  }

  // This method name implies it will fetch, but it just sets state.
  // It's better to let the UI call fetchMyNotifications directly after setting enabled.
  void setNotificationsEnabled() { // Renamed for clarity, it just changes state
    emit(NotificationInitial()); // Or whatever state indicates it's ready to fetch
  }
}