# Phân công và theo dõi công việc

Tên TV1 và TV2 sẽ được cập nhật sau khi thống nhất. Mỗi thành viên phụ trách cả script, thực nghiệm, minh chứng và LaTeX cho phần tương ứng.

| Task | Công việc | Owner | Điểm | Phụ thuộc | Branch đề xuất |
|---|---|---|---:|---|---|
| T0 | Khởi tạo repo và báo cáo | TV1 + TV2 | — | — | chore/init |
| T1 | Part 1: setup và chassis | TV1 | 10 | T0 | feat/ovn-setup |
| T2 | Part 2: logical switch/Geneve | TV1 | 20 | T1 | feat/geneve-overlay |
| T3 | Part 3: routing/gateway/NAT | TV2 | 20 | T2 | feat/routing-nat |
| T4 | Part 4: ACL | TV1 | 20 | T3 | feat/acl-firewall |
| T5 | Part 5: DHCP/LB | TV2 | 15 | T3 | feat/dhcp-load-balancer |
| T6 | ovn-trace detailed | TV2 | 15 | T4 | docs/ovn-trace |
| T7 | Cleanup và troubleshooting | TV2, TV1 review | — | T1–T6 để test cleanup cuối | feat/cleanup |
| T8 | Kiểm thử tích hợp và review | Cả hai | — | T1–T6 | test/integration |
| T9 | Báo cáo, kiểm tra và nộp | Cả hai | — | T7–T8 | docs/final-report |

Part 4 và Part 5 có thể chuẩn bị song song sau Part 3. Chạy theo thứ tự Part 1→5 nếu dùng lab chung. Chỉ cleanup sau khi đã lấy đủ minh chứng và xác nhận không cần trạng thái lab nữa.

## Phân chia LaTeX

| File sections/ | Owner |
|---|---|
| 00-cover, 01-introduction, 02-system-architecture | TV1 |
| 03-ovn-setup, 04-geneve-overlay, 06-acl-firewall | TV1 |
| 05-routing-nat, 07-dhcp-load-balancer, 08-ovn-trace | TV2 |
| 09-troubleshooting | TV2 (TV1 bổ sung lỗi của mình) |
| 10-review-questions | TV1: câu 2, 3, 4; TV2: câu 1, 5 |
| 11-conclusion | TV2 |
| 12-contributions, references.bib | Cả hai |
| report.tex, metadata.tex | TV1; TV2 review |

## Definition of Done

- [ ] Script/lệnh và node thực thi được ghi rõ, có cách chạy lại.
- [ ] Kiểm thử thật, ghi expected/actual, lưu ảnh/log/PCAP.
- [ ] Trả lời các câu hỏi trong Part tương ứng và phân tích kết quả.
- [ ] Cập nhật LaTeX và ảnh; build thành công.
- [ ] PR được thành viên còn lại kiểm tra trước khi merge.

Tạo GitHub Issues từ các Task T0–T9 hoặc chia nhỏ theo nhu cầu. Đây là ID nội bộ, không phải số Issue GitHub đã tạo. Dùng issue dependency nếu khả dụng, hoặc ghi `Blocked by: #...` kèm link Issue.
