# Part 1 — Install and connect OVN

**Phụ trách:** TV1. Môi trường: Ubuntu Server 24.04, VMware Workstation, 3 node.

## Điều kiện

- Ba VM có hostname `central`, `host1`, `host2` và IP tĩnh tương ứng `192.168.56.10/24`, `.11/24`, `.12/24`.
- NIC NAT có Internet để cài package; NIC Host-only (`ens37` trong môi trường của nhóm) thuộc cùng VMnet1, subnet `192.168.56.0/24`.
- Đã ping underlay và SSH được. Script không tự tạo VM, đổi hostname, sửa Netplan hoặc cấu hình VMware.
- Sao chép cả thư mục `scripts/` sang từng VM, không chỉ file riêng lẻ vì có helper dùng chung.

## Cài đặt tự động (chỉ khi chưa cài hoặc cần sửa Part 1)

Chạy trên central trước, sau đó lần lượt trên host1, host2:

```bash
cd ~/sdn-ovn-lab
sudo bash scripts/01-setup/setup.sh
```

`setup.sh` nhận hostname thật, kiểm tra underlay, cài package thiếu, cấu hình `ovn-remote`, Geneve, `ovn-encap-ip` và `system-id`. Central mở NB DB 6641 và SB DB 6642 trên `0.0.0.0` theo đề bài. Chỉ sử dụng listener này trong lab cô lập, không forward port ra Internet.

Script ghi hostname vào `/etc/openvswitch/system-id.conf` và OVS DB để không khôi phục về UUID sau lần restart OVS tiếp theo. Không tự xóa chassis cũ hoặc ép bind logical port. Nếu phát sinh bản ghi cũ, xem [hướng dẫn bàn giao](../../docs/part1-part2-handoff.md).

## Kiểm tra

Sau khi cả ba VM đã chạy setup, trên từng node:

```bash
sudo bash scripts/01-setup/verify.sh
```

Central cần thấy đủ `central`, `host1`, `host2`, đúng Geneve IP và listener. Hai host phải ping được central và nhau. Lưu minh chứng vào `evidence/checkpoint-01/`.

Nếu đã hoàn thành Part 1 và giữ đúng System ID, chỉ chạy verify, không cần cài lại package.
