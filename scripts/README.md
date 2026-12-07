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

Từ Windows, có thể dùng `copy-to-vms.ps1` để gửi toàn bộ scripts sang ba VM. Trên Ubuntu chạy qua `sudo bash ...`. Sau reboot, chạy `02-overlay/restore-workloads.sh` trên host1 và host2, rồi `02-overlay/verify.sh` trên cả ba node. Xem [hướng dẫn bàn giao](../docs/part1-part2-handoff.md).
