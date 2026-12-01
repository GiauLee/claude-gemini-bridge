# claude-gemini-bridge: Cầu nối Claude ↔ Gemini

Bạn nói chuyện với **Claude Code**. Claude hỏi rõ yêu cầu, viết kế hoạch, rồi **ra lệnh cho Gemini** (Antigravity CLI `agy`, đăng nhập bằng tài khoản Gemini của bạn) làm. Gemini làm xong, Claude soát lại rồi báo bạn.

Dùng được cho **mọi dự án**, trên **mọi máy Linux** (máy bàn, máy chủ, HPC). Sang máy mới chỉ cần `git clone` rồi chạy `bash cai-dat.sh`.

## Cách hoạt động

```mermaid
flowchart TD
    A["👤 Bạn<br/>nói yêu cầu"] --> B["Claude Code<br/>hỏi rõ, chốt lựa chọn"]
    B --> C["Claude viết kế hoạch<br/>ke-hoach/NN-viec.md"]
    C --> D["giao-gemini ke-hoach/NN-viec.md"]
    D --> E["Gemini (agy)<br/>đọc GEMINI.md, sửa code,<br/>chạy lệnh được phép"]
    E --> F{"Gemini có<br/>câu hỏi?"}
    F -- "Có: CÂU HỎI CHO CHỦ" --> G["Claude hỏi lại bạn"]
    G --> H["giao-gemini --tiep 'câu trả lời'"]
    H --> E
    F -- "Không: KẾT QUẢ" --> I["Claude soát lại<br/>git diff, chạy test"]
    I -- "Còn lỗi" --> H
    I -- "Ổn" --> J["👤 Claude báo bạn<br/>(chưa commit)"]
```

**Lớp an toàn:**

| Lớp | Nằm ở đâu | Tác dụng |
|---|---|---|
| Chặn lệnh nguy hiểm | `~/.gemini/antigravity-cli/settings.json` (`deny`) | `git commit/push`, `git clean`, `git reset --hard`, `git restore`, `pkill`, `killall`, `sudo`, `rm -rf` (và các biến thể `rm -fr`, `rm -r -f`…), `shutdown`, `reboot`, `scancel`, `docker system prune` bị chặn ở mọi chế độ |
| Danh sách lệnh được phép khi chạy tự động | `cau-hinh/quyen-mac-dinh.json` hoặc `.giao-gemini-quyen.json` của dự án | Mặc định chỉ được xem/đọc (`ls`, `cat`, `grep`, `git diff`…). Lệnh khác bị từ chối âm thầm |
| Báo khi luật bị sửa | `giao-gemini` | Gemini sửa `.giao-gemini-quyen.json` hoặc `GEMINI.md` thì cuối lần chạy in `CẢNH BÁO:` |
| Luật của dự án | `GEMINI.md` ở gốc dự án | Gemini tự đọc mỗi lần chạy |
| Claude soát lại | `~/.claude/CLAUDE.md` (đoạn `giao-gemini`) | Claude xem `git diff` và chạy test trước khi báo bạn |

## Cài trên máy mới

```mermaid
flowchart TD
    S(["Máy mới"]) --> Q1{"Có Claude Code?<br/>(lệnh claude hoặc<br/>tiện ích VS Code)"}
    Q1 -- Chưa --> I1["Cài Claude Code<br/>(bước 1)"] --> C1
    Q1 -- Có --> C1["git clone repo này<br/>(bước 2)"]
    C1 --> C2["bash cai-dat.sh<br/>(bước 3, tự cài agy nếu chưa có)"]
    C2 --> Q3{"agy đã đăng nhập?"}
    Q3 -- Chưa --> I3["Đăng nhập Google OAuth<br/>(bước 4)"] --> C2
    Q3 -- Rồi --> OK(["Xong: nói với Claude<br/>giao cho Gemini làm …"])
```

### Yêu cầu
- Linux x86_64 hoặc arm64, **glibc ≥ 2.28** (Ubuntu 20+, Debian 10+, RHEL 8+). Kiểm tra: `ldd --version | head -1`
- Có Internet (trên HPC: dùng **máy login**; máy tính toán thường không ra mạng)
- `git`, `python3`, `curl`
- Tài khoản Claude và tài khoản Google (Gemini miễn phí hoặc Google AI Pro/Ultra)

