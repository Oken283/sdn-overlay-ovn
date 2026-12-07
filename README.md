# Building an SDN Overlay with OVN

Đồ án nhóm 2 người — Mạng máy tính nâng cao. Mục tiêu: triển khai OVN trên ba Ubuntu VM, kiểm chứng Geneve, distributed routing/NAT, ACL, DHCP, L4 load balancer và phân tích `ovn-trace`.

> Đây là bộ khung khởi tạo. Các script triển khai, kết quả kiểm thử và ảnh minh chứng phải được bổ sung từ thực nghiệm của nhóm. Không có kết quả Pass được ghi sẵn.

## Cấu trúc repository

```text
sdn-overlay-ovn/
├── README.md
├── .gitignore
├── .gitattributes
├── .vscode/                 # cấu hình XeLaTeX dùng chung
├── configs/                 # địa chỉ IP, cấu hình mẫu
├── scripts/                 # triển khai theo 5 Part
│   ├── common/
│   ├── 01-setup/
│   ├── 02-overlay/
│   ├── 03-routing/
│   ├── 04-firewall/
│   ├── 05-services/
│   └── cleanup/
├── tests/                   # test plan và kết quả thực tế
├── evidence/                # log, pcap, ảnh gốc theo checkpoint
├── docs/                    # topology, phân công, yêu cầu nộp bài
└── latex_source/            # mã nguồn báo cáo XeLaTeX
    ├── report.tex
    ├── metadata.tex
    ├── references.bib
    ├── sections/
    └── figures/
```

## Bắt đầu

1. Đọc [topology và môi trường](docs/topology.md), [phân công](docs/tasks.md) và [checklist nộp bài](docs/deliverables.md).
2. Tạo ba Ubuntu VM trên cùng một mạng host-only (NAT riêng để cài gói). Kiểm tra kết nối underlay và tên NIC thật trước khi cấu hình OVN.
3. Tham khảo `configs/network.env.example`. Có thể sao chép sang `configs/network.env` và chỉnh giá trị cho máy của mình; file local không được commit.
4. Làm lần lượt các Part trong [scripts/](scripts/README.md). Đọc README của từng Part để biết node thực hiện, checkpoint và file cần bổ sung.
5. Lưu log/PCAP/ảnh gốc vào [evidence/](evidence/README.md), cập nhật [test plan](tests/test-plan.md), viết phần tương ứng trong [latex_source/](latex_source/README.md).

## Phân công

| Thành viên | Phần chính | Điểm theo đề |
|---|---|---:|
| TV1 | Part 1, Part 2, Part 4 | 50 |
| TV2 | Part 3, Part 5, OVN Trace | 50 |
| Cả hai | Kiểm thử tích hợp, review, báo cáo và nộp bài | — |

50/50 là cách cân đối theo thang điểm, không phải điểm cá nhân được giảng viên xác nhận. Chi tiết ở [docs/tasks.md](docs/tasks.md).

## Đưa bộ khung lên GitHub

Nếu đã tạo repo GitHub có README: clone repo về máy, sao chép **nội dung bên trong** thư mục `sdn-overlay-ovn/` vào repo clone (giữ thư mục `.git` cũ), rồi chạy:

```bash
git status
git add .
git commit -m "chore: initialize OVN project and XeLaTeX report"
git push origin main
```

Nếu repo GitHub mới hoàn toàn trống, có thể mở terminal ở thư mục bộ khung và chạy:

```bash
git init -b main
git add .
git commit -m "chore: initialize OVN project and XeLaTeX report"
git remote add origin https://github.com/OWNER/sdn-overlay-ovn.git
git push -u origin main
```

Thay `OWNER` bằng tài khoản thực tế. Thêm người thứ hai trong GitHub Settings → Collaborators. Repo private là lựa chọn đề xuất. Không dùng `git init` lần nữa nếu repo đã clone.

## Quy trình làm việc

```bash
git switch main
git pull --ff-only origin main
git switch -c feat/ovn-setup
# Viết script + test + minh chứng + LaTeX cho phần được giao
git add .
git commit -m "feat: configure OVN chassis"
git push -u origin feat/ovn-setup
```

Tạo Pull Request vào `main`, người còn lại review. Nếu có Issue, ghi `Closes #<issue-number>` trong PR. Mỗi phần chỉ hoàn thành khi có kết quả thật, phân tích và minh chứng tương ứng. Không commit ảnh đĩa VM, mật khẩu hoặc file LaTeX sinh tự động.

## Build báo cáo

Từ thư mục gốc:

```powershell
cd latex_source
latexmk -xelatex report.tex
```

Yêu cầu bộ TeX có XeLaTeX, latexmk, Biber và các package cần thiết. Xem [hướng dẫn LaTeX/VS Code](latex_source/README.md). Khi đủ minh chứng và đã kiểm tra nội dung, nộp `latex_source/report.pdf` cùng `evidence/checkpoint-02/geneve.pcap` theo đề.

## Nguồn yêu cầu

Tài liệu giảng viên: *Building an SDN Overlay with OVN*, Parts 1–5, Troubleshooting and cleanup, Deliverables and grading (12 trang). Bộ khung không thay thế hướng dẫn lệnh gốc.
