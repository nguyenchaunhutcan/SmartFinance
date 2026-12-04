# API SmartFinance

Serverpod cung cấp xác thực qua email, quản lý giao dịch và lịch thanh toán. Dữ liệu tài chính nằm trong PostgreSQL. Ảnh hóa đơn được truy cập qua các endpoint yêu cầu xác thực.

## Cấu hình môi trường

Từ thư mục này, sao chép `.env.example` thành `.env` và thay các giá trị mẫu.

| Biến | Giá trị cần điền |
| --- | --- |
| `SERVERPOD_PASSWORD_database`, `POSTGRES_PASSWORD` | Cùng mật khẩu PostgreSQL cho môi trường phát triển |
| `SERVERPOD_PASSWORD_redis` | Mật khẩu Redis cho môi trường phát triển |
| `SERVERPOD_PASSWORD_serviceSecret`, `SERVERPOD_PASSWORD_jwtRefreshTokenHashPepper`, `SERVERPOD_PASSWORD_jwtHmacSha512PrivateKey`, `SERVERPOD_PASSWORD_emailSecretHashPepper` | Mỗi biến dùng một chuỗi ngẫu nhiên riêng, có thể tạo bằng `openssl rand -hex 32` |
| `SMTP_USERNAME`, `SMTP_APP_PASSWORD`, `SMTP_FROM_NAME` | Địa chỉ Gmail, [mật khẩu ứng dụng Gmail](https://myaccount.google.com/apppasswords) và tên người gửi |

Cấu hình `SERVERPOD_TEST_PASSWORD_*` dành cho kiểm thử. Mật khẩu PostgreSQL test phải trùng với `POSTGRES_TEST_PASSWORD`, và mật khẩu Redis test phải trùng với `REDIS_TEST_PASSWORD`.

## Chạy backend

```powershell
docker compose up -d --build --wait
Invoke-RestMethod http://localhost:8085/
```

| Cổng máy phát triển | Dịch vụ |
| --- | --- |
| `8085` | API Serverpod |
| `8086` | Serverpod Insights |
| `8087` | Web server |
| `8090` | PostgreSQL |
| `8091` | Redis |

Dùng `docker compose logs -f serverpod` để xem log khởi động và lỗi gửi email. Dùng `docker compose down` để dừng dịch vụ và giữ volume cơ sở dữ liệu.

## Kiểm thử

Chạy từ thư mục `smart_finance_server` sau khi đã cấu hình `.env`.

```powershell
dart pub get
docker compose --profile test up -d --wait postgres_test
dart run tool/run_with_env.dart --mode=test -- dart test
```

PostgreSQL test chạy tại cổng `9090`. Các bài kiểm thử xác thực qua email dùng dữ liệu mẫu hoặc thay thế lớp gửi thư.
