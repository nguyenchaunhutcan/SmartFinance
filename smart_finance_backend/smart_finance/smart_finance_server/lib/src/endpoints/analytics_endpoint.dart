import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class AnalyticsEndpoint extends Endpoint {
  // GHI CHÚ: Trong Serverpod, các class kế thừa từ Endpoint sẽ tự động sinh ra file API ở Flutter App.
  // Các hàm trong Endpoint bắt buộc phải trả về kiểu Future<T> và nhận tham số đầu tiên là Session.
  // Endpoint này hiện cung cấp dữ liệu giả (mock) để demo. Trên thực tế, dữ liệu phân tích
  // được tính toán cục bộ (local) trong FinanceStore trên điện thoại.
  /// Fetches the monthly analytics summary.
  Future<AnalyticsSummary> getMonthlyAnalytics(
    Session session, // Session giữ thông tin về HTTP Request, Database Connection và Log.
    String monthYear, // Tham số truyền từ Flutter lên.
    String walletType,
  ) async {
    // Giả lập thời gian trễ của mạng (Latency) để UI trên Flutter hiển thị vòng quay loading.
    await Future.delayed(const Duration(milliseconds: 300));

    return AnalyticsSummary(
      monthYear: monthYear,
      totalExpense: 12500000,
      totalIncome: 30000000,
      totalSaved: 10000000,
      totalTransactions: 45,
      topExpenseCategory: 'Ăn uống',
      categoryBreakdown: {
        'Ăn uống': 5000000,
        'Di chuyển': 2500000,
        'Mua sắm': 2000000,
        'Giải trí': 3000000,
      },
    );
  }

  /// Fetches detailed breakdown for Donut charts
  Future<Map<String, double>> getExpenseBreakdown(Session session, String monthYear) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return {
      'Ăn uống': 40.0,
      'Di chuyển': 20.0,
      'Mua sắm': 15.0,
      'Giải trí': 25.0,
    };
  }

  /// Yêu cầu xuất báo cáo CSV (Non-blocking).
  /// Quá trình gom dữ liệu và ghi file rất nặng, nếu thực hiện trực tiếp ở đây
  /// HTTP Request sẽ bị treo (timeout). Do đó, ta trả kết quả về luôn và đẩy việc tính toán vào Background.
  Future<bool> requestExportCSV(Session session, int userId, String format) async {
    // Future.microtask cho phép hệ thống lập tức thoát khỏi hàm này và trả về true cho client,
    // trong khi logic bên trong khối microtask sẽ tiếp tục chạy ngầm trên RAM của server.
    // Thực tế trong Serverpod, bạn sẽ dùng session.serverpod.futureCallWithDelay()
    // để nhét công việc vào Redis Queue đảm bảo không bị mất việc nếu server sập.
    Future.microtask(() async {
        // Thực tế sẽ gọi session.serverpod.futureCallWithDelay('exportCsvTask', payload, duration);
        session.log('Đã đẩy task Export CSV cho user $userId vào hàng đợi.');
    }).ignore();

    return true; // Tương tự HTTP 202 Accepted
  }

  /// Trình giả lập Distributed Counters cập nhật chi tiêu
  Future<void> incrementCategoryExpense(Session session, String monthYear, String category, double amount) async {
    // Logic của Distributed Counters:
    // Thay vì đọc toàn bộ hàng ngàn document chi tiêu để tính SUM,
    // Dùng cơ chế atomic increment của DB (VD: SQL UPDATE set total = total + amount)
    session.log('Đã cộng dồn $amount vào danh mục $category của tháng $monthYear');
  }
}
