# Blooket Ôn Luyện — Frontend (Flutter Multiplatform)

Ứng dụng ôn luyện kiến thức tương tác theo phong cách Blooket (Flashcard 3D & Flag Cards Game) dành cho học sinh Lớp 5, người luyện thi TOEIC, v.v.

---

## 🚀 Chiến Thuật Phân Nhánh Git (Git Branching Strategy) & CI/CD Pipeline

Dự án áp dụng quy trình kiểm thử trước phát hành nghiêm ngặt qua 2 nhánh chính (`uat` và `main`):

```
[feature/fix branches]
         │
         ▼ (Merge sau khi tăng version trong pubspec.yaml)
       [uat] ─┬─► android_deploy.yml : Build APK Release ─► Firebase App Distribution (blooket-app-tester)
         │    └─► deploy.yml         : Build Web Release ─► Armbian Server (blooket.huypham.io.vn)
         │        (Web Production cập nhật NGAY từ uat — test được trên iPad/PC/Chrome)
         │
         ▼ (Sau khi testers xác nhận đạt chuẩn)
      [main] ───► android_deploy.yml : Build AAB Release ─► Google Play Console (Closed Testing / Production)
```

> **Web deploy CHỈ chạy trên `uat`** (chốt 06/12/2026) để tránh deploy lặp vô ích khi merge `main`
> — `rsync` dùng size+mtime nên build mới sẽ upload lại toàn bộ `dist/` (tốn ghi thẻ nhớ microSD của Armbian).
> Vì quy trình chỉ đi `uat → main`, `main` luôn chứa đúng code mà `uat` đã deploy ⇒ không cần deploy lại.
> Hotfix push thẳng `main`: vào Actions → **Build & Deploy Flutter Web** → **Run workflow**.

### 1. Nhánh `uat` (Pre-release + Web Production):
* Mọi tính năng mới, sửa lỗi UI hoặc cập nhật từ các nhánh tính năng (`feat/*`, `fix/*`) **bắt buộc phải merge vào `uat` trước**.
* **Quy tắc bắt buộc:** Trước khi merge vào `uat`, phải tăng phiên bản ứng dụng (`version: X.Y.Z+build`) trong `pubspec.yaml`, cập nhật `lib/services/release_notes_data.dart` và `RELEASE_NOTES.md`.
* Khi code được push/merge vào `uat`, **2 workflow chạy song song**:
  * `android_deploy.yml`: biên dịch **APK Release** → **Firebase App Distribution** cho nhóm `blooket-app-tester`.
  * `deploy.yml`: biên dịch **Web Release** → rsync lên Armbian → restart `blooket-web` ⇒ **Web Production cập nhật ngay**.
  * **Không ảnh hưởng** đến Google Play Store (chỉ `main` mới đẩy AAB lên Play).

### 2. Nhánh `main` (Production Release):
* Chỉ nhận code merge từ nhánh `uat` khi phiên bản thử nghiệm trên Firebase đã đạt độ ổn định và sẵn sàng phát hành.
* Khi merge từ `uat` vào `main`:
  * **Android:** Biên dịch file **AAB (Android App Bundle)** đã ký số bằng Keystore và tự động tải lên **Google Play Console** (track Closed Testing/Production).
  * **Web:** *không* deploy lại (đã deploy từ `uat` với đúng code đó).
  * Phiên bản trên Firebase, Web và Google Play sẽ luôn đồng nhất hoàn toàn.

---

## 🛠️ Cấu Trúc Mã Nguồn

* `lib/models/`: Định nghĩa dữ liệu bài học (`LessonData`, `TheoryCard`, `ExerciseItem`), tiến trình học tập và cây chương trình (`CurriculumTree`).
* `lib/services/`:
  * `data_service.dart`: Nạp dữ liệu Server-Driven UI từ Backend API (`https://blooket-api.huypham.io.vn`), hỗ trợ offline fallback từ `assets/data/`.
  * `tts_service.dart`: Phát âm giọng đọc Text-To-Speech.
  * `storage_service.dart`: Lưu trữ cờ, sao và điểm kỷ lục trên thiết bị.
  * `release_notes_data.dart`: Danh mục lịch sử phiên bản hiển thị trực tiếp trong app.
* `lib/ui/screens/`: Các màn hình danh sách môn học (`subjects_screen.dart`), chọn tuần (`weeks_screen.dart`), bài học lý thuyết Flashcard 3D (`theory_screen.dart`), và Game trắc nghiệm giật cờ Blooket (`flag_cards_game_screen.dart`).

---

## 📱 Hướng Dẫn Dành Cho AI Agents

* Đọc kỹ file `AGENTS.md` và `NEXT_BUILD_NOTES.md` trước khi thực hiện bất kỳ thay đổi nào.
* Tuyệt đối không đẩy code trực tiếp lên `main` nếu chưa qua kiểm thử trên nhánh `uat`.
