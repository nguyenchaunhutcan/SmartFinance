# Serverpod workspace

| Package | Vai trò |
| --- | --- |
| [`smart_finance_server`](smart_finance_server/) | API, nghiệp vụ tài chính, migration PostgreSQL và kiểm thử |
| [`smart_finance_client`](smart_finance_client/) | Client Dart do Serverpod sinh, được [ứng dụng Flutter](../../smart_finance_app/) dùng qua path dependency |

Cài các gói của workspace bằng `dart pub get`. Khi thay đổi endpoint hoặc giao thức, dùng đúng phiên bản Serverpod CLI của dự án và chạy lệnh sinh mã từ thư mục server.

```powershell
dart pub global activate serverpod_cli 3.4.11
cd smart_finance_server
dart pub global run serverpod_cli:serverpod generate
```
