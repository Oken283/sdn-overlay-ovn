# Cleanup

TV2 viết script cleanup theo trang 11 của đề. Chỉ chạy trên lab của nhóm sau khi đã lấy đầy đủ minh chứng và xác nhận không cần giữ trạng thái. Không tự động xóa mọi database, DHCP options hoặc bridge ngoài phạm vi lab dùng chung.

- host1: dừng dịch vụ lab trong vm1/vm3, xóa namespace và OVS port tương ứng.
- host2: dừng dịch vụ lab trong vm2/vm4, xóa namespace và OVS port tương ứng.
- central: xóa lb-web, pg_web, DHCP_Options của lab, lr1, ls1/ls2/public, br-ex nếu do nhóm tạo.
- Kiểm tra lại `ip netns list`, `ovs-vsctl show`, `ovn-nbctl show`; lưu log cleanup nếu cần.

File đề xuất: `central.sh`, `host1.sh`, `host2.sh`. Không chạy cleanup khi thành viên còn lại đang kiểm thử.
