# Kiểm thử

[test-plan.md](test-plan.md) chứa kết quả mong đợi từ đề; cột Actual/Status chưa được kiểm thử. Bổ sung output thực tế, môi trường và đường dẫn minh chứng cho từng case. Có thể thêm script verify theo từng Part khi triển khai.

Quy ước: `NOT RUN` → `PASS` / `FAIL` / `BLOCKED`. Không đánh PASS khi chưa thực hiện; nếu không đúng expected, ghi lỗi trong `docs/troubleshooting.md`.
