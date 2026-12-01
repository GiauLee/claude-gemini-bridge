#!/usr/bin/env bash
# Cài cầu nối "Claude ra lệnh cho Gemini" trên máy này. Chạy lại nhiều lần không sao.
#   bash cai-dat.sh
# Biến tùy chọn: BO_THU_AGY=1  -> bỏ qua bước kiểm tra đăng nhập agy và chạy thử (dùng khi thử nghiệm cài đặt)
#                KHONG_CAI_AGY=1 -> không tự cài agy khi máy chưa có
set -euo pipefail

REPO="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
PATH_GOC="$PATH"   # PATH lúc bắt đầu, để biết ~/.local/bin có sẵn trong PATH của người dùng không
GIO="$(date +%Y%m%d-%H%M%S)"
xanh() { printf '\033[32m%s\033[0m\n' "$*"; }
vang() { printf '\033[33m%s\033[0m\n' "$*"; }
do_() { printf '\033[31m%s\033[0m\n' "$*" >&2; }
saoluu() { [ -f "$1" ] && cp -p "$1" "$1.bak-$GIO" && echo "  (đã sao lưu $1.bak-$GIO)" || true; }

echo "== 1/5 Kiểm tra máy =="
thieu=0
# Claude Code có thể là lệnh `claude` trong terminal HOẶC tiện ích VS Code (kể cả VS Code Remote-SSH trên HPC)
ext="$(ls -d "$HOME"/.vscode*/extensions/anthropic.claude-code-* "$HOME"/.vscode-server*/extensions/anthropic.claude-code-* 2>/dev/null | tail -1 || true)"
if command -v claude >/dev/null 2>&1; then xanh "  ✓ Claude Code: $(command -v claude)"
elif [ -n "$ext" ]; then xanh "  ✓ Claude Code (tiện ích VS Code): $(basename "$ext")"
else
  vang "  ! Chưa thấy Claude Code (lệnh claude hay tiện ích VS Code). Vẫn cài tiếp; cài Claude Code sau:"
  vang "      curl -fsSL https://claude.ai/install.sh | bash   (hoặc cài tiện ích \"Claude Code\" trong VS Code)"
fi
if command -v python3 >/dev/null 2>&1; then xanh "  ✓ python3"; else do_ "  ✗ Chưa có python3 (cần để gộp file cài đặt)"; thieu=1; fi
glibc_cu=0
glibc="$(ldd --version 2>/dev/null | head -1 | grep -oE '[0-9]+\.[0-9]+$' || true)"
if [ -n "$glibc" ]; then
  if printf '%s\n2.28\n' "$glibc" | sort -V -C 2>/dev/null && [ "$glibc" != "2.28" ]; then
    do_ "  ✗ glibc $glibc < 2.28: Antigravity không chạy được trên máy này"; thieu=1; glibc_cu=1
  else xanh "  ✓ glibc $glibc"; fi
fi
# Trình cài của agy đặt lệnh vào ~/.local/bin, có thể chưa nằm trong PATH: thêm vào cho lần cài này
export PATH="$PATH:$HOME/.local/bin"
# Chưa có agy thì tự cài (trừ khi KHONG_CAI_AGY=1 hoặc glibc quá cũ)
LENH_CAI_AGY="curl -fsSL https://antigravity.google/cli/install.sh | bash"
if ! command -v agy >/dev/null 2>&1 && [ "${KHONG_CAI_AGY:-0}" != 1 ] && [ "$glibc_cu" = 0 ]; then
  if command -v curl >/dev/null 2>&1; then
    vang "  ! Chưa có Antigravity CLI (agy), đang cài: $LENH_CAI_AGY"
    if bash -o pipefail -c "$LENH_CAI_AGY"; then hash -r
    else do_ "  ✗ Cài agy không thành công (xem lỗi ở trên)"; fi
  else do_ "  ✗ Chưa có curl để tự cài agy"; fi
fi
if command -v agy >/dev/null 2>&1; then xanh "  ✓ Antigravity CLI: $(command -v agy) ($(agy --version 2>/dev/null | head -1))"; else
  do_ "  ✗ Chưa có Antigravity CLI (agy). Cài tay:  $LENH_CAI_AGY"; thieu=1; fi
[ "$thieu" = 0 ] || { do_ "Cài các phần còn thiếu ở trên rồi chạy lại: bash $REPO/cai-dat.sh"; exit 1; }

