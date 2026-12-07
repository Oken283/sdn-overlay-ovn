# Part 2 — Logical switch and Geneve overlay

**Phụ trách:** TV1. Điều kiện: Part 1 hoàn thành.

## Triển khai lần đầu (hoặc tạo lại từ ba VM trống OVN logical topology)

Các lệnh dưới đây chạy trong Ubuntu, sau khi đã sao chép cả `scripts/` vào `~/sdn-ovn-lab/`.

**central:**

```bash
cd ~/sdn-ovn-lab
sudo bash scripts/02-overlay/central.sh
```

Script tạo/reconcile `ls1`, `ls1-vm1`, `ls1-vm2` theo đề, dùng `--may-exist` và đợi đồng bộ SB. Không xóa các đối tượng đã tạo cho Part 3–5.

**host1:**

```bash
cd ~/sdn-ovn-lab
sudo bash scripts/02-overlay/host1.sh
```

**host2:**

```bash
cd ~/sdn-ovn-lab
sudo bash scripts/02-overlay/host2.sh
```

Hai wrapper gọi `common/add-vm.sh` với MAC/IP/gateway chuẩn. `vm1` và `vm2` là network namespace, không phải VMware VM.

## Sau khi reboot hoặc nhận bản sao VM

Mở central trước rồi hai host. Kiểm tra Part 1 (`verify.sh`). Nếu `ls1` và hai logical port còn trong `ovn-nbctl show`, **không cần chạy lại central.sh**.

Trên host1 và host2 (cùng một câu lệnh, tự chọn workload theo hostname):

```bash
cd ~/sdn-ovn-lab
sudo bash scripts/02-overlay/restore-workloads.sh
```

Script tái sử dụng namespace/internal port đang tồn tại hoặc tạo phần bị mất; thiết lập lại IP/MAC/MTU 1400/gateway. Không tự xóa namespace hoặc port đang hoạt động. Nếu OVS vẫn có đúng port cũ nhưng Linux không còn device ở root hoặc namespace đích, script dừng và hướng dẫn kiểm tra. Sau khi xác nhận đúng port bị lỗi, có thể chạy lại với `--repair` để tạo lại **chỉ port đó**:

```bash
sudo bash scripts/02-overlay/restore-workloads.sh --repair
```

Không dùng `--repair` để sửa lỗi sai `iface-id`, port trùng hoặc sai chassis; xem hướng dẫn bàn giao. Chạy tuần tự, không chạy đồng thời nhiều script cho cùng workload. Script này chỉ khôi phục `vm1`/`vm2`, không khôi phục `vm3`/`vm4`, HTTP server, DHCP lease, `br-ex` IP hay các thành phần runtime của Part 3–5.

## Kiểm thử

Sau khi cả hai workload đã được tạo, chạy trên central rồi trên hai host:

```bash
sudo bash scripts/02-overlay/verify.sh
```

Central xác nhận port binding đúng chassis và `up=true`, đồng thời in VNI/port keys. Hai host ping xuyên overlay. Capture và minh chứng đã thu ở Part 2 vẫn giữ nguyên; không tự tạo PCAP/ảnh giả.

Nếu muốn bắt lại PCAP: trên host1 chạy `sudo tcpdump -i ens37 -nn -s 0 -w /tmp/geneve.pcap udp port 6081`, trên terminal host1 khác chạy `sudo ip netns exec vm1 ping -c 10 10.0.1.20`, dừng tcpdump bằng Ctrl+C, cấp quyền đọc và SCP về Windows.

Xem [hướng dẫn bàn giao](../../docs/part1-part2-handoff.md) để biết cách copy scripts và xử lý lỗi System ID.
