# Phát hành API lên EC2

[Workflow CI/CD](https://github.com/Multition/multition-api/actions/workflows/ci.yml) kiểm tra OpenAPI, TypeScript, test và build. Job `images` build runtime và migration image rồi chạy cả hai với PostgreSQL tách biệt. Khi bật deploy, job `deploy` nạp đúng image đã kiểm tra, dùng GitHub OIDC để đẩy hai tag bất biến lên ECR và gửi lệnh qua SSM. Tag runtime là commit SHA, tag migration là `migrate-<sha>`.

## Chuẩn bị môi trường lần đầu

1. Chọn EC2 Linux x86-64 dành riêng cho Multition trong region đã thống nhất. Máy cần Docker, AWS CLI, SSM Agent, Bash, `flock` và `curl`, cùng kết nối đi ra tới các dịch vụ AWS và Supabase.
2. Dùng OIDC provider GitHub của tài khoản AWS với audience `sts.amazonaws.com`. Xác định `sub` chính xác của `Multition/multition-api` trên nhánh `main`. Với immutable subject, chèn ID tổ chức và repo vào `repo:Multition@<org-id>/multition-api@<repo-id>:ref:refs/heads/main`. [Cấu hình GitHub OIDC cho AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws)
3. Từ repo infra, đặt `AWS_REGION`, `EC2_INSTANCE_ID` và `GITHUB_OIDC_SUBJECT` theo môi trường đã chọn rồi tạo stack. Gắn instance profile từ output `ApiInstanceProfileName` vào EC2 và xác nhận máy báo `Online` trong Systems Manager.
4. Tạo `/etc/multition/api.env` và `/etc/multition/migrate.env` trên EC2, owner `root` và quyền `0600`. Runtime dùng `DATABASE_URL`, `SUPABASE_URL`, `ADMIN_USER_IDS`, `CORS_ORIGIN` và các biến R2 khi module CV đã sẵn sàng. Migration chỉ cần `DATABASE_URL` với quyền áp dụng schema. Dùng PostgreSQL Session pooler của Supabase khi máy kết nối bằng IPv4, xác minh TLS và dùng database dành cho Multition.
5. Trỏ hostname HTTPS của API tới `http://127.0.0.1:4000` bằng Cloudflare Tunnel. Chạy `cloudflared` trên cùng máy EC2. Giữ cổng 4000 ở loopback và cấp quyền truy cập công khai cho đúng hostname API.

```bash
aws cloudformation deploy --region "${AWS_REGION:?}" \
  --stack-name multition-api-delivery --template-file aws/api-delivery.yaml \
  --capabilities CAPABILITY_IAM \
  --parameter-overrides "ApiInstanceId=${EC2_INSTANCE_ID:?}" "GitHubOidcSubject=${GITHUB_OIDC_SUBJECT:?}"
```

## Biến GitHub Actions ở repo `multition-api`

| Biến | Giá trị |
| --- | --- |
| `AWS_REGION` | Region của EC2 và ECR |
| `AWS_DEPLOY_ROLE_ARN` | Output `GitHubDeployRoleArn` |
| `ECR_REPOSITORY` | Output `ApiRepositoryName` |
| `EC2_INSTANCE_ID` | ID máy Multition đã kiểm tra SSM |
| `API_BASE_URL` | HTTPS origin của API, ví dụ `https://api.example.com` |
| `API_DEPLOY_ENABLED` | Đặt `true` sau khi hoàn thành các bước trên |

Merge vào `main` để phát hành hoặc chạy lại workflow **CI** trên `main` cho lần đầu. Workflow lưu commit SHA và SSM command ID. Trên HTTPS, xác nhận `/health`, `/ready` và `/api-docs` đều trả `200`. Hai endpoint đầu trả header `X-Multition-Revision` là commit của container. Header `X-Request-ID` giúp đối chiếu request với log JSON trên EC2.

```bash
curl --fail --include "${API_BASE_URL}/health"
curl --fail --include "${API_BASE_URL}/ready"
curl --fail --output /dev/null "${API_BASE_URL}/api-docs"
```

## Migration và khôi phục

- EC2 chạy migration image trước khi đổi container. Nếu migration lỗi, container đang phục vụ tiếp tục chạy. Kiểm tra chi tiết command trong Systems Manager và xử lý migration trước khi phát hành lại.
- Khi chạy lại workflow cho cùng revision, EC2 kiểm tra lại API hiện hành và giữ container dự phòng.
- Nếu health, readiness hoặc Swagger lỗi sau khi đổi, script khởi động lại container trước đó khi có. Dùng SSM command ID để kiểm tra kết quả khôi phục, rồi kiểm tra lại ba endpoint HTTPS và revision.
- Để khôi phục thủ công sau một lần phát hành đã qua smoke check, dùng Session Manager trên EC2. Lấy khóa `/run/lock/multition-api-release.lock` bằng `flock` trước khi thao tác. Xác nhận container `multition-api-previous` tồn tại, dừng `multition-api`, đổi tên container vừa dừng để giữ lại bản đang điều tra, rồi đổi `multition-api-previous` thành `multition-api` và khởi động. Kiểm tra readiness và revision trên HTTPS trước khi kết thúc.
- Khôi phục container giữ nguyên migration đã áp dụng. Các migration cần tương thích với bản API liền trước trong lúc chuyển đổi và rollback. Với thay đổi phá tương thích, lập kế hoạch sao lưu và xác minh khôi phục database riêng trước khi chạy.

Lưu link GitHub Actions, app revision, kết quả kiểm tra HTTPS và trạng thái SSM làm minh chứng phát hành. Chỉ lấy log đã loại bỏ dữ liệu nhận dạng, token, CV và nội dung chat khi đưa vào báo cáo.
