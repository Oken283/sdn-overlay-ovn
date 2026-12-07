# Báo cáo LaTeX — XeLaTeX

Thư mục này là mã nguồn báo cáo chung của nhóm. `report.tex` là file gốc duy nhất cần build; mỗi thành viên chỉnh các file trong `sections/` theo phân công. Các chỗ TODO và khung ảnh là chỗ điền kết quả thật, không phải kết quả thực nghiệm.

## Cài đặt

- Windows: MiKTeX hoặc TeX Live (có XeLaTeX, latexmk, Biber); VS Code và extension LaTeX Workshop.
- Ubuntu: cài bộ TeX hỗ trợ XeLaTeX, tiếng Việt, biblatex/Biber, listings và font TeX Gyre Termes hoặc font tương thích. Có thể dùng `sudo apt install texlive-xetex texlive-lang-other texlive-latex-extra texlive-fonts-recommended texlive-bibtex-extra latexmk biber fonts-texgyre fonts-dejavu-core`.
- Với MiKTeX, cho phép cài package thiếu khi được hỏi; latexmk có thể cần Perl.

## Build trên VS Code

1. Mở **thư mục gốc repo** bằng File → Open Folder.
2. Cài LaTeX Workshop khi VS Code đề xuất. Mở `latex_source/report.tex`.
3. Chọn TeX → Build LaTeX project → `latexmk (XeLaTeX)` (hoặc Ctrl+Alt+B).
4. Mở PDF bằng View LaTeX PDF. Cấu hình `.vscode/settings.json` dùng chung, đặt output trong `latex_source/build/`.

Build thủ công từ repo root:

```powershell
cd latex_source
latexmk -xelatex report.tex
```

Hoặc:

```powershell
xelatex -interaction=nonstopmode -halt-on-error report.tex
biber report
xelatex -interaction=nonstopmode -halt-on-error report.tex
xelatex -interaction=nonstopmode -halt-on-error report.tex
```

Khi build bằng terminal ở thư mục `latex_source/`, kết quả ở `report.pdf`. Bản VS Code ở `build/report.pdf`; chỉ commit PDF cuối hoặc các mốc chính. Không compile từng section độc lập, không thêm `\documentclass` hoặc `\begin{document}` vào section.

## Tổ chức nội dung

- `metadata.tex`: điền trường, khoa, lớp, giảng viên, tên/MSSV hai thành viên.
- `report.tex`: preamble, format, mục lục, input các section. Dùng Times New Roman nếu có; tự fallback sang TeX Gyre Termes, Tinos hoặc DejaVu Serif.
- `sections/`: mỗi file có `% !TeX root = ../report.tex`, chỉnh đúng phần của mình.
- `figures/`: ảnh của nhóm được đặt theo checkpoint.
- `references.bib`: tài liệu tham khảo; thêm nguồn thật, dùng `\cite{key}`.

## Hình ảnh

Mẫu có lệnh `\evidencefigure{checkpoint-02/geneve-header.png}{Chú thích}{fig:geneve-header}`. Khi chưa có ảnh, báo cáo hiển thị khung TODO thay vì lỗi build. Chép hình vào đúng đường dẫn trong `figures/`; các label không được trùng. Ảnh nên là screenshot thật, đủ độ nét, có chú thích VNI/port key khi cần. Xóa mọi khung TODO trước khi nộp.

Có thể dùng `\includegraphics` bình thường. Nếu thay tên ảnh, cập nhật cả đường dẫn trong `.tex` và quy ước thư mục.

## Code và log

Dùng `lstlisting` cho lệnh hoặc output ngắn (ASCII để tránh hạn chế Unicode của listings), không copy toàn bộ hàng nghìn dòng flow. Với file thật trong repo, có thể dùng `\lstinputlisting[language=bash]{../scripts/01-setup/central.sh}` sau khi file đã tồn tại. Không dùng ví dụ này trước khi tạo script. Bản log đầy đủ nằm trong `evidence/`.

## Checklist cuối

- [ ] Điền metadata, phân công và thời gian thực hiện thật.
- [ ] Hoàn thành mọi câu hỏi Part 1–5 và review.
- [ ] Tất cả expected/actual và minh chứng được kiểm chứng.
- [ ] Đủ năm checkpoint và một `ovn-trace --detailed` có chú thích từng stage.
- [ ] Không còn TODO hoặc khung hình trống; không lỗi build, kiểm tra PDF trực quan.
- [ ] Nộp `report.pdf` và `../evidence/checkpoint-02/geneve.pcap`.
