# Shared helpers

- `lab-env.sh`: các hằng số lab, kiểm tra hostname, IP, System ID và controller. Được source từ script khác.
- `add-vm.sh`: helper tạo/khôi phục workload theo Step 2.1. Tương thích các lệnh gọi vm1–vm4 của đề.

```bash
sudo bash scripts/common/add-vm.sh vm1 ls1-vm1 00:00:00:00:01:10 10.0.1.10/24 10.0.1.1
```

Ví dụ TV2 dùng trên host1 cho vm3 (sau khi khai báo port/router ở Part 3):

```bash
sudo bash scripts/common/add-vm.sh vm3 ls2-vm3 00:00:00:00:02:10 10.0.2.10/24 10.0.2.1
```

Ví dụ TV2 dùng trên host2 cho vm4 (sau khi khai báo DHCP ở Part 5):

```bash
sudo bash scripts/common/add-vm.sh vm4 ls2-vm4 00:00:00:00:02:20 dhcp
sudo ip netns exec vm4 dhclient -v vm4
```

`dhcp` không cần tham số gateway và helper không tự chạy dhclient. Khi chạy lặp, script giữ namespace và port đúng, không flush địa chỉ hay xóa lease đang có. Với IP tĩnh nó đảm bảo địa chỉ và gateway theo đối số, không xóa địa chỉ khác đã có. Nếu phát hiện port/iface-id trùng hoặc interface không thuộc đúng bridge, script dừng thay vì ghi đè. Chỉ sử dụng `--repair` cho port đã xác minh bị mất Linux device.

Không chép riêng `add-vm.sh` mới vào `~/add-vm.sh` vì cần `lab-env.sh` nằm cùng thư mục; hãy sử dụng trực tiếp `~/sdn-ovn-lab/scripts/common/add-vm.sh`.
