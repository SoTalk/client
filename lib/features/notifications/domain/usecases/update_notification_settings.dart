import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/notification_settings.dart';
import '../repositories/notification_repository.dart';

/// Use case to update notification settings
@injectable
class UpdateNotificationSettings {
  final NotificationRepository repository;

  UpdateNotificationSettings(this.repository);

  Future<Either<Failure, NotificationSettings>> call({
    bool? messagesEnabled,
    bool? groupsEnabled,
    bool? channelsEnabled,
    bool? paymentsEnabled,
    bool? mentionsEnabled,
    bool? reactionsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) async {
    return await repository.updateSettings(
      messagesEnabled: messagesEnabled,
      groupsEnabled: groupsEnabled,
      channelsEnabled: channelsEnabled,
      paymentsEnabled: paymentsEnabled,
      mentionsEnabled: mentionsEnabled,
      reactionsEnabled: reactionsEnabled,
      soundEnabled: soundEnabled,
      vibrationEnabled: vibrationEnabled,
    );
  }
}
