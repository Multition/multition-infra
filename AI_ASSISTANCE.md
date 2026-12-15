# Khai báo hỗ trợ AI

Codex cập nhật `compose.dev.yaml`, workspace và script onboarding để dùng backend và PostgreSQL của phương án Assignment 3. Người phụ trách cần ghi phần đã tự triển khai, minh chứng xác minh và mức đóng góp cuối cùng theo mục 5 của đề sau khi review PR.

Codex soạn bản đầu template CloudFormation cho ECR, OIDC và quyền EC2 trong `aws/api-delivery.yaml`, cùng runbook phát hành và rollback tại `aws/README.md`. Bảo Anh chọn môi trường, rà chính sách IAM và ghi minh chứng xác minh deploy sau khi có EC2.

Codex chuẩn bị hướng dẫn cấu hình bucket CV private và smoke test với object tổng hợp tại `storage/r2.md` và `scripts/check-r2.sh`. Bảo Anh phụ trách kiểm chứng bucket và credential. Hoàng phụ trách quyền CV ở API.