if [ "${BO_THU_AGY:-0}" != 1 ]; then
  echo "  Kiểm tra agy đã đăng nhập (mất ~10-30 giây)..."
  if out="$(timeout 180 agy -p 'Trả lời đúng một chữ: OK' --mode=plan --print-timeout 2m 2>&1)" && grep -qiw 'ok' <<<"$out"; then
    xanh "  ✓ agy đã đăng nhập"
  else
    do_ "  ✗ agy chưa đăng nhập hoặc lỗi:"; echo "$out" | tail -5 >&2
    cat >&2 <<HD
  Đăng nhập: chạy  $(command -v agy)  -> chọn "Google OAuth".
  Qua SSH (HPC): agy in ra một đường link -> mở link trên máy của bạn, đăng nhập Google -> dán mã hiện ra vào terminal.
  Xong gõ /exit rồi chạy lại cài đặt.
HD
    exit 1
  fi
fi

echo "== 2/5 Cài lệnh giao-gemini =="
mkdir -p "$HOME/.local/bin"
chmod +x "$REPO/bin/giao-gemini"
ln -sfn "$REPO/bin/giao-gemini" "$HOME/.local/bin/giao-gemini"
xanh "  ✓ $HOME/.local/bin/giao-gemini -> $REPO/bin/giao-gemini"
case ":$PATH_GOC:" in *":$HOME/.local/bin:"*) ;; *)
  vang "  ! ~/.local/bin chưa có trong PATH. Thêm dòng sau vào ~/.bashrc rồi mở lại terminal:"
  vang '      export PATH="$HOME/.local/bin:$PATH"' ;; esac

echo "== 3/5 Gộp khối chặn lệnh vào cài đặt của agy =="
SET="$HOME/.gemini/antigravity-cli/settings.json"
mkdir -p "$(dirname "$SET")"
saoluu "$SET"
python3 - "$SET" "$REPO/cau-hinh/chan-lenh.json" <<'PY'
import json, os, sys
path, chan_path = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path) and os.path.getsize(path) > 0:
    with open(path, encoding='utf-8') as f:
        data = json.load(f)
chan = json.load(open(chan_path, encoding='utf-8'))
perm = data.setdefault('permissions', {})
them = 0
for key in ('deny', 'ask'):
    cur = perm.setdefault(key, [])
    for rule in chan.get(key, []):
        if rule not in cur:
            cur.append(rule); them += 1
with open(path, 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2); f.write('\n')
print(f"  ✓ {path}: thêm {them} quy tắc (giữ nguyên các cài đặt khác)")
PY

echo "== 4/5 Thêm chỉ dẫn cho Claude (~/.claude/CLAUDE.md) =="
CMD="$HOME/.claude/CLAUDE.md"
mkdir -p "$(dirname "$CMD")"
saoluu "$CMD"
python3 - "$CMD" "$REPO/cau-hinh/chi-dan-claude.md" "$REPO" <<'PY'
import os, re, sys
path, src, repo = sys.argv[1], sys.argv[2], sys.argv[3]
START, END = '<!-- giao-gemini:start -->', '<!-- giao-gemini:end -->'
body = open(src, encoding='utf-8').read().strip()
block = f"{START}\n<!-- Do repo cầu nối tạo ({repo}); sửa trong repo rồi chạy lại cai-dat.sh -->\n{body}\n{END}"
old = open(path, encoding='utf-8').read() if os.path.exists(path) else ''
if START in old and END in old:
    new = re.sub(re.escape(START) + r'.*?' + re.escape(END), lambda m: block, old, flags=re.S)
    action = 'cập nhật'
else:
    new = (old.rstrip() + '\n\n' if old.strip() else '') + block + '\n'
    action = 'thêm'
open(path, 'w', encoding='utf-8').write(new)
print(f"  ✓ {path}: đã {action} đoạn chỉ dẫn")
PY

echo "== 5/5 Thử cầu nối =="
if [ "${BO_THU_AGY:-0}" = 1 ]; then
  vang "  (bỏ qua vì BO_THU_AGY=1)"
else
  tmp="$(mktemp -d)"
  if (cd "$tmp" && "$HOME/.local/bin/giao-gemini" --chi-doc "Trả lời đúng câu: cầu nối hoạt động" >/dev/null 2>&1); then
    xanh "  ✓ giao-gemini gọi được Gemini"
  else
    vang "  ! Chạy thử chưa được, xem nhật ký mới nhất trong ~/.cache/giao-gemini/"
  fi
  rm -r -- "$tmp" 2>/dev/null || true
fi

echo
xanh "Xong. Mở Claude Code trong thư mục dự án và nói: \"giao cho Gemini làm …\""
echo "Mẫu luật cho dự án mới: $REPO/mau/GEMINI.md  ·  mẫu quyền: $REPO/mau/.giao-gemini-quyen.json"
