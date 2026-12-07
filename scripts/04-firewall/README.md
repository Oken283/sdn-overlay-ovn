# Part 4 — ACL as a distributed firewall

**Phụ trách:** TV1.  
**Điều kiện:** Part 3 hoàn thành, vm3 kết nối được trước ACL.

## Trình tự triển khai

- `[host1]` khởi động HTTP 80 và TCP service 2222 trong vm3; ghi baseline từ vm2 (curl, nc, ping).
- `[central]` tạo `pg_web` chứa `ls2-vm3`; to-lport priority 1000 default drop IPv4 có log web-deny.
- Priority 1001: allow-related HTTP TCP/80 từ mọi nguồn; ICMPv4 từ 10.0.1.10.
- `[host2/host1]` chạy năm test trong `tests/test-plan.md`; lưu actual và log.
- `[host1]` `sudo grep web-deny /var/log/ovn/ovn-controller.log | tail -5` và `sudo ovs-appctl dpctl/dump-conntrack | grep 10.0.2.10`.
- Trả lời from-lport/to-lport và viết rule chặn vm2→vm3 TCP/2222 tại nguồn; ghi rõ nơi gắn ACL, kết quả và tác động lên trace nếu áp dụng thêm.

Các bước trên là hướng dẫn tóm tắt; tham chiếu block lệnh chi tiết đúng Part trong tài liệu giảng viên. Thay `<NIC>` bằng tên giao diện thực tế, không gõ nguyên dấu ngoặc.

## File nhóm cần tạo

`central.sh`, `host1-services.sh`, `verify.sh`. Lưu script theo node thực thi và ghi usage trong header.

## Minh chứng và báo cáo

Bảng 5 test, một dòng web-deny, from-lport rule, phân tích allow-related và vị trí enforcement. Thu thập baseline trước khi bật ACL.

- Minh chứng: [`evidence/checkpoint-04/`](../../evidence/checkpoint-04/README.md)
- Báo cáo: [`latex_source/sections/06-acl-firewall.tex`](../../latex_source/sections/06-acl-firewall.tex)
- Cập nhật [test-plan.md](../../tests/test-plan.md) và actual results sau khi chạy.
