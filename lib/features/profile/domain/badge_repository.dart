import '../../../shared/domain/badge_model.dart';

abstract class BadgeRepository {
  Stream<List<BadgeModel>> watchBadges(String userId);
}
