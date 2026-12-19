# HỌC VUI - NHẬT KÝ PHÁT HÀNH (RELEASE NOTES)

Tất cả các thay đổi, tính năng mới và các bản sửa lỗi (bug fixes) cho từng phiên bản của ứng dụng Web, Android và iOS.

---

## [v1.0.25] - 2026-12-19 (Build 25)
### Tiếng Hàn (Korea):
* Thêm Bài 6: 50+ câu giao tiếp hằng ngày (chào hỏi, câu hỏi thông dụng, điện thoại, mua sắm, đi lại).
* Thêm Bài 7: Mua sắm, đi lại và cảm xúc thực tế.
* Cập nhật dữ liệu offline và curriculum cho môn Tiếng Hàn.

---

## ✨ [v1.0.24] - 2026-12-11 (Build 24)
### Bài học và danh sách môn:
* Bổ sung bài học tuần 10, 11 và 14 cho Tiếng Anh, Toán và Science lớp 5, bao gồm dữ liệu học offline; giữ lại các bài ôn học kỳ 1 hiện có.
* Ẩn môn Tiếng Hàn trùng trong danh sách Lớp 5; vẫn truy cập qua tab Tiếng Hàn.

---

## ✨ [v1.0.23] - 2026-12-11 (Build 23)
### Trải nghiệm ôn tập:
* Cho phép bật hoặc tắt xáo trộn đáp án; lựa chọn được lưu trên thiết bị.
* Mở rộng thẻ lý thuyết, đưa nút điều hướng xuống gần cuối màn hình.
* Bỏ thanh chuyển khối khỏi màn hình danh sách bài học.
* Cập nhật chính sách quyền riêng tư về tùy chọn xáo trộn được lưu cục bộ.

---

## ✨ [v1.0.22] - 2026-12-11 (Build 22)
### Biểu tượng:
* Đồng bộ biểu tượng Học Vui trên launcher Android, tab trình duyệt và ứng dụng Web được cài đặt.

---

## ✨ [v1.0.21] - 2026-12-10 (Build 21)
### Cập nhật:
* Đổi tên ứng dụng thành Học Vui; giữ nguyên dữ liệu và cài đặt hiện có.
* Bỏ các tab Lớp 6, Lớp 7 và dòng thông tin ở màn hình chính.
* Sửa bố cục nhãn “Mới” trong nhật ký phát hành trên màn hình hẹp.
* Cập nhật chính sách quyền riêng tư và cách truy cập từ ứng dụng.

---

## ✨ [v1.0.20] - 2026-12-10 (Build 20)
### Giao diện và học tập:
* Làm mới giao diện Botanical Mint trên Android và Web.
* Giữ kết quả trắc nghiệm tức thời, không lưu kết quả.
* Gỡ tiến độ, cờ và thành tích; xóa dữ liệu cũ trên thiết bị, giữ cài đặt giọng đọc.

---

## ✨ [v1.0.19] - 2026-12-09 (Build 19)
### Giao diện:
* Bổ sung biểu tượng địa cầu và tai nghe cho các môn học tương ứng.

---

## 🛠️ [v1.0.18] - 2026-12-09 (Build 18)
### Tốc độ giọng đọc Android:
* Quy đổi 1.00x thành tốc độ bình thường theo thang của `flutter_tts`; Web giữ nguyên 1.00x.
* Chuyển thiết lập Android cũ đã lưu sang thang mới một lần; giá trị sau chuyển đổi được giới hạn ở 2.00x.

---

## 🛠️ [v1.0.17] - 2026-12-09 (Build 17)
### Tối ưu edge-to-edge Android:
* Áp dụng cấu hình edge-to-edge sau khi Flutter Activity khởi tạo.
* Cấu hình AppBar chỉ đặt độ sáng biểu tượng; không gửi màu status/navigation bar qua các API Window đã deprecated.

---

## 🛠️ [v1.0.16] - 2026-12-09 (Build 16)
### Tương thích Android:
* Cập nhật Flutter và Android build tools; bật edge-to-edge bằng `WindowCompat.enableEdgeToEdge`.
* Cấu hình đóng gói Android App Bundle với native library alignment 16 KB.
* Cập nhật Google Fonts tương thích Dart của Flutter 3.50 và đồng bộ SDK Web/Android.

---

## 🛠️ [v1.0.15] - 2026-12-09 (Build 15)
### Gỡ bỏ:
* Gỡ trang CV khỏi website công khai tại `/cv`.

---

## ✨ [v1.0.14] - 2026-12-09 (Build 14)
### Tính năng mới:
* Thêm CV dạng HTML/CSS responsive tại `/cv`, không công khai thông tin liên hệ riêng tư và yêu cầu công cụ tìm kiếm không lập chỉ mục.

