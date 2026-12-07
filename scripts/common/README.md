# Shared helper

TV1 viết `add-vm.sh` theo Step 2.1 (trang 4–5). Script nhận tên namespace, OVN logical port, MAC, IP/prefix hoặc `dhcp`, gateway tùy chọn. Nó tạo namespace, gắn internal port vào `br-int`, đặt `external_ids:iface-id`, bật loopback/interface, thiết lập MTU 1400 và cấu hình IP/gateway nếu không dùng DHCP.

Ví dụ sau khi script được triển khai (host1):

```bash
sudo ./add-vm.sh vm1 ls1-vm1 00:00:00:00:01:10 10.0.1.10/24 10.0.1.1
```

TV2 sử dụng lại cho vm3/vm4. Cần kiểm tra trường hợp thiếu gateway, chạy lặp và lỗi trùng namespace; không tự xóa namespace có sẵn khi chưa được phép. Giữ script này dùng chung, không copy thành nhiều bản khác nhau.
