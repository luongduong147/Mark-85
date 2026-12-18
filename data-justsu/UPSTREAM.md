# Nguồn

- Upstream: https://github.com/nimrodfisher/data-analytics-skills (Nimrod Fisher, giấy phép MIT, xem `LICENSE`)
- Commit: `edf0420f40fb7f5889f846e93740d8cfea813ccf` (2026-12-13)
- Đã nhập: 26 playbook vào `jutsu/`, 8 workflow vào `workflows/`, agent `analysis-reviewer`, output style `analyst`.
- Đã đổi khi nhập: thêm `from __future__ import annotations` vào script để chạy được trên Python 3.8; SKILL.md của từng skill con thành PLAYBOOK.md; đường dẫn `${CLAUDE_PLUGIN_ROOT}` trong agent đổi sang `<data-justsu>/jutsu/`.
- Không nhập: hooks (`sql_guard.py`, `session_context.py`), vì phải sửa settings.json mới chạy được.

Muốn cập nhật thì chạy `./scripts/sync_upstream.sh`. Phần định tuyến tiếng Việt nằm trong `SKILL.md`, script không ghi đè file này.
