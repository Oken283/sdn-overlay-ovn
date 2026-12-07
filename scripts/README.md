# Script triển khai OVN

Mỗi thư mục có README riêng theo trình tự đề. Các tên `.sh` đề xuất là file nhóm sẽ viết, **chưa có script triển khai hoàn chỉnh** trong bộ khung. Chạy trên đúng node, quyền sudo khi cần, và thay NIC/IP nếu môi trường khác. `central` là node duy nhất chạy `ovn-nbctl`/`ovn-sbctl` theo quy ước đề.

| Part | Thư mục | Owner |
|---|---|---|
| 1 | [01-setup](01-setup/README.md) | TV1 |
| 2 | [02-overlay](02-overlay/README.md) | TV1 |
| 3 | [03-routing](03-routing/README.md) | TV2 |
| 4 | [04-firewall](04-firewall/README.md) | TV1 |
| 5 | [05-services](05-services/README.md) | TV2 |
| Shared | [common](common/README.md) | TV1, TV2 review |
| Cleanup | [cleanup](cleanup/README.md) | TV2 |

Không chạy script từ Windows PowerShell trực tiếp lên Windows networking; SSH hoặc mở terminal trong Ubuntu VM. Khi sao chép script sang Linux, giữ LF, chạy `chmod +x <file.sh>` và kiểm tra trước khi sudo.