### Bước 1: Claude Code (bỏ qua nếu đã có)
```bash
curl -fsSL https://claude.ai/install.sh | bash
claude        # đăng nhập lần đầu
```
Hoặc cài tiện ích **Claude Code** trong VS Code. Với HPC, dùng **Remote-SSH**.

### Bước 2: Lấy repo này về
```bash
git clone https://github.com/GiauLee/claude-gemini-bridge.git ~/claude-gemini-bridge
```

### Bước 3: Cài
```bash
bash ~/claude-gemini-bridge/cai-dat.sh
```

Lệnh cài làm 5 việc. Trước khi sửa file nào cũng sao lưu ra `*.bak-<giờ>`, và chạy lại nhiều lần cũng không sao.
1. **Kiểm tra máy.** Chưa có Antigravity CLI (`agy`) thì **tự cài** (`curl -fsSL https://antigravity.google/cli/install.sh | bash`). Sau đó kiểm tra `agy` đã đăng nhập chưa: chưa thì dừng lại, làm bước 4 rồi chạy lại lệnh cài.
2. **Tạo lệnh** `~/.local/bin/giao-gemini`, trỏ vào repo này.
3. **Gộp khối chặn lệnh** vào `~/.gemini/antigravity-cli/settings.json`. Cài đặt cũ giữ nguyên.
4. **Thêm đoạn chỉ dẫn** vào `~/.claude/CLAUDE.md`, nằm giữa `<!-- giao-gemini:start -->` và `<!-- giao-gemini:end -->`. Nội dung khác của file giữ nguyên.
5. **Gọi thử Gemini** một lần.

Không muốn tự cài `agy` (ví dụ muốn cài tay)? Chạy `KHONG_CAI_AGY=1 bash ~/claude-gemini-bridge/cai-dat.sh`.

> Từ 18/06/2026, tài khoản Google cá nhân không dùng được **Gemini CLI** (`gemini`) nữa, nên phải dùng Antigravity CLI.

### Bước 4: Đăng nhập Gemini (khi lệnh cài báo chưa đăng nhập)
Nếu báo không thấy lệnh `agy`, thêm `export PATH="$HOME/.local/bin:$PATH"` vào `~/.bashrc` rồi mở lại terminal.
```bash
agy
```
Chọn **Google OAuth**.
- **Qua SSH / HPC:** `agy` in ra một đường link. Mở link đó **trên máy của bạn**, đăng nhập Google, rồi dán mã hiện ra vào terminal.
- Hỏi "trust workspace" thì chọn Có.
- Gõ `/usage` để xem hạn mức, `/exit` để thoát.

Xong thì chạy lại `bash ~/claude-gemini-bridge/cai-dat.sh`.

## Dùng hằng ngày

Mở Claude Code trong thư mục dự án và nói, ví dụ:
- *"Giao cho Gemini thêm phần đọc file cấu hình YAML vào script train.py"*
- *"Để Gemini viết test cho module utils, rồi bạn soát lại"*
- *"Hỏi Gemini xem dự án này cấu trúc thế nào"* (chỉ đọc, không sửa)

Claude sẽ tự lo các bước còn lại.

Bạn cũng có thể tự gọi lệnh:
```bash
cd <thư-mục-dự-án>
giao-gemini ke-hoach/01-them-yaml.md      # giao theo file kế hoạch
giao-gemini "sửa lỗi chính tả trong README"  # giao bằng câu ngắn
giao-gemini --chi-doc "dự án này làm gì?"  # chỉ đọc, không sửa
giao-gemini --tiep "dùng phương án A"      # trả lời câu hỏi Gemini vừa hỏi (giữ chế độ lần trước)
```

| Mục | Chi tiết |
|---|---|
| Nhật ký | `~/.cache/giao-gemini/` |
| `--tiep` | Nối vào phiên `agy` gần nhất, nên đừng mở `agy` tay xen giữa. Lần trước là `--chi-doc` thì vẫn chỉ đọc |
| Giới hạn thời gian mỗi lần | 60 phút. Đổi bằng `GIAO_GEMINI_TIMEOUT=2h giao-gemini …` |
| Model | Mặc định `gemini-4-neon-high`, không phụ thuộc `/model` đang chọn trong `agy`. Đổi bằng `GIAO_GEMINI_MODEL=gemini-4-hydrogen-high giao-gemini …`; xem danh sách: `agy models` |

