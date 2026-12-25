# Khai báo hỗ trợ AI

## Tuyên bố Assignment 3

Số hạng mục theo bản khai báo v1 của nhóm Cyberware. Nhật ký bên dưới ghi phạm vi mã nguồn và kiểm chứng của repo. [Khai báo toàn nhóm](https://github.com/Multition/multition-docs/blob/main/AI_ASSISTANCE.md)

| Hạng mục | Công cụ và mức | Đóng góp của AI | Người phụ trách và phần xác minh |
| --- | --- | --- | --- |
| 10. Hạ tầng, phát hành và giám sát | Codex — L1 | Soạn cấu hình build, triển khai và giám sát, hỗ trợ viết hướng dẫn vận hành và khôi phục. | Bảo Anh chọn môi trường, rà cấu hình và tổ chức phát hành. Nhóm xác nhận API chạy và APK nâng cấp, giữ phiên, tải dữ liệu trên Android 13. |

Trong module lưu trữ CV, phần tài liệu và script smoke test thuộc hạng mục hạ tầng. Thiết kế và kiểm thử phân quyền CV ở backend thuộc hạng mục hồ sơ và CV riêng tư.

## Nhật ký hỗ trợ theo đợt

Codex cập nhật `compose.dev.yaml`, workspace và script onboarding để dùng backend và PostgreSQL của Assignment 3. Bảo Anh chọn môi trường và rà cấu hình theo hạng mục 10. [Kết quả phát hành và vận hành](https://github.com/Multition/multition-docs/blob/main/development/assignment-3-pilot.md#minh-chứng-vận-hành-sau-phát-hành)

Codex soạn bản đầu template CloudFormation cho ECR, OIDC và quyền EC2 trong `aws/api-delivery.yaml`, cùng runbook phát hành và rollback tại `aws/README.md`. Bảo Anh chọn môi trường, rà chính sách IAM và ghi minh chứng xác minh deploy sau khi có EC2.

Codex chuẩn bị hướng dẫn cấu hình bucket CV private và smoke test với object tổng hợp tại `storage/r2.md` và `scripts/check-r2.sh`. Bảo Anh phụ trách kiểm chứng bucket và credential. Hoàng phụ trách quyền CV ở API.