---

## 🛠️ [v1.0.13] - 2026-12-08 (Build 13)
### 🐛 Sửa lỗi & bảo trì:
* Cập nhật AndroidX Fragment để khắc phục cảnh báo thư viện phiên bản cũ trên Google Play.

---

## 🚀 [v1.0.12] - 2026-12-07 (Build 12)
### ✨ Tính năng mới & Cải tiến:
* **Hỗ trợ tiếng Trung (zh-CN):**
  * Tự nhận diện chữ Hán (CJK: `U+4E00–U+9FFF`, `U+3400–U+4DBF`) → chọn giọng `zh-CN`.
  * Nâng tổng số ngôn ngữ đọc tự động lên **4**: Việt (`vi-VN`), Anh (`en-US`), Hàn (`ko-KR`), Trung (`zh-CN`).
* **Tuỳ chỉnh tốc độ giọng đọc (Cài đặt → Giọng đọc & Tốc độ):**
  * Thanh trượt **0.50x – 2.00x**, 4 mức nhanh chọn: 0.75x / 1.00x / 1.25x / 1.50x.
  * Nút **Nghe thử** riêng cho từng ngôn ngữ (🇻🇳 Việt · 🇬🇧 Anh · 🇰🇷 Hàn · 🇨🇳 Trung).
  * Tốc độ được lưu trên thiết bị (`shared_preferences`) và áp dụng ngay.

### 🐛 Sửa lỗi (Bug Fixes):
* **Tốc độ đọc mặc định: `0.45` → `1.00`** (tốc độ bình thường). Trước đây app ép đọc rất chậm nên nghe thiếu tự nhiên, đặc biệt với tiếng Hàn.

---

## 🚀 [v1.0.11] - 2026-12-06 (Build 11)
### ✨ Tính năng mới & Cải tiến:
* **Tự nhận diện ngôn ngữ khi đọc (TTS đa ngôn ngữ):**
  * Chữ Hàn (Hangul) → giọng `ko-KR`; tiếng Việt có dấu → giọng `vi-VN`; còn lại → `en-US`.
  * Tự tìm và chọn đúng voice đã cài trên thiết bị cho từng ngôn ngữ, kể cả khi trình duyệt nạp danh sách voice chậm (Safari/Web).
  * Với thẻ tiếng Hàn, phần phiên âm trong ngoặc được lược bỏ khi đọc để giọng tự nhiên hơn.

### 🐛 Sửa lỗi (Bug Fixes):
* Khắc phục tình trạng đọc sai/không tự nhiên do toàn bộ nội dung bị ép đọc bằng giọng `en-US` (ảnh hưởng nặng nhất ở chủ đề Tiếng Hàn và các môn tiếng Việt).

---

## 🚀 [v1.0.10] - 2026-11-27 (Build 10)
### ✨ Tính năng mới & Cải tiến:
* **Môn học mới: Tiếng Hàn (Korea - Kanata Basic):**
  * Tích hợp toàn diện tài liệu tiếng Hàn Kanata thành môn học hoàn chỉnh với **5 tuần học**, **34 thẻ Flashcard** và **60 câu hỏi Blooket trắc nghiệm**.
  * Bổ sung **thẻ môn học Tiếng Hàn (Korea)** vào Khối Lớp 5 và đồng thời mở thêm **Tab Tiếng Hàn 🇰🇷** trên thanh chuyển khối đầu trang.
  * 5 tuần học bao gồm:
    1. **W1 - Chào Hỏi & Lễ Nghi:** 안녕하세요, 안녕히 가세요, 안녕히 계세요, 감사합니다, 죄송합니다, 저기요, 안녕히 주무세요.
    2. **W2 - Bản Thân & Quốc Gia:** 이름이 뭐예요?, 저는 ...입니다, 베트남 사람, 한국, 미국, 중국, 몇 살이에요?, 잘 지냈어요?, 만나서 반갑습니다.
    3. **W3 - Số Đếm & Mua Sắm:** Bảng số đếm Hán Hàn từ 1 đến 10.000, 얼마예요? (Hỏi giá tiền), quy tắc ghép số hàng chục/trăm/nghìn.
    4. **W4 - Khen Ngợi & Cảm Xúc:** 맛있어요!, 예뻐요!, 귀여워요!, 좋아해요, 사랑해요, 잠깐만요, 여보세요, 당신은요?.
    5. **W5 - Đấu Trường Blooket Tiếng Hàn 👑:** Đấu trường tổng hợp 10 thẻ trọng tâm và 20 câu hỏi trắc nghiệm phản xạ nhanh.
