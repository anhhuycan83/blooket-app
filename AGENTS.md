# AGENTS.md — frontend (con trỏ + luật riêng của repo)

Toàn bộ tài liệu trạng thái, handoff, runbook và luật chung nằm trong repo **private**
`blooket-docs` (workspace mount tại `docs/`). Trước khi làm việc, đọc:

1. `docs/project/AGENTS.md` — luật dự án đầy đủ (branching, CI/CD, subject ID, version)
2. `docs/project/HANDOFF.md` — trạng thái hiện tại và việc tiếp theo
3. `docs/project/NEXT_BUILD_NOTES.md` §7 — runbook Web/CDN

Nếu `docs/` không mở được: chạy `tools\link-workspace.ps1 -Workspace <thư mục workspace>`.

## Luật riêng của repo frontend

* Mọi thay đổi đi qua **`uat`** trước; `main` chỉ nhận khi bản Firebase đã được xác nhận.
* Mỗi lần merge `uat`: tăng `version:` trong `pubspec.yaml`, cập nhật
  `lib/services/release_notes_data.dart` và `RELEASE_NOTES.md` (file release notes nằm trong
  repo này, không thuộc `blooket-docs`).
* Push `uat` ⇒ Web production cập nhật + APK lên Firebase; push `main` ⇒ AAB lên Google Play internal.
* **iOS / TestFlight chưa triển khai** — không tự thêm file/workflow iOS.
* Icon môn học được hỗ trợ: `school`, `calculate`, `science`, `public`, `headphones`, `menu_book`.
* Dữ liệu offline của app nằm ở `assets/data/`; giữ đồng bộ với `backend/data/` khi thêm bài.
