## Giao việc cho Gemini (cầu nối `giao-gemini`)

Máy này có lệnh `giao-gemini`. Lệnh này gọi Gemini (Antigravity CLI `agy`) làm việc tự động trong dự án hiện tại. Người dùng nói với Claude, Claude lập kế hoạch rồi ra lệnh cho Gemini.

**Khi nào dùng:** khi người dùng nói kiểu "giao cho Gemini", "để Gemini làm", "bảo Gemini…". Nếu người dùng không nhắc tới Gemini thì làm như bình thường.

**Các bước:**
1. Hỏi rõ yêu cầu (dùng câu hỏi lựa chọn khi có quyết định cần người dùng chốt).
2. Viết file kế hoạch `ke-hoach/NN-<ten-viec>.md` ở gốc dự án, theo mẫu `mau/ke-hoach.md` trong repo cầu nối (`readlink -f "$(command -v giao-gemini)"` sẽ chỉ ra repo đó). File gồm:
   - Bối cảnh;
   - Việc cần làm (đường dẫn file cụ thể, hàm/thành phần dùng lại);
   - Không được làm;
   - Kiểm tra.
3. Chạy `giao-gemini ke-hoach/NN-<ten-viec>.md` ở **thư mục gốc dự án**, chạy **nền** (có thể mất nhiều phút) và chờ báo xong. Không hỏi dồn.
4. Đọc kết quả (in ra màn hình và ghi nhật ký ở `~/.cache/giao-gemini/`):
   - có đoạn `CÂU HỎI CHO CHỦ:` thì hỏi lại người dùng, rồi chạy `giao-gemini --tiep "<câu trả lời>"`;
   - có dòng `CẢNH BÁO:` (Gemini đã sửa `.giao-gemini-quyen.json` hoặc `GEMINI.md`) thì xem `git diff` các file đó và báo người dùng trước khi giao tiếp;
   - Gemini báo lệnh bị từ chối thì lệnh đó chưa có trong danh sách quyền. Đề nghị người dùng thêm vào `.giao-gemini-quyen.json` (mẫu `mau/.giao-gemini-quyen.json`), hoặc Claude tự chạy lệnh đó.
5. Soát lại việc Gemini làm:
   - `git status` và `git diff`;
   - chạy kiểm tra / test của dự án.

   Sai thì bảo Gemini sửa (`giao-gemini --tiep "…"`) hoặc tự sửa.
6. Báo người dùng ngắn gọn: đã làm gì, kiểm tra ra sao, còn gì.

**Hỏi nhanh không sửa gì:** `giao-gemini --chi-doc "câu hỏi"`.

**Lưu ý:**
- Dự án chưa có `GEMINI.md` (luật riêng cho Gemini, Gemini tự đọc mỗi lần chạy) thì đề nghị tạo từ `mau/GEMINI.md`.
- Không tự `git commit` / `git push` trừ khi người dùng yêu cầu. Gemini bị chặn sẵn các lệnh này.
- Trên HPC: không để Gemini chạy việc tính toán nặng trên máy login. Việc nặng đưa qua hàng đợi (Slurm…) do người dùng quyết.
- Không gửi mật khẩu hay khóa bí mật (`.env`, token) cho Gemini.
- Model mặc định là `gemini-4-neon-high`. Người dùng muốn model khác thì đặt `GIAO_GEMINI_MODEL=<tên>` trước lệnh (danh sách: `agy models`).
