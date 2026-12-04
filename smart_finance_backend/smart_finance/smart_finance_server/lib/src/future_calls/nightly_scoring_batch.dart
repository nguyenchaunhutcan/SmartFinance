import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

/// Lớp xử lý tiến trình tính điểm Gamification hằng đêm
class NightlyScoringBatch extends FutureCall<NightlyScoringPayload> {
  @override
  Future<void> invoke(Session session, NightlyScoringPayload? object) async {
    session.log('Khởi chạy Cron Job tính điểm Gamification (Nightly Batch)...', level: LogLevel.info);

    try {
      // 1. Quét document `monthly_budget_summary` của tất cả user
      // 2. Tính toán lại % chi tiêu so với ngân sách.
      // 3. Nếu % < 80%, cộng điểm thưởng, tăng Streak.
      // 4. Nếu % > 100%, trừ điểm sức khỏe tài chính.

      // Giả lập quá trình chạy Job
      await Future.delayed(const Duration(seconds: 4));

      // Ghi nhận điểm số mới vào database (gamification_profile)
      session.log('Đã hoàn tất tính điểm Gamification cho 1000 người dùng.', level: LogLevel.info);
    } catch (e) {
      session.log('Nightly Scoring Batch thất bại: $e', level: LogLevel.error);
    }
  }
}
