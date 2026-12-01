# Luật cho Gemini trong dự án <TÊN DỰ ÁN>

File này được Antigravity CLI (`agy`) đọc tự động mỗi lần chạy trong thư mục này. Khi yêu cầu trái với luật ở đây, dừng lại và hỏi.
Giới hạn của Antigravity: 24 KB mỗi file.

## 1. Dự án là gì
- Mục đích: <mô tả ngắn>.
- Ngôn ngữ, thư viện chính: <vd Python 3.11, PyTorch / Next.js…>.
- Thư mục quan trọng:
  - `<thư mục>`: <nội dung>
- Đọc trước khi làm: <README, tài liệu thiết kế…>

## 2. Cách làm việc
- Trả lời bằng tiếng Việt, ngắn gọn, dễ hiểu.
- Chỉ làm đúng việc được giao. Thấy lỗi khác thì ghi vào báo cáo, đừng tự sửa.
- Việc lớn hoặc chưa rõ: nói cách hiểu và hỏi trước.
- Báo cáo trung thực. Chưa kiểm tra được thì nói rõ.

## 3. Điều cấm
1. Không `git commit`, `git push`.
2. Không xóa file, thư mục dữ liệu, kết quả thí nghiệm khi chưa hỏi.
3. Không in ra hay chép ra ngoài mật khẩu, token, file `.env`.
4. Không chạy việc tính toán nặng trên máy login (HPC). Chỉ chạy thử nhỏ.
5. <điều cấm riêng của dự án>

## 4. Kiểm tra sau khi sửa
- <lệnh test, vd `pytest -q` / `npx tsc --noEmit`>
- <lệnh kiểm tra kiểu / lint>

## 5. Mẹo đã gặp
- <ghi lại các lỗi hay gặp, cách xử lý>
