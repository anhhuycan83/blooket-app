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

## 🔊 Cài Đặt Giọng Đọc (TTS Voices) — Việt / Anh / Hàn / Trung

Ứng dụng **tự chọn giọng theo nội dung** (`lib/services/tts_service.dart` → `TtsService.detectLanguage`):

| Nội dung trên màn hình | Giọng app yêu cầu | Locale |
|---|---|---|
| Chữ Hàn (Hangul): `안녕하세요` | Korean | `ko-KR` |
| Chữ Hán (Trung): `你好` | Chinese | `zh-CN` |
| Tiếng Việt có dấu: `Địa Lý`, `Tên bạn là gì?` | Vietnamese | `vi-VN` |
| Còn lại (Anh Văn, Toán, TOEIC, Cambridge) | English | `en-US` |

**Thứ tự nhận diện:** Hangul → Hán → Việt (có dấu) → Anh.

> ⚠️ **Quan trọng:** nếu máy chưa cài voice của ngôn ngữ đó, trình duyệt sẽ **tự fallback** sang giọng khác → nghe ngọng/sai dù app đã yêu cầu đúng locale.
> ⇒ Cài voice **trước**, rồi mới đánh giá chất lượng đọc.

### 0️⃣ Tuỳ chỉnh tốc độ đọc trong app

`Cài đặt ⚙️` → **Giọng đọc & Tốc độ**:

| Mục | Giá trị |
|---|---|
| Mặc định | **1.00x** (tốc độ bình thường) |
| Phạm vi | `0.50x` – `2.00x` (bước `0.05`) |
| Mức nhanh chọn | `0.75x` · `1.00x` · `1.25x` · `1.50x` |
| Nghe thử | 4 nút: 🇻🇳 Việt · 🇬🇧 Anh · 🇰🇷 Hàn · 🇨🇳 Trung |
| Lưu trữ | `shared_preferences` key `blooket_speech_rate` |

> Kỹ thuật: Android `TextToSpeech.setSpeechRate()` và Web `SpeechSynthesisUtterance.rate` đều dùng thang **1.0 = bình thường**, nên giá trị trong app là trực tiếp.

---

### 1️⃣ Laptop — Chrome / Edge (Windows)

Chrome và Edge trên Windows dùng chung engine **SAPI voices** của hệ điều hành (không tự tải voice riêng).

**Windows 11:** `Settings` → `Time & Language` → `Speech` → mục **Voices** → **Add voices** → chọn:
* `Vietnamese` (Tiếng Việt)
* `Korean` (한국어)
* `Chinese (Simplified)` (中文)
→ **Add** → chờ tải xong → **khởi động lại Chrome**.

**Windows 10:** `Settings` → `Time & Language` → **Speech** → **Add voices** → chọn tương tự.

💡 **Mẹo chất lượng:** Microsoft **Edge** có bộ giọng *Natural* (Azure neural) tự nhiên hơn hẳn giọng SAPI mặc định của Chrome. Nếu ưu tiên giọng hay trên PC → dùng Edge mở `https://blooket.huypham.io.vn`.

---

### 2️⃣ iPad — Chrome / Safari (iOS)

iOS **không** cho trình duyệt tự cài voice; Chrome iOS dùng `WKWebView` nên **dùng chung bộ voice hệ thống với Safari**.

`Settings` → **Accessibility** → **Spoken Content** → **Voices** → chọn ngôn ngữ:

| Ngôn ngữ | Voice gợi ý |
|---|---|
| Vietnamese | **Linh** |
| Korean | **Yuna** / Sora |
| Chinese (Mandarin) | **Tingting** / Meijia |

→ Bấm biểu tượng ☁️ để **tải** → chờ đến khi hết icon tải.

* Nếu không thấy mục **Voices**: bật trước **Speech Selection** hoặc **Speak Screen**.
* iOS **bắt buộc chạm (tap)** vào nút loa mới phát âm — chính sách autoplay của Safari/WKWebView. Không thể tự động đọc khi mở trang.

