// lib/Feuatures/notification/peresentation/view/notification_body.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:graduation_project/Feuatures/notification/peresentation/view/widget/app_bar_notification.dart';
import 'package:graduation_project/Feuatures/notification/peresentation/view/widget/container_notification.dart';

import '../../../../Core/services/auth_preferences_service.dart';
import '../../../../Core/utils/assets_images.dart';
import '../../../../Core/utils/cache_helper.dart';

import '../menager/notification_cubit.dart';


class NotificationBody extends StatefulWidget {
  const NotificationBody({super.key});

  @override
  State<NotificationBody> createState() => _NotificationBodyState();
}

class _NotificationBodyState extends State<NotificationBody> {
  bool _notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkNotificationSettingAndFetch();
    });
  }

  Future<void> _checkNotificationSettingAndFetch() async {
    _notificationsEnabled = await CacheHelper.getData(key: 'notifications_enabled') ?? false;
    print('DEBUG: Notifications enabled setting: $_notificationsEnabled');

    if (!mounted) return;

    if (_notificationsEnabled) {
      print('DEBUG: Notifications are enabled, attempting to fetch.');
      _fetchNotificationsWithTokenCheck();
    } else {
      print('DEBUG: Notifications are disabled, emitting NotificationDisabledState.');
      if (mounted) {
        context.read<NotificationCubit>().emit(const NotificationDisabledState());
      }
    }
  }

  Future<void> _fetchNotificationsWithTokenCheck() async {
    print('DEBUG: _fetchNotificationsWithTokenCheck called.');
    final String? token = await AuthPreferencesService.getUserToken();
    print('DEBUG: Token retrieved in NotificationBody: ${token != null ? "Token exists" : "Token is null"}');

    if (!mounted) {
      print('DEBUG: Widget is not mounted, _fetchNotificationsWithTokenCheck aborted.');
      return;
    }

    if (token != null) {
      print('DEBUG: Dispatching fetchMyNotifications with token.');
      if (mounted) {
        context.read<NotificationCubit>().fetchMyNotifications(token: token);
      }
    } else {
      print('DEBUG: Token is null, emitting NotificationFailure for auth directly.');
      if (mounted) {
        context.read<NotificationCubit>().emit(const NotificationFailure('Authentication required. Please log in.'));
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage(Assets.background), fit: BoxFit.cover),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const AppBarNotification(),
            const SizedBox(height: 45),
            Expanded(
              child: BlocConsumer<NotificationCubit, NotificationState>(
                listener: (context, state) async {
                  if (!mounted) return;

                  if (state is NotificationMarkAsSeenSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Notification ${state.notificationId} marked as seen!')),
                    );
                    if (mounted) {
                      await _checkNotificationSettingAndFetch();
                    }
                  } else if (state is NotificationMarkAsSeenFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to mark notification ${state.notificationId} as seen: ${state.errMessage}')),
                    );
                  } else if (state is NotificationFailure && state.errMessage == 'Authentication required. Please log in.') {
                    print('DEBUG: Listener caught auth failure state in NotificationBody.');
                  }
                },
                builder: (context, state) {
                  if (state is NotificationDisabledState) {
                    return const Center(
                      child: Text(
                        'Notifications are currently disabled in settings.',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    );
                  } else if (state is NotificationFailure && state.errMessage == 'Authentication required. Please log in.') {
                    return const Center(
                      child: Text(
                        'Please log in to view notifications.',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    );
                  } else if (state is NotificationFailure) {
                    return Center(
                      child: Text(
                        'Error: ${state.errMessage}',
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                      ),
                    );
                  } else if (state is NotificationLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is NotificationSuccess) {
                    final displayedNotifications = state.notifications;

                    if (displayedNotifications.isEmpty) {
                      return const Center(
                        child: Text(
                          'No notifications to display.',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      );
                    }

                    return ListView.separated(
                      // ADD THESE TWO PROPERTIES:
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      // End of additions
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemBuilder: (context, index) {
                        final notification = displayedNotifications[index];
                        return ContainerNotification(
                          notification: notification,
                          onTap: () async {
                            final String? token = await AuthPreferencesService.getUserToken();
                            if (token != null) {
                              if (mounted) {
                                context.read<NotificationCubit>().markNotificationAsSeen(
                                  notificationId: notification.notificationId,
                                  token: token,
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please log in to perform this action.')),
                              );
                            }
                          },
                        );
                      },
                      separatorBuilder: (context, index) => const SizedBox(height: 20),
                      itemCount: displayedNotifications.length,
                    );
                  }
                  return const Center(child: Text('Loading notifications...', style: TextStyle(color: Colors.white54)));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}