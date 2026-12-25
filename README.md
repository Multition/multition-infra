# Multition Infrastructure

Local infrastructure và deployment foundation cho toàn bộ Multition workspace.
Repo này không chứa application business logic hoặc secret thật.

## Yêu cầu layout

```text
workspace/
├── multition-api/
├── multition-infra/
├── multition-mobile/
├── multition-web/
└── multition-docs/
```

## Chạy PostgreSQL local

```bash
cp .env.example .env
docker compose -f compose.dev.yaml up -d postgres
```

Nếu chạy API trực tiếp trên máy, chạy migration từ API repo:

```bash
cd ../multition-api
cp .env.example .env
npm ci
npm run db:generate
npm run db:migrate:prod
```

## Chạy API bằng container

```bash
docker compose -f compose.dev.yaml --profile apps up --build
```

Profile `apps` tự chạy service `migrate` trước khi API khởi động.
Khi kiểm thử đăng nhập, đặt `SUPABASE_URL` và `ADMIN_USER_IDS` trong `.env` của repo infra để Compose truyền vào service API. Mobile dùng cùng project Supabase.

Để thử upload và chia sẻ CV, điền bốn biến `R2_*` trong `.env` của repo infra bằng cấu hình bucket dev/test. Có thể để trống các biến này khi thử các luồng khác. [Cấu hình kho CV riêng tư](storage/r2.md)

| Service | URL |
|---|---|
| Core API | `http://localhost:4000` |
| PostgreSQL | `localhost:5432` |

`postgres` chạy mặc định. Dùng profile `apps` để chạy thêm migration
và API bằng Docker. Khi cần hot reload, chạy API trực tiếp theo README của repo.

## Clone toàn bộ workspace

Clone repo này trước, rồi dùng:

```bash
./scripts/clone-all.sh
```

Script mặc định clone từ https://github.com/Multition bằng HTTPS. Có thể đặt
`MULTITION_GITHUB_ORG` nếu dùng một organization khác. Các repo còn lại được
clone thành sibling directories, không tạo parent Git repo.

Sau khi clone xong, mở `Multition.code-workspace` trong repo này để thấy cả năm
repo trong cùng một cửa sổ VS Code.

Hướng dẫn cài đặt và cộng tác: [Developer onboarding](https://github.com/Multition/multition-docs/blob/main/development/onboarding.md).
OpenAPI và công cụ đồng bộ type nằm trong `multition-api/openapi/`.

## Kế hoạch cloud

Trần Nhật Bảo Anh phụ trách OAuth, hạ tầng, landing page, CI/CD, tích hợp source và release. Trương Hữu Quốc bàn giao Prisma migrations và seed trong repo API. [Phân công Assignment 3](https://github.com/Multition/multition-docs/blob/main/development/assignment-3-handoff.md)

- Backend NestJS chạy bằng Docker trên AWS EC2. GitHub Actions kiểm tra, build image lên ECR rồi triển khai bằng AWS Systems Manager.
- Supabase cung cấp Google OAuth và PostgreSQL. Cloudflare R2 là kho CV riêng tư. Có thể dùng Cloudflare Tunnel cho hostname HTTPS của API khi domain đã được chọn.
- Landing page Assignment 3 build và phát hành độc lập trên Cloudflare Workers Static Assets. Docker Compose trong repo này phục vụ phát triển local.

[Triển khai API lên EC2](aws/README.md) · [Kho CV riêng tư](storage/r2.md) · [Kiến trúc và CI/CD Assignment 3](https://github.com/Multition/multition-docs/blob/main/architecture/assignment-3.md)

[Khai báo AI của hạ tầng](AI_ASSISTANCE.md) · [Minh chứng vận hành](https://github.com/Multition/multition-docs/blob/main/development/assignment-3-pilot.md#minh-chứng-vận-hành-sau-phát-hành)

## Production boundary

- Cấu hình secret Supabase và R2 trong môi trường backend.
- Mở API qua HTTPS. Quyền xem CV được backend kiểm tra theo đơn ứng tuyển.
- Ghi request ID trong log và loại trừ nội dung CV hoặc tài liệu cá nhân.
- Kiểm tra migration, monitoring và rollback trước pilot.
