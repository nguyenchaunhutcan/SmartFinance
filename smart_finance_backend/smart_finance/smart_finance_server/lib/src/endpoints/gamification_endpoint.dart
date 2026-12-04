import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class GamificationEndpoint extends Endpoint {
  /// Fetches the user's gamification profile (score, level, streak).
  Future<GamificationProfile> getUserProfile(Session session, int userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return GamificationProfile(
      userId: userId,
      financialScore: 750,
      level: 10,
      currentStreak: 15,
      longestStreak: 30,
      lastSyncDate: DateTime.now(),
    );
  }

  /// Fetches the list of badges earned by the user.
  Future<List<UserBadge>> getUnlockedBadges(Session session, int userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      UserBadge(
        userId: userId,
        badgeId: 'SAVER_PRO',
        badgeName: 'Siêu Tiết Kiệm',
        iconUrl: 'saver_icon.png',
        earnedDate: DateTime.now().subtract(const Duration(days: 10)),
        description: 'Tiết kiệm được 20% thu nhập trong tháng.',
      ),
      UserBadge(
        userId: userId,
        badgeId: 'STREAK_10',
        badgeName: 'Bền Bỉ 10 Ngày',
        iconUrl: 'streak_icon.png',
        earnedDate: DateTime.now().subtract(const Duration(days: 5)),
        description: 'Không vượt ngân sách 10 ngày liên tiếp.',
      ),
    ];
  }
}
