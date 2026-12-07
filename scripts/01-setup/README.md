# Part 1 — Install and connect OVN

**Phụ trách:** TV1.  
**Điều kiện:** Chưa có phần phụ thuộc ngoài môi trường VM và mạng underlay đã chuẩn bị.

## Trình tự triển khai

- `[all]` đặt hostname đúng node, kiểm tra IP/route, `sudo apt update`.
- `[central]` cài `ovn-central ovn-host openvswitch-switch tcpdump`; `[host1/host2]` cài `ovn-host openvswitch-switch tcpdump curl netcat-openbsd isc-dhcp-client` theo đề.
- `[central]` bật kết nối NB/SB (6641/6642) trong mạng lab cô lập; dùng `ss -ltnp` kiểm tra.
- `[all]` đặt `ovn-remote`, `ovn-encap-type=geneve`, `ovn-encap-ip` và `system-id` đúng node; restart `ovn-controller`.
- `[central]` `sudo ovn-sbctl show`; `[host1/host2]` `sudo ovs-vsctl show` để xem br-int và tunnel.

Các bước trên là hướng dẫn tóm tắt; tham chiếu block lệnh chi tiết đúng Part trong tài liệu giảng viên. Thay `<NIC>` bằng tên giao diện thực tế, không gõ nguyên dấu ngoặc.

## File nhóm cần tạo

`central.sh`, `chassis.sh`, `verify.sh` (đề xuất; chưa tạo). Lưu script theo node thực thi và ghi usage trong header.

## Minh chứng và báo cáo

Chụp ba chassis và Geneve encap, lưu ảnh tunnel OVS. Trả lời ai tạo br-int/tunnel ports và ánh xạ NB/northd/SB/controller/OpenFlow.

- Minh chứng: [`evidence/checkpoint-01/`](../../evidence/checkpoint-01/README.md)
- Báo cáo: [`latex_source/sections/03-ovn-setup.tex`](../../latex_source/sections/03-ovn-setup.tex)
- Cập nhật [test-plan.md](../../tests/test-plan.md) và actual results sau khi chạy.