---

### 3️⃣ Android — Chrome (và app APK)

Android dùng engine TTS của hệ thống (**Google TTS**). **Chrome Android và app APK dùng chung engine** ⇒ cài 1 lần, cả hai đều có voice.

`Cài đặt` → `Hệ thống` → `Ngôn ngữ và nhập liệu` → **Chuyển văn bản thành giọng nói** (Text-to-speech output) → **Google TTS** → ⚙️ **Cài đặt dữ liệu giọng nói** → tải:
* `Tiếng Việt`
* `한국어 (Korean)`
* `中文 (Chinese)`

*(Máy Samsung: `Cài đặt` → `Quản lý chung` → `Ngôn ngữ và nhập liệu` → `Chuyển văn bản thành giọng nói` → chọn `Google TTS` / `Samsung TTS` → cài giọng.)*

* Chưa có Google TTS → cài **Google Text-to-Speech** trên Play Store.
* Ngôn ngữ ưu tiên trong Google TTS **không ảnh hưởng** — app luôn gọi `setLanguage()` theo nội dung từng thẻ.

---

### 4️⃣ Bảng tổng hợp nhanh

| Thiết bị | Engine TTS | Đường dẫn cài voice | Voice gợi ý |
|---|---|---|---|
| **Laptop** (Chrome/Edge) | Windows SAPI | Settings → Time & Language → Speech → Add voices | Vietnamese, Korean, Chinese (Simplified) |
| **Laptop** (Edge) | Azure Neural *(tốt nhất)* | Tự có sẵn | — |
| **iPad** (Chrome/Safari) | iOS SpeechSynthesis | Settings → Accessibility → Spoken Content → Voices | Linh / Yuna / Tingting |
| **Android** (Chrome + APK) | Google TTS | Settings → System → Languages & input → Text-to-speech → Google TTS → Install voice data | vi, ko, zh-CN |

---

### 5️⃣ Kiểm tra máy đã có voice chưa

**Trên Chrome (Laptop/Android, bật Remote Debugging):** mở DevTools → tab **Console**, dán:

```js
speechSynthesis.getVoices()
  .filter(v => /^(vi|ko|zh)/i.test(v.lang))
  .map(v => `${v.lang} — ${v.name}`)
```

* Ra danh sách ⇒ đã có voice tương ứng.
* Ra `[]` ⇒ **chưa cài** → làm theo mục 1–3.

**Trên iPad:** kiểm tra trực tiếp trong `Settings → Accessibility → Spoken Content → Voices` (voice chưa tải sẽ có icon ☁️).

---

### 6️⃣ Xử lý sự cố

| Triệu chứng | Nguyên nhân | Cách xử lý |
|---|---|---|
| Bấm loa mà **không có tiếng** | Autoplay policy (Safari/Chrome) | Phải bấm trực tiếp vào nút loa (user gesture) |
| Tiếng Hàn đọc **giọng Anh** | Chưa cài voice Korean | Cài voice theo mục 1–3 |
| Tiếng Việt **mất dấu** | Voice không phải `vi-VN` | Chọn đúng voice Vietnamese |
| Vừa cài voice nhưng **vẫn giọng cũ** | Danh sách voice cache trong tab | Tải lại trang (F5) hoặc mở tab mới |
| Đọc **quá nhanh / quá chậm** | Tốc độ `0.45` trong `TtsService` | Chỉnh `setSpeechRate()` trong `tts_service.dart` |
| Giọng Hàn đọc **lẫn phiên âm Latin** | Đã xử lý ở `v1.0.11` | Cập nhật app/web lên `v1.0.11+` |

---

## 📱 Hướng Dẫn Dành Cho AI Agents

* Đọc kỹ file `AGENTS.md` và `NEXT_BUILD_NOTES.md` trước khi thực hiện bất kỳ thay đổi nào.
* Tuyệt đối không đẩy code trực tiếp lên `main` nếu chưa qua kiểm thử trên nhánh `uat`.
