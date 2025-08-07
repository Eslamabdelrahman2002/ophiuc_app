// lib/Feuatures/notification/peresentation/menager/notification_state.dart
part of 'notification_cubit.dart'; // This line is crucial for bloc

@immutable // Mark states as immutable for better performance and consistency
abstract class NotificationState {
  const NotificationState();
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationSuccess extends NotificationState {
  final List<NotificationModel> notifications;

  const NotificationSuccess({required this.notifications});

  @override
  List<Object?> get props => [notifications]; // Add props for equatable if using
}

class NotificationFailure extends NotificationState {
  final String errMessage;

  const NotificationFailure(this.errMessage);

  @override
  List<Object?> get props => [errMessage];
}

class NotificationMarkAsSeenLoading extends NotificationState {
  final int notificationId; // Can include ID to indicate which one is loading

  const NotificationMarkAsSeenLoading({required this.notificationId});

  @override
  List<Object?> get props => [notificationId];
}

class NotificationMarkAsSeenSuccess extends NotificationState {
  final int notificationId;

  const NotificationMarkAsSeenSuccess({required this.notificationId});

  @override
  List<Object?> get props => [notificationId];
}

class NotificationMarkAsSeenFailure extends NotificationState {
  final int notificationId;
  final String errMessage;

  const NotificationMarkAsSeenFailure({required this.notificationId, required this.errMessage});

  @override
  List<Object?> get props => [notificationId, errMessage];
}

// State for when notifications are disabled by the user from settings
class NotificationDisabledState extends NotificationState {
  const NotificationDisabledState();
}