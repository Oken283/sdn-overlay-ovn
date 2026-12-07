# Test plan

Môi trường: TBD (ngày chạy, Ubuntu/OVN/OVS version, underlay NIC). Expected theo đề. Tất cả test dưới đây đang ở trạng thái NOT RUN.

| ID | Node | Kiểm thử | Expected | Actual / evidence | Status |
|---|---|---|---|---|---|
| TC01 | central | `ovn-sbctl show` | 3 chassis, Geneve encap | — | NOT RUN |
| TC02 | host1 | `ovs-vsctl show` | br-int và Geneve tunnel ports | — | NOT RUN |
| TC03 | host1 | vm1 ping 10.0.1.20 | Reply | — | NOT RUN |
| TC04 | host1/central | Capture Geneve + SB DB | VNI/port keys khớp dữ liệu thực tế | — | NOT RUN |
| TC05 | host1 | MTU 1500, ping DF 1472 | So sánh ảnh hưởng overhead; ghi actual, restore 1400 | — | NOT RUN |
| TC06 | host1 | vm1 ping 10.0.2.10 | Reply; không cần Geneve giữa hai namespace cùng host | — | NOT RUN |
| TC07 | host1 | vm3 ping 10.0.1.20 | Reply; cross-host Geneve | — | NOT RUN |
| TC08 | host2/central | vm2 ping 172.16.0.1 + br-ex capture | Source SNAT 172.16.0.100 | — | NOT RUN |
| TC09 | central | ping 172.16.0.110 | Reply từ vm1 qua floating IP | — | NOT RUN |
| TC10 | host2 | Baseline vm2 → vm3 HTTP/80, TCP/2222, ICMP | Cả 3 thành công trước ACL | — | NOT RUN |
| TC11 | host2 | vm2 curl vm3 | HTTP 200 | — | NOT RUN |
| TC12 | host2 | vm2 nc TCP/2222 vm3 | Timeout | — | NOT RUN |
| TC13 | host2 | vm2 ping vm3 | 100% loss | — | NOT RUN |
| TC14 | host1 | vm1 ping vm3 | Reply | — | NOT RUN |
| TC15 | host1 | vm3 ping vm2 | Reply (stateful return traffic) | — | NOT RUN |
| TC16 | host1 | Kiểm tra web-deny và conntrack | Có log và trạng thái phù hợp | — | NOT RUN |
| TC17 | central/host2 | from-lport rule vm2→vm3 TCP/2222 | Source ACL drop; rule và kết quả được ghi rõ | — | NOT RUN |
| TC18 | host2 | dhclient vm4 | 10.0.2.20/24, gateway 10.0.2.1 | — | NOT RUN |
| TC19 | host2 | Capture underlay lúc DHCP | DHCP được xử lý local, không qua Geneve | — | NOT RUN |
| TC20 | host2 | vm4 curl VIP nhiều kết nối | Có response từ cả hai backend (không bắt buộc đều tuyệt đối) | — | NOT RUN |
| TC21 | host2 | conntrack VIP | Entries phù hợp DNAT VIP→backend | — | NOT RUN |
| TC22 | central | `ovn-trace --detailed` cho vm2→vm3:2222 | Phân tích stage và drop tương ứng cấu hình ACL | — | NOT RUN |

Thử nghiệm backend failure/health check là tùy chọn. Nếu thay đổi ACL từ phía nguồn trong TC17, ghi lại cấu hình hoặc gỡ luật bổ sung trước khi phân tích đường đi ACL đích theo TC22; không xóa luật bắt buộc của Part 4.
