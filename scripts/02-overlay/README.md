# Part 2 — Logical switch and Geneve overlay

**Phụ trách:** TV1.  
**Điều kiện:** Part 1 hoàn thành, ba chassis đã đăng ký.

## Trình tự triển khai

- Viết helper `scripts/common/add-vm.sh` theo Step 2.1.
- `[central]` tạo `ls1`, `ls1-vm1`, `ls1-vm2`, đặt MAC/IP và port security.
- `[host1]` tạo vm1; `[host2]` tạo vm2; `[central]` kiểm tra binding.
- `[host1]` mở hai terminal: `sudo tcpdump -i <NIC> -nn -w ~/geneve.pcap udp port 6081` và `sudo ip netns exec vm1 ping -c 3 10.0.1.20`; dừng capture bằng Ctrl+C sau khi có gói.
- Mở PCAP bằng Wireshark, mở rộng Geneve header; đối chiếu VNI và port keys với `ovn-sbctl --columns=external_ids,tunnel_key list Datapath_Binding` và `ovn-sbctl --columns=logical_port,tunnel_key,chassis list Port_Binding` trên central.
- Kiểm tra `ovn-sbctl lflow-list ls1` và `ovs-ofctl dump-flows br-int`; thử MTU 1500 với ping DF 1472 theo đề, sau đó phục hồi 1400.

Các bước trên là hướng dẫn tóm tắt; tham chiếu block lệnh chi tiết đúng Part trong tài liệu giảng viên. Thay `<NIC>` bằng tên giao diện thực tế, không gõ nguyên dấu ngoặc.

## File nhóm cần tạo

`central.sh`, `host1.sh`, `host2.sh`, `verify.sh`. Lưu script theo node thực thi và ghi usage trong header.

## Minh chứng và báo cáo

PCAP, Wireshark Geneve header (outer IP, UDP 6081, VNI, option class 0x0102, inner IP), đối chiếu tunnel keys, câu hỏi Geneve/VXLAN và MTU.

- Minh chứng: [`evidence/checkpoint-02/`](../../evidence/checkpoint-02/README.md)
- Báo cáo: [`latex_source/sections/04-geneve-overlay.tex`](../../latex_source/sections/04-geneve-overlay.tex)
- Cập nhật [test-plan.md](../../tests/test-plan.md) và actual results sau khi chạy.
