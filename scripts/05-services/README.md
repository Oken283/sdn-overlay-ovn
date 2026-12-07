# Part 5 — Native DHCP and L4 load balancer

**Phụ trách:** TV2.  
**Điều kiện:** Part 3 hoàn thành; khi dùng lab chung chạy sau Part 4 theo đề.

## Trình tự triển khai

- `[central]` tạo DHCP_Options cho ls2 (lease 3600, router/server ID 10.0.2.1, server MAC 00:00:00:00:ff:02); tạo `ls2-vm4`, MAC/IP và port security; gắn DHCP options.
- `[host2]` tạo vm4 với `dhcp`, chạy `sudo ip netns exec vm4 dhclient -v vm4`; kiểm tra IP 10.0.2.20/24 và default gateway, capture underlay lúc DHCP để kiểm tra xử lý cục bộ.
- `[host1/host2]` chạy web backend trong vm1/vm2 với response phân biệt `served by vm1` / `served by vm2`.
- `[central]` tạo `lb-web` VIP 10.0.100.100:80 với hai backend 10.0.1.10:80,10.0.1.20:80; attach vào ls2.
- `[host2]` chạy 10 request từ vm4, tổng hợp bằng `sort | uniq -c`; kiểm tra conntrack của VIP. Không giả định phân phối chính xác 5/5.
- Optional: thử backend failure/health check theo đề sau khi đã thu đủ kết quả bắt buộc.

Các bước trên là hướng dẫn tóm tắt; tham chiếu block lệnh chi tiết đúng Part trong tài liệu giảng viên. Thay `<NIC>` bằng tên giao diện thực tế, không gõ nguyên dấu ngoặc.

## File nhóm cần tạo

`central.sh`, `host1-backend.sh`, `host2.sh`, `verify.sh`. Lưu script theo node thực thi và ghi usage trong header.

## Minh chứng và báo cáo

DHCP lease, cả hai backend có request thực tế, conntrack VIP; câu hỏi DHCP/dynamic IP, vị trí rewrite VIP, connection affinity.

- Minh chứng: [`evidence/checkpoint-05/`](../../evidence/checkpoint-05/README.md)
- Báo cáo: [`latex_source/sections/07-dhcp-load-balancer.tex`](../../latex_source/sections/07-dhcp-load-balancer.tex)
- Cập nhật [test-plan.md](../../tests/test-plan.md) và actual results sau khi chạy.