* **Cập nhật Backend Version v1.2.0:**
  * Đồng bộ toàn bộ 5 bài học và cây học liệu mới vào Backend API và gói Offline assets cục bộ.

---

## 🚀 [v1.0.9] - 2026-11-27 (Build 9)
### ✨ Tính năng mới & Cải tiến:
* **Cải thiện giao diện câu hỏi Blooket:**
  * Chuyển 4 đáp án từ lưới 2×2 cố định sang danh sách dọc 1 cột, hỗ trợ tự động xuống dòng khi nội dung dài.
  * Tối ưu chiều cao động cho từng thẻ đáp án, đảm bảo hiển thị đầy đủ nội dung trên mọi kích thước màn hình thiết bị di động.

### 🐛 Sửa lỗi (Bug Fixes):
* Khắc phục tình trạng 4 đáp án bị cắt chữ, tràn viền hoặc không đủ chỗ hiển thị trên màn hình nhỏ.

---

## 🚀 [v1.0.8] - 2026-11-27 (Build 8)
### ✨ Tính năng mới & Cải tiến:
* **Chuẩn hóa thông tin Version Backend:**
  * Đảm bảo hiển thị chính xác phiên bản `Data (Backend): v1.1.0` ở cả chế độ online và offline fallback.
  * Đồng bộ đầy đủ 52 bài học và 2 môn mới (Địa Lý, Khoa Học 5 HK1) vào gói tài nguyên cục bộ `assets/data/`.

### 🐛 Sửa lỗi (Bug Fixes):
* Khắc phục triệt để lỗi hiển thị `vOffline` trong hộp thoại About khi ứng dụng tải dữ liệu dự phòng.

---

## 🚀 [v1.0.7] - 2026-11-26 (Build 7)
### ✨ Tính năng mới & Cải tiến:
* **Tách biệt & Hiển thị Version Backend độc lập:**
  * Hiển thị thông tin phiên bản Backend (`BE v...`) song song với phiên bản Frontend ở Footer chân trang và trong màn hình Cài đặt (`About`).
  * Backend API bổ sung trường `backendVersion` giúp dễ dàng theo dõi phiên bản nội dung đề cương học tập.
* **Tính năng Kéo xuống làm mới (Pull-to-Refresh):**
  * Hỗ trợ thao tác vuốt kéo xuống trên danh sách môn học để đồng bộ tức thì các môn và bài học mới nhất từ Backend Server.
* **Chiến thuật Git Branching UAT / Main chuẩn hóa:**
  * Toàn bộ tính năng mới từ các nhánh feature được merge vào nhánh `uat` để kích hoạt CI/CD build APK thử nghiệm trên Firebase App Distribution cho nhóm Testers.
  * Nhánh `main` chỉ nhận code khi release chính thức lên Google Play Console (AAB) và phát hành Web Production.

### 🐛 Sửa lỗi (Bug Fixes):
* **Sửa lỗi đè chữ trên AppBar Mobile:**
  * Khắc phục triệt để hiện tượng tiêu đề *"Blooket Học Tập & Ôn Luyện"* bị 2 badge cờ và streak chèn đè lên nhau trên các dòng điện thoại màn hình nhỏ.
  * Tự động điều chỉnh kích cỡ chữ, thu gọn tiêu đề thành *"Blooket Ôn Luyện"* và tối ưu khoảng cách hiển thị responsive.

---

## 🚀 [v1.0.6] - 2026-11-22 (Build 6)
### ✨ Tính năng mới & Cải tiến:
* **Mở rộng Tab TOEIC & Kho Học Liệu ETS 2026:**
  * Bổ sung Tab **TOEIC** mới với huy hiệu `Mới 🔥` trên thanh điều hướng đầu trang.
  * Tích hợp toàn bộ **86 thẻ Anki ETS 2026 chuẩn 750+** từ thư mục `d:\baby\toeic` thành ngân hàng Flashcard 3D và Game trắc nghiệm Blooket.
  * Phân loại thành 3 môn học / phân hệ:
    1. **ETS 2026 - Listening (Part 1–4):** 4 tuần học với 50 cụm từ bẫy nghe, phản xạ trả lời gián tiếp, hội thoại doanh nghiệp và độc thoại công sở.
    2. **ETS 2026 - Reading (Part 5–6):** 3 tuần học với 36 câu bẫy từ loại, collocations, cấu trúc ngữ pháp và điền đoạn văn.
    3. **ETS 2026 - Blooket Master:** Đấu trường Blooket 86 câu hỏi tổng hợp tốc độ cao.
    4. Cung cấp placeholder cho các bộ **ETS 2024** và **ETS 2023** sẵn sàng mở rộng.
