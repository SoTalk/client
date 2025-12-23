import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/notification_settings.dart';
import '../repositories/notification_repository.dart';

/// Use case to get notification settings
@injectable
class GetNotificationSettings {
  final NotificationRepository repository;

  GetNotificationSettings(this.repository);

  Future<Either<Failure, NotificationSettings>> call() async {
    return await repository.getSettings();
  }
}
