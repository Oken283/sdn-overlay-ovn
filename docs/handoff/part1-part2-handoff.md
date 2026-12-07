# Bàn giao Part 1–2 — OVN lab

## 1. Chuẩn bị và triển khai scripts từ Windows

Giải nén gói cập nhật vào root repository hiện tại. Chỉ thay các script/README cùng tên; không xóa evidence hoặc LaTeX đã có. Trong PowerShell **không SSH**:

```powershell
Set-Location D:\VS_repo\sdn-overlay-ovn
foreach ($ip in @('192.168.56.10','192.168.56.11','192.168.56.12')) {
    ssh "ubuntu@$ip" 'mkdir -p ~/sdn-ovn-lab'
    if ($LASTEXITCODE -ne 0) { throw "SSH failed: $ip" }
    scp -r .\scripts "ubuntu@${ip}:~/sdn-ovn-lab/"
    if ($LASTEXITCODE -ne 0) { throw "SCP failed: $ip" }
}
```

Nhập mật khẩu theo yêu cầu; không lưu mật khẩu trong Git. Đường dẫn remote giống nhau ở cả 3 VM. Chạy lệnh Linux qua tab SSH, dùng `sudo bash` để không phụ thuộc executable bit khi SCP từ Windows.

## 2. Nếu lab đã hoàn thành Part 1–2 (trạng thái TV1 hiện tại)

Không chạy lại setup/central nếu cấu hình còn đúng. Sau khi restore MTU của vm1 về 1400, trên cả ba node chạy:

```bash
cd ~/sdn-ovn-lab
sudo bash scripts/01-setup/verify.sh
```

Trên host1 và host2:

```bash
sudo bash scripts/02-overlay/restore-workloads.sh
```

Trên central, rồi host1 và host2:

```bash
sudo bash scripts/02-overlay/verify.sh
```

Thử chạy restore lần thứ hai trên mỗi host để kiểm tra khả năng chạy lặp. Không chạy cleanup. Nếu kiểm tra thất bại, ghi lại lỗi thực tế thay vì tiếp tục Part 3.

## 3. Sau khi tắt/bật hoặc chuyển máy ảo cho TV2

1. TV1 kiểm tra không có thông tin riêng tư trong VM (token, SSH private key, lịch sử đăng nhập, mật khẩu dùng chung); dùng tài khoản lab và đổi mật khẩu riêng nếu cần. Tắt hoàn toàn ba VM (`sudo poweroff`), không suspend. Nén riêng từng thư mục VMware đầy đủ (`.vmx`, tất cả `.vmdk` và file liên quan) và chia sẻ riêng qua Drive, không commit VM vào Git.
2. TV2 mở ba VM trên VMware, cấu hình NAT và Host-only VMnet1 `192.168.56.0/24`, bật Host virtual adapter, tắt DHCP VMnet1. Nếu VMware hỏi copied/moved khi tạo bản sao, chọn copied; xác nhận NIC/IP sau đó. Dùng đúng hostname/IP trong lab. Không nối hai bản lab vào cùng một underlay nếu chúng dùng chung IP/System ID.
3. Khởi động central trước, rồi host1 và host2. Xác nhận `ip -br a`, SSH và `sudo bash scripts/01-setup/verify.sh` trên từng VM. Nếu chưa có script trên VM, SCP như mục 1.
4. Trên central chạy `sudo ovn-nbctl show`. Nếu `ls1` và hai logical port vẫn có, giữ nguyên DB; nếu chúng chưa được tạo, chạy `sudo bash scripts/02-overlay/central.sh`.
5. Chạy `sudo bash scripts/02-overlay/restore-workloads.sh` trên host1 và host2, sau đó chạy `sudo bash scripts/02-overlay/verify.sh` trên central và hai host.
6. Khi binding và ping đều đạt, TV2 bắt đầu Part 3. Không chạy cleanup, không xóa `ls1`.

## 4. Nếu TV2 chỉ nhận GitHub (không nhận VM)

Tạo hoặc chuẩn bị 3 Ubuntu VM theo đúng mạng/hostname/IP trên. SCP scripts; chạy `01-setup/setup.sh` trên central rồi hai host, kiểm tra `01-setup/verify.sh`. Sau đó chạy `02-overlay/central.sh` trên central, `02-overlay/host1.sh` và `host2.sh` trên node tương ứng; kiểm tra bằng `02-overlay/verify.sh`. Script không thay thế việc tạo VM/Netplan/SSH ban đầu.

## 5. Xử lý lỗi thực tế đã gặp: chassis ID bị đổi về UUID

Triệu chứng: `connection-status` là `connected`, `ofport` hợp lệ, nhưng `Port_Binding.chassis=[]`, `up=false`, ping báo Destination Host Unreachable. Log `ovn-controller` báo `already has encap ip ... cannot duplicate on ...`. Nguyên nhân đã quan sát: OVS dùng System ID UUID trong khi SB DB còn chassis hostname với cùng IP Geneve.

Trên node lỗi, kiểm tra `hostname -s`, `cat /etc/openvswitch/system-id.conf`, `sudo ovs-vsctl get Open_vSwitch . external_ids` và `sudo tail -n 40 /var/log/ovn/ovn-controller.log`. `setup.sh` đã lưu hostname vào file cấu hình cố định và OVS DB, dừng controller trước khi đổi ID. Nếu chỉ có ID sai trên host1/host2 mà SB vẫn giữ đúng chassis hostname thì chạy setup trên đúng node và kiểm tra binding lại; không xóa chassis đúng tên.

Nếu SB còn bản ghi UUID cũ cùng IP và chặn chassis đúng tên, cần xác minh trên central bằng:

```bash
sudo ovn-sbctl show
sudo ovn-sbctl --columns=logical_port,chassis,up list Port_Binding
```

Chỉ sau khi xác nhận bản ghi UUID là **stale, thuộc đúng VM đang sửa, không có workload/gateway đang dùng**, dừng `ovn-controller` trên VM đó, xóa bản ghi UUID cũ bằng `sudo ovn-sbctl --if-exists chassis-del <OLD_UUID>` trên central (thay bằng UUID thật, không gõ dấu ngoặc), rồi chạy setup trên VM đó. Không xóa hostname đúng, không xóa toàn bộ DB, không gán `chassis` thủ công. Nếu lab đã sang Part 3–5, phối hợp với TV2 trước khi đổi chassis ID vì gateway có thể đang tham chiếu ID cũ.

## 6. Phạm vi kiểm thử và giới hạn

Script giữ đúng IP, MAC, MTU, gateway, listener và hostname của bài lab đã triển khai. Cần chạy trên ba Ubuntu VM thật để xác nhận khôi phục qua reboot; kiểm tra cú pháp Bash không thay thế kiểm thử OVN thực tế. Restore chỉ xử lý vm1/vm2; TV2 cần bổ sung khôi phục vm3/vm4, dịch vụ và địa chỉ br-ex sau khi thực hiện các Part sau. File PCAP và ảnh chụp thật được quản lý riêng trong `evidence/`.
