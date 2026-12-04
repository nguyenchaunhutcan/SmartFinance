# Ứng dụng Flutter

Ứng dụng Android quản lý thu chi, ngân sách và các khoản thanh toán định kỳ. Giao diện dùng tiếng Việt và hiển thị tiền theo đơn vị VND.

## Phát triển

Làm theo [hướng dẫn chạy dự án](../README.md#chạy-trên-máy) để khởi động backend và kết nối máy ảo Android.

| Thư mục | Vai trò |
| --- | --- |
| [`lib/core`](lib/core/) | Client API, dữ liệu tài chính, bộ nhớ đệm và định dạng VND |
| [`lib/modules/analytics`](lib/modules/analytics/) | Tổng quan, giao dịch, biểu đồ và hồ sơ |
| [`lib/modules/finance`](lib/modules/finance/) | Ví, ngân sách, cảnh báo và thanh toán định kỳ |
| [`test`](test/) | Kiểm thử logic, đồng bộ và giao diện |

## Kiểm thử

```powershell
flutter pub get
flutter test
```
