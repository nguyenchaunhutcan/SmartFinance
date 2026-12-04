# SmartFinance

**Ứng dụng quản lý tài chính cá nhân bằng tiếng Việt.**

Ghi lại thu chi bằng VND, theo dõi ngân sách tháng và quản lý các khoản thanh toán định kỳ trên một ứng dụng Flutter.

[![CI](https://github.com/nguyenchaunhutcan/SmartFinance/actions/workflows/ci.yml/badge.svg)](https://github.com/nguyenchaunhutcan/SmartFinance/actions/workflows/ci.yml)

## Giao diện

<table>
  <tr>
    <th>Tổng quan</th>
    <th>Ví và ngân sách</th>
    <th>Thanh toán định kỳ</th>
  </tr>
  <tr>
    <td><img src="mockups/dashboard.png" width="220" alt="Thiết kế màn hình tổng quan thu chi và ngân sách"></td>
    <td><img src="mockups/budget.png" width="220" alt="Thiết kế màn hình ví, ngân sách và tiết kiệm làm tròn"></td>
    <td><img src="mockups/hoaDonHangThang.png" width="220" alt="Thiết kế màn hình quản lý thanh toán định kỳ"></td>
  </tr>
</table>

*Ảnh minh họa thiết kế giao diện của dự án.*

## Tính năng

- Ghi thu chi theo danh mục, đính kèm ảnh hóa đơn và xem lịch sử giao dịch.
- Đặt ngân sách tháng, cấu hình ngưỡng cảnh báo và tích lũy tiền lẻ với tính năng làm tròn chi tiêu.
- Lập lịch các khoản thanh toán định kỳ và theo dõi giao dịch phát sinh.
- Xem biểu đồ thu chi theo danh mục và khoảng thời gian, so sánh theo tháng và xuất giao dịch dưới dạng CSV.
- Đăng ký và đặt lại mật khẩu bằng mã xác thực qua email. Xem dữ liệu đã đồng bộ gần nhất khi mất kết nối.

## Kiến trúc

```mermaid
flowchart LR
    App["Flutter"] <-->|API| Server["Serverpod"]
    App --> Cache["Bộ nhớ đệm trên thiết bị"]
    Server <--> DB[("PostgreSQL")]
    Server <--> Redis[("Redis")]
    Server --> SMTP["Gmail SMTP"]
```

| Thư mục | Nội dung |
| --- | --- |
| [`smart_finance_app`](smart_finance_app/) | Giao diện Flutter, quản lý trạng thái, đồng bộ và bộ nhớ đệm |
| [`smart_finance_server`](smart_finance_backend/smart_finance/smart_finance_server/) | API Serverpod, xác thực, nghiệp vụ tài chính, migration và Docker Compose |
| [`smart_finance_client`](smart_finance_backend/smart_finance/smart_finance_client/) | Client Dart do Serverpod sinh từ giao thức API |

## Chạy trên máy

Cài **Flutter 3.44.2** (Dart 3.12.2), **Docker với Compose v2**, và **Android SDK** nếu chạy trên máy ảo Android.

```powershell
git clone https://github.com/nguyenchaunhutcan/SmartFinance.git
cd SmartFinance
```

### 1. Khởi động API

```powershell
cd smart_finance_backend/smart_finance/smart_finance_server
Copy-Item .env.example .env
```

Điền các giá trị trong `.env` theo [hướng dẫn cấu hình backend](smart_finance_backend/smart_finance/smart_finance_server/README.md#cấu-hình-môi-trường), sau đó chạy:

```powershell
docker compose up -d --build --wait
Invoke-RestMethod http://localhost:8085/
```

Docker Compose chạy Serverpod, PostgreSQL và Redis. Serverpod áp dụng migration khi khởi động.

### 2. Chạy ứng dụng Flutter

Mở terminal mới tại thư mục gốc của repo và khởi động máy ảo Android.

```powershell
cd smart_finance_app
flutter pub get
flutter devices
flutter run -d <ma-thiet-bi>
```

Thay `<ma-thiet-bi>` bằng ID từ `flutter devices`. Máy ảo Android kết nối API qua `http://10.0.2.2:8085/`. Nếu cần dùng địa chỉ khác, truyền `--dart-define=SERVER_URL=<dia-chi-api>` khi chạy Flutter.

## Kiểm thử

- [Ứng dụng Flutter](smart_finance_app/README.md#kiểm-thử) có các bài test cho giao diện, định dạng VND, đồng bộ và lưu trữ dữ liệu.
- [API Serverpod](smart_finance_backend/smart_finance/smart_finance_server/README.md#kiểm-thử) có unit test và integration test với PostgreSQL.

Giữ tệp `.env` và dữ liệu kiểm thử thực tế ở máy phát triển. Khi mở issue, hãy kèm bước tái hiện và dùng dữ liệu mẫu.

## Nhóm phát triển

Dự án học phần **CT222H** tại Trường Đại học Cần Thơ. Mã nguồn có đóng góp của **Nhựt Cần**, **Trang Minh Chánh** và **hungcb123**.
