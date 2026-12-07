# Deliverables và grading (theo trang 11–12 của đề)

| Hạng mục | Điểm | Minh chứng cần có |
|---|---:|---|
| Checkpoint 1 | 10 | Ba chassis đăng ký, tunnel up |
| Checkpoint 2 | 20 | Geneve capture có chú thích, VNI và port keys đối chiếu tunnel_key |
| Checkpoint 3 | 20 | Giải thích distributed routing, SNAT và DNAT thực nghiệm |
| Checkpoint 4 | 20 | Bảng ACL test, log web-deny, luật from-lport |
| Checkpoint 5 | 15 | DHCP lease, phân phối LB, conntrack |
| OVN Trace | 15 | Một `ovn-trace --detailed` có chú thích từng stage |
| Tổng | 100 | |

## Câu hỏi Review Questions

1. Vẽ đường đi ICMP từ vm2 đến 172.16.0.1, mọi chassis đi qua và nơi thực hiện routing, NAT, Geneve encapsulation.
2. Vì sao ovn-northd chuyển NB sang SB thay vì mỗi ovn-controller đọc NB trực tiếp?
3. So sánh OVN và POX: ai ghi OpenFlow rules? Thiết kế nào mở rộng tốt hơn đến 1.000 hypervisor, vì sao?
4. Vì sao dùng Geneve thay VXLAN mặc định? Tính năng nào của OVN sẽ không hoạt động với plain VXLAN?
5. Nêu một tính năng OVN thay thế thiết bị mạng truyền thống và một rủi ro khi phân tán trên mọi host.

## Nộp bài

- [ ] `latex_source/report.pdf`: năm checkpoint, toàn bộ câu hỏi trong lab và review, phân tích OVN Trace.
- [ ] `evidence/checkpoint-02/geneve.pcap`: gói tin Geneve thật của nhóm.
- [ ] Kiểm tra không còn TODO, placeholder ảnh hoặc thông tin thành viên chưa điền trong PDF cuối.
- [ ] Kiểm tra PCAP mở được và đúng phiên bản thực nghiệm dùng trong báo cáo.

Script và log bổ sung giúp tái lập lab nhưng đề yêu cầu nộp chính thức một PDF và file geneve.pcap.
