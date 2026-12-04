import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

/// Message Queue Worker: Công nhân chạy ngầm xử lý việc tạo file CSV để không làm treo UI.
/// Kế thừa FutureCall<T>, Serverpod sẽ tự động gọi hàm `invoke` khi tới giờ hoặc khi có task trong hàng đợi.
class ExportCsvCall extends FutureCall<ExportCsvPayload> {
  @override
  // Hàm invoke chứa toàn bộ logic xử lý ngầm (đọc DB, tính toán, gửi email/upload).
  Future<void> invoke(Session session, ExportCsvPayload? object) async {
    if (object == null) return;

    session.log('Bắt đầu xử lý Background Export CSV cho User: ${object.userId}, Format: ${object.format}', level: LogLevel.info);

    try {
      // 1. Quá trình đọc hàng ngàn record chi tiêu từ Database Postgres (Giả lập bằng delay).
      await Future.delayed(const Duration(seconds: 3));

      // 2. Định dạng dữ liệu thành chuỗi CSV, nén lại và upload lên S3/Firebase Storage.
      await Future.delayed(const Duration(seconds: 2));

      // session.log ghi nhật ký trực tiếp vào CSDL của Serverpod Insights, giúp bạn debug từ xa.
      session.log('Đã tạo xong báo cáo và upload thành công.', level: LogLevel.info);

      // 3. Gọi Push Notification (FCM) báo cho app Flutter biết file đã sẵn sàng để tải xuống.
    } catch (e) {
      session.log('Lỗi khi xử lý Export CSV: $e', level: LogLevel.error);
    }
  }
}
