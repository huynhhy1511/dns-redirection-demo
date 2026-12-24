# Demo Giáo Dục: DNS Resolution Redirection (Windows 10/11)

Dự án này cung cấp một website HTML/CSS cục bộ và máy chủ HTTP bằng Python để phục vụ bài thực hành học tập về cơ chế **chuyển hướng phân giải tên miền (DNS Resolution Redirection)** trên Windows 10/11.

> **Lưu ý an toàn:**
> - Đây là dự án **chỉ phục vụ mục đích học tập và nghiên cứu** môn An toàn thông tin.
> - Website không có chức năng đăng nhập, không thu thập mật khẩu hay bất kỳ thông tin cá nhân nào.
> - Toàn bộ mã nguồn và script **không yêu cầu quyền Administrator**, **không đọc/ghi/chỉnh sửa file `hosts`**, và **không thay đổi bất kỳ cấu hình DNS hay mạng nào của Windows**.

---

## 1. Cấu trúc thư mục

```text
dns-redirection-demo/
├── README.md                  # Tài liệu hướng dẫn cài đặt & kịch bản demo chi tiết
├── .gitignore                 # Bỏ qua các file tạm của Python / hệ điều hành
├── server/
│   └── run_server.py          # Máy chủ Python HTTP cục bộ (ưu tiên port 80, dự phòng port 8000)
├── scripts/
│   ├── start-demo.ps1         # Script PowerShell kiểm tra Python, khởi động và kiểm tra trạng thái server
│   └── check-status.ps1       # Script PowerShell kiểm tra trạng thái hoạt động của server
└── web/
    ├── index.html             # Giao diện mô phỏng chủ đề Cybersecurity ("DNS HIJACKING SIMULATION")
    └── styles.css             # CSS hiện đại, chạy hoàn toàn ngoại tuyến (offline)
```

---

## 2. Yêu cầu cài đặt

- Hệ điều hành: **Windows 10** hoặc **Windows 11**.
- **Python 3** (khuyến nghị Python 3.8 trở lên):
  - Tải tại: https://www.python.org/downloads/
  - Khi cài đặt, nhớ tích chọn **"Add Python to PATH"**.
- **Git** (nếu tải dự án bằng `git clone`, hoặc có thể bấm **Code → Download ZIP** trên GitHub rồi giải nén).

Kiểm tra Python đã sẵn sàng hay chưa bằng Terminal / PowerShell:

```powershell
python --version
```

---

## 3. Tải dự án về máy

```powershell
git clone https://github.com/huynhhy1511/dns-redirection-demo.git
cd dns-redirection-demo
```

*(Hoặc tải file ZIP từ GitHub, giải nén rồi mở Terminal / PowerShell tại thư mục vừa giải nén.)*

---

## 4. Kịch bản Demo từng bước (Dành cho thuyết trình / thực hành)

### Bước 1: Kiểm tra trạng thái bình thường (Trước khi chuyển hướng)

1. Mở **Terminal / PowerShell** và chạy lần lượt 2 lệnh sau để xóa cache DNS và kiểm tra IP thật của `neverssl.com`:
   ```powershell
   ipconfig /flushdns
   ping -4 -n 1 neverssl.com
   ```
   - **Kết quả kỳ vọng:** Xuất hiện dòng `Pinging neverssl.com [34.223.124.45]` (IP thật trên Internet).
   - *(Lưu ý: `Request timed out` là bình thường vì máy chủ thật của NeverSSL chặn gói tin ICMP ping — điều quan trọng là tên miền đã phân giải ra IP thật.)*
2. Mở trình duyệt ở chế độ **Ẩn danh (Incognito / InPrivate)** và truy cập `http://neverssl.com`.
   - **Kết quả kỳ vọng:** Hiển thị trang web **NeverSSL** thật.

---

### Bước 2: Khởi động máy chủ mô phỏng cục bộ

Mở **một cửa sổ/tab Terminal hoặc PowerShell** tại thư mục dự án (không cần quyền Administrator):

- **Cách 1 — Dùng script PowerShell (Khuyến nghị):**
  ```powershell
  .\scripts\start-demo.ps1
  ```
  *(Nếu PowerShell báo chặn script, chạy trước lệnh `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` rồi chạy lại.)*
  *(Tùy chọn: chỉ định port cụ thể bằng `.\scripts\start-demo.ps1 -Port 8000`.)*

- **Cách 2 — Chạy trực tiếp bằng Python (chạy được trên mọi Terminal / CMD / PowerShell):**
  ```powershell
  python server\run_server.py
  ```

- **Kết quả kỳ vọng:** Terminal hiển thị `DANG CHAY (ACTIVE)` tại `http://127.0.0.1` (ưu tiên **port 80**, tự động chuyển sang **port 8000** nếu port 80 đang bị chiếm).
- Có thể mở `http://127.0.0.1` trên trình duyệt hoặc chạy `.\scripts\check-status.ps1` ở một tab Terminal khác để kiểm tra trạng thái HTTP 200 OK.

> **Lưu ý:** Giữ nguyên tab Terminal này chạy trong suốt quá trình demo.

---

### Bước 3: Thêm ánh xạ thủ công vào file `hosts`

