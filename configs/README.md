# Cấu hình môi trường

`network.env.example` là mẫu thông số tham khảo theo đề. Sao chép thành `network.env` để tùy chỉnh local. Đây không phải script tự cấu hình NIC và chưa được các script triển khai đọc tự động. Khi viết script, thống nhất cách nạp biến và kiểm tra tên NIC trên từng node bằng `ip -br a`.

Không cấu hình cơ sở dữ liệu OVN nghe trên mạng công cộng. Chỉ sử dụng mạng lab cô lập; kiểm tra không xung đột IP với mạng khác.
