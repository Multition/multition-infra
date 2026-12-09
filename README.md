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

## Chạy database và object storage

```bash
cp .env.example .env
docker compose -f compose.dev.yaml up -d postgres minio
```

Nếu chạy API trực tiếp trên máy, chạy migration từ API repo:

```bash
cd ../multition-api
cp .env.example .env
npm install
npm run db:generate
npm run db:migrate:prod
```

## Chạy API bằng container

```bash
docker compose -f compose.dev.yaml --profile apps up --build
```

Profile `apps` tự chạy service `migrate` trước khi Core API khởi động.

| Service | URL |
|---|---|
| Core API | `http://localhost:4000` |
| PostgreSQL | `localhost:5432` |
| MinIO API | `http://localhost:9000` |
| MinIO console | `http://localhost:9001` |

`postgres` và `minio` chạy mặc định. Dùng profile `apps` để chạy thêm migration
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

## Cloud

Blueprint `multition-api/render.yaml` khai báo NestJS Web Service và PostgreSQL 18 cùng region Singapore. Render theo dõi `main` và deploy sau CI. Bước pre-deploy áp dụng Prisma migrations, sau đó Render chờ `/ready` kiểm tra kết nối database. Blueprint dùng gói tính phí để hỗ trợ pre-deploy và phục vụ pilot ổn định.

[Kiến trúc và CI/CD Assignment 3](https://github.com/Multition/multition-docs/blob/main/architecture/assignment-3.md)

## Production boundary

- Database và object storage phải dùng managed secrets; không dùng giá trị local.
- Trong hạ tầng backend, chỉ công khai Core API.
- Ghi request ID trong log và loại trừ nội dung CV hoặc tài liệu cá nhân.
- Backup, migration, error monitoring và rollback phải được kiểm tra trước demo production.