> Dự án **không tự động chỉnh sửa** file `hosts`. Người dùng tự thao tác thủ công để hiểu rõ cách Windows lưu ánh xạ cục bộ.

1. Nhấn phím **Windows**, gõ **Notepad**.
2. Chuột phải vào **Notepad** → chọn **Run as administrator** (bấm **Yes** nếu có hộp thoại xác nhận).
3. Trong Notepad, chọn **File → Open** (`Ctrl + O`).
4. Dán đường dẫn sau vào thanh địa chỉ và nhấn Enter:
   ```text
   C:\Windows\System32\drivers\etc\
   ```
5. Ở góc dưới bên phải hộp thoại Open, đổi `Text documents (*.txt)` sang **`All files (*.*)`** để nhìn thấy file `hosts`.
6. Mở file **`hosts`**, thêm dòng sau vào **cuối file** (không có dấu `#` ở đầu dòng):
   ```text
   127.0.0.1 neverssl.com
   ```
7. Nhấn **`Ctrl + S`** để lưu trực tiếp.

---

### Bước 4: Kiểm chứng chuyển hướng (DNS Resolution Redirection)

1. **Kiểm chứng trên Terminal** (ở một tab Terminal riêng, không phải tab đang chạy server):
   ```powershell
   ipconfig /flushdns
   ping -4 -n 1 neverssl.com
   ```
   - **Kết quả kỳ vọng:** Tên miền đổi ngay sang `127.0.0.1`:
     ```text
     Pinging neverssl.com [127.0.0.1] with 32 bytes of data:
     Reply from 127.0.0.1: bytes=32 time<1ms TTL=128
     ```
   - *(Mẹo giải thích: Không dùng `nslookup` để kiểm tra file `hosts` vì `nslookup` truy vấn thẳng lên DNS Server bên ngoài và bỏ qua file `hosts`, còn `ping` đi qua bộ phân giải của Windows nên đọc file `hosts` trước.)*

2. **Kiểm chứng trên trình duyệt:**
   - Mở **một cửa sổ Ẩn danh (Incognito / InPrivate) mới**.
   - Gõ đầy đủ **`http://neverssl.com`** (nếu server chạy port 8000 thì gõ `http://neverssl.com:8000`).
   - **Kết quả kỳ vọng:** Trình duyệt hiển thị trang **DNS HIJACKING SIMULATION** từ máy chủ cục bộ `127.0.0.1`.

---

### Bước 5: Dọn dẹp và khôi phục sau khi demo xong

1. Quay lại cửa sổ **Notepad (Administrator)** đang mở file `hosts`, **xóa dòng `127.0.0.1 neverssl.com`** và nhấn **`Ctrl + S`**.
2. Chạy `ipconfig /flushdns` trên Terminal để xóa cache DNS.
3. Quay lại tab Terminal đang chạy máy chủ Python và nhấn **`Ctrl + C`** để dừng máy chủ an toàn.
4. Thử mở lại `http://neverssl.com` trên tab ẩn danh mới để xác nhận đã trở về bình thường.

---

## 5. Xử lý lỗi thường gặp

| Lỗi / Hiện tượng | Nguyên nhân | Cách khắc phục |
| --- | --- | --- |
| Notepad bật hộp thoại *Save as* thành `hosts.txt` hoặc báo *"You don't have permission"* | Mở Notepad bằng quyền thường thay vì quyền Administrator. | Đóng Notepad, chuột phải vào **Notepad → Run as administrator**, mở đúng file `hosts` (không có đuôi `.txt`) rồi lưu bằng `Ctrl + S`. |
| Tab trình duyệt thường vẫn mở trang NeverSSL thật (dạng `*.neverssl.com/online/`) hoặc báo không hỗ trợ HTTPS | Trình duyệt lưu cache chuyển hướng sang subdomain ngẫu nhiên (file `hosts` không hỗ trợ wildcard `*.neverssl.com`) hoặc tự nâng cấp lên `https://`. | Luôn mở **cửa sổ Ẩn danh mới** và gõ rõ **`http://neverssl.com`**. |
| `ping -4 -n 1 neverssl.com` vẫn ra IP thật dù đã sửa `hosts` | Quên bấm `Ctrl + S`, có dấu `#` trước dòng ánh xạ, lưu nhầm thành `hosts.txt`, hoặc chưa xóa DNS cache. | Kiểm tra lại file `hosts` rồi chạy `ipconfig /flushdns` trước khi `ping` lại. |
| `running scripts is disabled on this system` | Chính sách ExecutionPolicy của PowerShell chặn chạy `.ps1`. | Chạy `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` rồi chạy lại `.\scripts\start-demo.ps1`, hoặc chạy trực tiếp `python server\run_server.py`. |
| `Không tìm thấy Python trên hệ thống` | Chưa cài Python hoặc chưa thêm vào `PATH`. | Cài đặt Python 3, tích chọn **Add Python to PATH**, rồi mở lại Terminal. |
| Port 80 không khả dụng | Có dịch vụ khác (IIS, Apache, v.v.) đang chiếm port 80. | Máy chủ tự động chuyển sang **port 8000** (`http://127.0.0.1:8000` và `http://neverssl.com:8000`). |
