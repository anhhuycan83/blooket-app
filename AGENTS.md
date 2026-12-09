# AGENTS.md — Hướng Dẫn Ngữ Cảnh Dự Án Blooket Ôn Luyện

Khi bắt đầu làm việc trong workspace `android-blooket` ở bất kỳ session nào, hãy tuân thủ các nguyên tắc sau:

1. **Đọc `HANDOFF.md` trước tiên** (trạng thái hiện tại, việc tiếp theo, secrets ở đâu), sau đó `NEXT_BUILD_NOTES.md` (backlog + runbook Armbian §6 + Web/CDN §7).
2. **Kiến trúc 2 repo tách biệt:**
   * `backend/` -> `https://github.com/anhhuycan83/blooket-backend.git` (API Node.js + dữ liệu Server-Driven UI tại `backend/data/`).
   * `frontend/` -> `https://github.com/anhhuycan83/blooket-app.git` (Flutter Web & Android).
3. **Chiến thuật Git Branching & CI/CD (BẮT BUỘC TUÂN THỦ):**
   * **Nhánh `uat` (Pre-release & Backend Deploy):**
     * **Frontend:** Mọi thay đổi code frontend từ các nhánh feature (`feat/*`, `fix/*`) **phải merge vào `uat` trước**. Trước khi merge vào `uat`, phải tăng version (`version: X.Y.Z+build` trong `frontend/pubspec.yaml`, cập nhật `release_notes_data.dart` và `RELEASE_NOTES.md`). Khi push/merge vào `uat`, GitHub Actions (`android_deploy.yml`) sẽ tự động build **file APK** và đẩy lên **Firebase App Distribution** cho nhóm testers (`blooket-app-tester`).
     * **Backend:** Mọi thay đổi code/dữ liệu backend từ feature branch **merge vào `uat` để tự động kích hoạt CI/CD deploy lên máy chủ Armbian**.
   * **Nhánh `main` (Production Release):**
     * **Frontend:** Chỉ merge code từ `uat` sang `main` khi phiên bản test trên Firebase đã được xác nhận sẵn sàng phát hành. Khi merge vào `main`, GitHub Actions sẽ tự động build **file AAB** đẩy lên **Google Play Console**.
     * **Web:** deploy **từ `uat`** (không phải `main`) — push `uat` là Web Production cập nhật ngay. `main` chỉ dùng cho Google Play AAB. Hotfix push thẳng `main` thì chạy workflow tay (`workflow_dispatch`).
     * **Backend:** Merge từ `uat` sang `main` để đồng bộ và lưu trữ mốc release ổn định.
4. **Tính tương thích ngược giữa Backend và App cũ:**
   * Backend Server-Driven UI hoàn toàn tương thích ngược 100% với app version cũ trên `main`.
   * Các bài học hoặc môn mới bổ sung trên Backend được app cũ nạp động tự nhiên, không gây lỗi hay crash.
5. **Version độc lập giữa Backend & Frontend:**
   * **Backend:** Mỗi lần sửa dữ liệu (`data/`) hoặc code (`src/`) ở `backend/`, phải tăng `"backendVersion"` trong `backend/data/curriculum_tree.json` (và `"version"` trong `backend/package.json` khi sửa code API).
   * **Frontend:** Quản lý qua `frontend/pubspec.yaml` và `frontend/lib/services/release_notes_data.dart`.
6. **Quy ước Subject ID hiện hành (không đặt trùng):**
   * Lớp 5 (`grade: 5`): `english`, `math`, `science` (Cambridge EN), `geography` (Địa Lý), `science_vn` (Khoa Học 5 Tiếng Việt HK1), `korean` (Tiếng Hàn Korea).
   * Khối Lớp / Tab (`grades`): `g5` (Lớp 5), `g6` (Lớp 6), `g7` (Lớp 7), `toeic` (TOEIC), `korea` (Tiếng Hàn).
   * TOEIC (`grade: 0`): `ets_2026_lc`, `ets_2026_rc`, `ets_2026_all` (placeholder: `ets_2024`, `ets_2023`).
   * Icon Flutter hiện có sẵn trên bản live: `school`, `calculate`, `science`; giao diện cũng hỗ trợ `public`, `headphones`, `menu_book`.
7. **Trạng thái nền tảng:**
   * Đang chạy **Web** & **Android** (Google Play Closed Testing 14 ngày & Firebase Tester).
   * **iOS / TestFlight chưa triển khai** vào thời điểm này — không tự động thêm file/workflow iOS khi chưa có yêu cầu.

---

## Ghi chú xác thực Git Bitbucket (Tài khoản công ty Hudson)
* Link tập trung duy nhất để tạo Token cho Git commands trên Bitbucket:
  👉 **https://id.atlassian.com/manage-profile/security/api-tokens**
* **Bắt buộc phải cấp đầy đủ 6 quyền (permissions/scopes):**
  1. `read:user:bitbucket`
  2. `read:workspace:bitbucket`
  3. `read:repository:bitbucket`
  4. `write:repository:bitbucket`
  5. `read:pullrequest:bitbucket`
  6. `write:pullrequest:bitbucket`
* Profile git tương ứng lưu tại: `C:\Users\huy\.gitconfig-hudson` (tự động nạp khi làm việc với repo Bitbucket).
