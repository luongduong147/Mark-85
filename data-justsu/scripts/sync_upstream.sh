#!/usr/bin/env bash
# sync_upstream.sh: kéo bản mới của nimrodfisher/data-analytics-skills về data-justsu.
#
#   ./scripts/sync_upstream.sh                 # clone từ GitHub
#   ./scripts/sync_upstream.sh /path/to/clone  # dùng bản clone có sẵn
#
# Upstream có 26 skill, xếp trong 6 thư mục nhóm. Ở đây làm phẳng thành jutsu/<skill>/ và đổi
# SKILL.md -> PLAYBOOK.md. Nhờ vậy harness không nạp 26 skill con thành lệnh rời; chỉ router
# data-justsu/SKILL.md được nạp. Phần còn lại giữ nguyên văn.
# Không đồng bộ các phần sau: hooks (cần sửa settings.json), assets README, CI.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
URL="https://github.com/nimrodfisher/data-analytics-skills.git"

if [[ $# -ge 1 ]]; then
  SRC="$(cd "$1" && pwd)"
else
  TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
  git clone --depth 1 -q "$URL" "$TMP/repo"
  SRC="$TMP/repo"
fi

rm -rf "$HERE/jutsu" "$HERE/workflows"
mkdir -p "$HERE/jutsu" "$HERE/workflows" "$HERE/agents" "$HERE/references"

n=0
for skill in "$SRC"/0[1-9]-*/*/; do
  [[ -f "$skill/SKILL.md" ]] || continue
  name="$(basename "$skill")"
  cp -r "$skill" "$HERE/jutsu/$name"
  mv "$HERE/jutsu/$name/SKILL.md" "$HERE/jutsu/$name/PLAYBOOK.md"
  n=$((n + 1))
done

# Máy chạy Python 3.8, còn upstream viết chú thích kiểu theo 3.10 (list[dict], X | None).
# Thêm "from __future__ import annotations" để chú thích không bị đánh giá lúc chạy.
python3 - "$HERE/jutsu" <<'PY'
import ast, pathlib, sys
for p in pathlib.Path(sys.argv[1]).glob("*/scripts/*.py"):
    src = p.read_text(encoding="utf-8")
    if "from __future__ import annotations" in src:
        continue
    tree = ast.parse(src)
    first = tree.body[0] if tree.body else None
    at = first.end_lineno if isinstance(first, ast.Expr) and isinstance(getattr(first, "value", None), ast.Constant) and isinstance(first.value.value, str) else 0
    lines = src.splitlines(keepends=True)
    if at == 0:  # không có docstring: chèn sau shebang / dòng coding nếu có
        while at < len(lines) and lines[at].startswith("#"):
            at += 1
    lines.insert(at, "from __future__ import annotations\n")
    p.write_text("".join(lines), encoding="utf-8")
PY

cp "$SRC"/commands/*.md "$HERE/workflows/"
# Agent upstream trỏ ${CLAUDE_PLUGIN_ROOT}/<nhóm>/<skill>; ở đây là <data-justsu>/jutsu/<skill>.
sed -E 's#\$\{CLAUDE_PLUGIN_ROOT\}/0[1-9]-[a-z-]+/#<data-justsu>/jutsu/#g' \
  "$SRC/agents/analysis-reviewer.md" > "$HERE/agents/analysis-reviewer.md"
cp "$SRC/output-styles/analyst.md" "$HERE/references/analyst-output-style.md"
cp "$SRC/LICENSE" "$HERE/LICENSE"

rev="$(git -C "$SRC" rev-parse HEAD 2>/dev/null || echo unknown)"
date_="$(git -C "$SRC" log -1 --format=%cs 2>/dev/null || echo unknown)"
cat > "$HERE/UPSTREAM.md" <<EOF
# Nguồn

- Upstream: https://github.com/nimrodfisher/data-analytics-skills (Nimrod Fisher, giấy phép MIT, xem \`LICENSE\`)
- Commit: \`$rev\` ($date_)
- Đã nhập: $n playbook vào \`jutsu/\`, 8 workflow vào \`workflows/\`, agent \`analysis-reviewer\`, output style \`analyst\`.
- Đã đổi khi nhập: thêm \`from __future__ import annotations\` vào script để chạy được trên Python 3.8; SKILL.md của từng skill con thành PLAYBOOK.md; đường dẫn \`\${CLAUDE_PLUGIN_ROOT}\` trong agent đổi sang \`<data-justsu>/jutsu/\`.
- Không nhập: hooks (\`sql_guard.py\`, \`session_context.py\`), vì phải sửa settings.json mới chạy được.

Muốn cập nhật thì chạy \`./scripts/sync_upstream.sh\`. Phần định tuyến tiếng Việt nằm trong \`SKILL.md\`, script không ghi đè file này.
EOF

echo "synced $n playbooks from $rev"
