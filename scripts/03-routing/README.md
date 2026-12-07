# Part 3 — Logical router, gateway and NAT

**Phụ trách:** TV2.  
**Điều kiện:** Part 2 hoạt động: ls1/vm1/vm2 và kết nối cross-host.

## Trình tự triển khai

- `[central]` tạo `ls2`, port vm3 và `lr1`, kết nối hai subnet qua 10.0.1.1/24, 10.0.2.1/24.
- `[host1]` tạo vm3. So sánh ping vm1→vm3 và vm3→vm2 với capture Geneve.
- `[central]` tạo `br-ex` (172.16.0.1/24), map `physnet1:br-ex`, tạo switch `public` và localnet port.
- Gắn gateway `lr1-public` (172.16.0.100/24) vào chassis central; default route qua 172.16.0.1.
- Cấu hình SNAT 10.0.0.0/16→172.16.0.100; floating IP 172.16.0.110↔10.0.1.10; kiểm tra `ovn-nbctl lr-nat-list lr1`.
- `[central]` `sudo tcpdump -i br-ex -nn icmp` trong lúc `[host2]` ping từ vm2 đến 172.16.0.1. Từ central ping 172.16.0.110.
- Xem `ovn-sbctl lflow-list lr1 | grep -iE 'snat|dnat'` và phân tích NAT stages.

Các bước trên là hướng dẫn tóm tắt; tham chiếu block lệnh chi tiết đúng Part trong tài liệu giảng viên. Thay `<NIC>` bằng tên giao diện thực tế, không gõ nguyên dấu ngoặc.

## File nhóm cần tạo

`central.sh`, `host1.sh`, `verify.sh`. Lưu script theo node thực thi và ghi usage trong header.

## Minh chứng và báo cáo

Same-host/cross-host, capture SNAT với source 172.16.0.100, ping floating IP, lý do gateway central và is_chassis_resident.

- Minh chứng: [`evidence/checkpoint-03/`](../../evidence/checkpoint-03/README.md)
- Báo cáo: [`latex_source/sections/05-routing-nat.tex`](../../latex_source/sections/05-routing-nat.tex)
- Cập nhật [test-plan.md](../../tests/test-plan.md) và actual results sau khi chạy.