* **Tối ưu hóa Tab Bar đa nền tảng:**
  * Thêm thanh cuộn ngang `SingleChildScrollView` cho `GradeTabBar` giúp hiển thị hoàn hảo trên các thiết bị di động màn hình hẹp khi có nhiều tab.
* **Server-Driven Deployment:**
  * Học sinh và testers đã cài app trên Android tự động nhận Tab TOEIC mà **không cần cài lại app**.

### 🐛 Sửa lỗi (Bug Fixes):
* Chuẩn hóa logic kiểm tra tham số truy vấn `grade` trên Backend API (`grade === undefined || grade === ''`) để hỗ trợ mã khối `0` cho TOEIC.

---

## 🚀 [v1.0.5] - 2026-11-22 (Build 5)
### ✨ Tính năng mới & Cải tiến:
* **Server-Driven UI 100%:** Chuyển đổi toàn bộ cấu trúc hiển thị danh sách tuần (tiêu đề, màu sắc HEX, badge, biểu tượng emoji) sang do Backend điều khiển động qua `curriculum_tree.json`. Từ nay khi bổ sung tuần hoặc môn học mới, Client (Web / Android) tự cập nhật mà không cần build hay cài lại app.
* **Huy hiệu Version trên giao diện Web:** Bổ sung chip huy hiệu phiên bản `v1.0.5` ngay trên thanh AppBar màn hình chính và chân trang Web. Bấm vào huy hiệu sẽ mở ngay cửa sổ **Nhật ký phát hành (Release Notes)** chi tiết.
* **Tích hợp Release Notes Dialog:** Cung cấp màn hình tra cứu lịch sử cập nhật chi tiết theo từng phiên bản trực tiếp bên trong ứng dụng.

### 🐛 Sửa lỗi (Bug Fixes):
* Khắc phục lỗi cú pháp đóng ngoặc thừa trong `weeks_screen.dart` khiến tiến trình `flutter build web` trên CI/CD bị gián đoạn.
* Cải thiện cơ chế nạp màu tùy biến an toàn (`AppColors.parseHex`) ngăn ngừa lỗi crash giao diện khi nhận mã màu HEX từ API.

---

## 🌟 [v1.0.4] - 2026-11-21 (Build 4)
### ✨ Tính năng mới:
* **Tổng ôn tập Cuối Kì 1 (Review Final Test 1 - Tuần 10):**
  * **Anh Văn:** Bổ sung 28 thẻ Flashcard và 40 câu hỏi trắc nghiệm Blooket chuẩn hóa (Động từ bất quy tắc V3, các kiểu nhà, câu bị động, Modals of possibility, Quantifiers).
  * **Khoa Học:** 10 thẻ lý thuyết và 15 câu hỏi (Cao độ, âm lượng, Decibel, mô hình hạt của chất rắn/lỏng/khí, độ nở của nước đá).
  * **Toán Học:** 5 thẻ lý thuyết và 10 câu hỏi (Phép tính số thập phân, nhân chia 10/100/1000, số nguyên tố, phân số).
* **Hoàn thiện dữ liệu thực tế cho W3, W4, W5, W7:** Quét và tích hợp đầy đủ ngân hàng câu hỏi thật từ thư mục `d:\baby\lop5\`.
* **Phát hành Google Play Closed Testing:** Tải thành công bản AAB lên Google Play Store track Closed Testing phục vụ chu kỳ thử nghiệm 14 ngày.

---

## 📦 [v1.0.3] - 2026-11-21 (Build 3)
### ✨ Tính năng mới:
* Tích hợp Firebase App Distribution tự động phân phối file APK cho nhóm `blooket-app-tester`.
* Triển khai Fastlane tự động hóa ký số Keystore và xuất bản đa kênh.

---

## 🎨 [v1.0.2] - 2026-11-20 (Build 2)
### ✨ Cải tiến:
* Chuẩn hóa giao diện người dùng theo Wireframe gốc (app_1, app_2, app_3).
* Cơ chế Dynamic In-Game Shuffling: Tự động đảo ngẫu nhiên vị trí 4 ô đáp án (A, B, C, D) mỗi khi câu hỏi xuất hiện để chống học vẹt.
* Thêm màn hình Cài đặt (Settings) & Giới thiệu tác giả (About Huy Pham).

---

## 🏗️ [v1.0.0] - 2026-11-20 (Build 1)
### 🚀 Khởi tạo dự án:
* Khởi tạo kiến trúc Flutter Multiplatform (Web, Android, iOS).
* Xây dựng Backend REST API Node.js + TypeScript phục vụ dữ liệu bài học qua Docker Stack và Cloudflare Tunnel.
* Trang chính sách quyền riêng tư đạt chuẩn Google Play (`privacy.html`).