### Chuẩn bị cho một dự án mới (nên làm)
1. **Luật cho Gemini:** chép `mau/GEMINI.md` vào gốc dự án rồi điền: dự án là gì, điều cấm, lệnh kiểm tra.
   ```bash
   cp ~/claude-gemini-bridge/mau/GEMINI.md ./GEMINI.md
   ```
   Hoặc nhờ Claude: *"tạo GEMINI.md cho dự án này từ mẫu của cầu nối"*.
2. **Cho Gemini chạy thêm lệnh** (test, build…): chép `mau/.giao-gemini-quyen.json` vào gốc dự án rồi sửa danh sách `allow`. Mẫu này đã thêm `pytest`, `npm test`, `npx tsc`, `npx eslint`.
   ```bash
   cp ~/claude-gemini-bridge/mau/.giao-gemini-quyen.json .
   ```
   Viết quy tắc theo dạng `"command(<lệnh mở đầu>)"`, ví dụ `"command(python scripts/check.py)"`. Giữ nguyên `deny`.

## Cập nhật / gỡ bỏ

**Cập nhật:**
```bash
cd ~/claude-gemini-bridge && git pull && bash cai-dat.sh
```

**Gỡ bỏ:**
```bash
rm ~/.local/bin/giao-gemini
# Xóa đoạn giữa <!-- giao-gemini:start --> và <!-- giao-gemini:end --> trong ~/.claude/CLAUDE.md
# (Tùy chọn) bỏ các quy tắc đã thêm trong ~/.gemini/antigravity-cli/settings.json, có bản .bak để khôi phục
```

## Lỗi hay gặp

| Hiện tượng | Cách xử lý |
|---|---|
| `cai-dat.sh` báo agy chưa đăng nhập | Chạy `agy`, đăng nhập (bước 4), `/exit`, rồi chạy lại cài đặt |
| `cai-dat.sh` cài agy không được | Xem lỗi in ra; cài tay `curl -fsSL https://antigravity.google/cli/install.sh \| bash` rồi chạy lại cài đặt |
| `giao-gemini: command not found` | Thêm `export PATH="$HOME/.local/bin:$PATH"` vào `~/.bashrc`, mở lại terminal (hoặc khởi động lại VS Code) |
| Gemini nói lệnh bị từ chối / không chạy được test | Lệnh chưa có trong danh sách `allow`. Thêm vào `.giao-gemini-quyen.json` của dự án (mục trên) |
| Đăng nhập lỗi "keyring" trên máy không màn hình (HPC) | `agy` lưu đăng nhập vào keyring của hệ điều hành. Thử đăng nhập lại qua link; vẫn lỗi thì xem nhật ký `~/.gemini/antigravity-cli/cli.log` |
| Báo model không tồn tại / hết hạn mức của model | Chạy `agy models` xem tên model còn dùng được, rồi đặt `GIAO_GEMINI_MODEL=<tên>` |
| Gemini chậm hoặc ngừng giữa chừng | Có thể hết hạn mức: mở `agy`, gõ `/usage`. Gói Pro hồi mỗi 5 giờ, gói miễn phí theo tuần |
| `glibc … < 2.28` | Máy quá cũ, Antigravity không chạy được. Dùng máy khác hoặc container |

## Thành phần

| File | Vai trò |
|---|---|
| `cai-dat.sh` | Cài lên máy hiện tại |
| `bin/giao-gemini` | Lệnh giao việc (Claude gọi) |
| `cau-hinh/chan-lenh.json` | Lệnh bị cấm, gộp vào cài đặt của `agy` |
| `cau-hinh/quyen-mac-dinh.json` | Quyền khi chạy tự động (mặc định chỉ đọc) |
| `cau-hinh/chi-dan-claude.md` | Chỉ dẫn chèn vào `~/.claude/CLAUDE.md` |
| `mau/GEMINI.md` | Mẫu luật cho Gemini trong một dự án |
| `mau/ke-hoach.md` | Mẫu file kế hoạch Claude viết |
| `mau/.giao-gemini-quyen.json` | Mẫu quyền riêng của một dự án |
