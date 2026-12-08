# NEXT BUILD NOTES — BLOOKET ÔN LUYỆN

Tài liệu này lưu các dự định, quy trình phân nhánh và lưu ý kỹ thuật để **AI ở các session sau** và **lần build kế tiếp** đọc lại và thực hiện tiếp chuẩn xác.

---

## 1. Trạng thái hiện tại (Cập nhật: 2026-11-27)
* **Frontend Production (`main`):** `v1.0.10+10` (Google Play); Web Production đang chạy bản **`uat` = v1.0.12+12**.
* **Frontend Pre-release (`uat`):** **`v1.0.12+12`**
  * Đã sửa lỗi AppBar mobile đè chữ và icon badge.
  * Đã hiển thị độc lập `BE v...` ở chân trang và Settings (About), đã bỏ hẳn text `(Live via Cloudflare)`.
  * Đã thêm `RefreshIndicator` kéo xuống làm mới bài học từ Backend.
  * Đã sửa layout 4 đáp án Blooket: chuyển từ grid 2×2 sang danh sách dọc, hỗ trợ wrap text và chiều cao động.
  * **Mới:** Thêm môn học mới **Tiếng Hàn (Korea - Kanata Basic)** gồm 5 tuần học, 34 thẻ Flashcard và 60 câu hỏi Blooket trắc nghiệm.
  * Tích hợp linh hoạt: vừa có thẻ môn học trong Lớp 5, vừa có Tab Tiếng Hàn 🇰🇷 trên thanh chuyển khối.
  * Khi push vào `uat`: GitHub Actions tự động build **APK** đẩy lên **Firebase App Distribution** cho nhóm testers `blooket-app-tester`.
* **Backend Live (`blooket-backend/main`):** **`v1.2.0`**
  * Cập nhật 3 môn học mới: Địa Lý (`geography`), Khoa Học 5 HK1 (`science_vn`) và Tiếng Hàn (`korean`).
  * API trả về trường `backendVersion: "1.2.0"`.
* **iOS / TestFlight:** **TẠM HOÃN / CHƯA TRIỂN KHAI.**

### 1.1 Bảng trigger CI/CD chuẩn hiện tại (đã đối chiếu code ngày 06/12/2026)

| Repo | Nhánh push | Việc gì chạy | Workflow / file |
|---|---|---|---|
| **frontend** | `uat` | Build **APK** → **Firebase App Distribution** (testers) | `android_deploy.yml` — step `Distribute APK` (`if: refs/heads/uat`) |
| **frontend** | `main` | Build **AAB** → **Google Play Console** | `android_deploy.yml` — step `Promote AAB` (`if: refs/heads/main`) |
| **frontend** | `uat` | Build **Web** → rsync `build/web` → Armbian, restart `blooket-web` | `deploy.yml` (`on: push: branches: [uat]`) |
| **frontend** | tag `v*` | AAB + APK → GitHub Release | `android_deploy.yml` — step `Create GitHub Release` |
| **backend** | `uat` | rsync `data/` + `src/` → Armbian, rebuild/restart `blooket-api`, poll health | `deploy.yml` (`branches: [uat]`) |

> ⚠️ **Điểm dễ nhầm:** repo **backend** đã đổi sang deploy khi merge `uat` (không phải `main`).
> Repo **frontend** thì KHÁC: `uat` chỉ build APK cho Firebase; muốn **Web** (iPad/PC/Chrome) hoặc **Google Play** cập nhật thì phải merge `main`.
>
> **Web deploy chỉ chạy trên `uat`** (chốt 06/12/2026) để tránh deploy lặp khi merge `main`
> (rsync dùng size+mtime nên build mới sẽ upload lại toàn bộ `dist/`, tốn ghi thẻ nhớ microSD).
>
> Vì quy trình chỉ `uat → main`, `main` luôn chứa đúng code `uat` đã deploy ⇒ Web không cần deploy lại.
> Nếu có hotfix push thẳng `main`: vào Actions → **Build & Deploy Flutter Web** → **Run workflow** (`workflow_dispatch`).

---

## 2. Quy trình làm việc với Frontend (Git Branching)
1. **Phát triển tính năng / Fix bug mới:** Tạo nhánh từ `uat` (ví dụ `feat/...`, `fix/...`).
2. **Merge vào `uat` (Pre-release):**
   * Tăng version `pubspec.yaml` (ví dụ `1.0.8+8`).
   * Cập nhật `release_notes_data.dart` và `RELEASE_NOTES.md`.
   * Merge vào `uat` và push $\rightarrow$ GitHub Actions tự động build APK đẩy lên Firebase Tester.
3. **Phát hành chính thức lên Google Play (`main`):**
   * Sau khi kiểm thử bản APK trên Firebase đạt chuẩn, merge `uat` vào `main` và push `main`.
   * GitHub Actions tự động build AAB đẩy lên Google Play Console và build Web production.
   * Version trên Firebase và Google Play Console sẽ đồng nhất hoàn toàn.

---

## 3. Backlog dự định cho các đợt cập nhật tiếp theo
1. ~~**TTS tiếng Việt (`vi-VN`)**~~ → **ĐÃ LÀM ở `v1.0.11` (uat)**: `tts_service.dart` tự nhận diện ngôn ngữ theo nội dung (`ko-KR` cho Hangul, `vi-VN` cho chữ Việt có dấu, còn lại `en-US`), tự chọn voice khớp locale và lược bỏ phiên âm trong ngoặc khi đọc tiếng Hàn. **Web (iPad/PC/Chrome) chưa có fix này** — chỉ có sau khi merge `uat` → `main`.
2. **Sửa điều hướng Next (`->`) & text cứng `Tuần 9`** trong `frontend/lib/ui/screens/weeks_screen.dart`: tự động lấy tuần nổi bật hoặc tuần cuối trong `widget.subject.weeks`.
3. **Mở rộng icon môn học** trong `frontend/lib/ui/screens/subjects_screen.dart`: bổ sung icon `public`, `headphones`, `menu_book`.
4. **Đồng bộ `frontend/assets/data/`** từ `backend/data/` để phục vụ chế độ offline fallback hoàn chỉnh.

---

## 6. Hạ tầng Armbian — Các điểm PHẢI biết (sự cố 06/12/2026)

### 6.1 File `.env` chứa `TUNNEL_TOKEN` là huyết mạch
* Đường dẫn: `/sd/stacks/blooket/backend/.env` (quyền `600`), nội dung: `TUNNEL_TOKEN=eyJhIjoi...`
* Tunnel này (`9cfa63e9-bde9-4c5f-9e81-98c16f6ca958`) phục vụ **3 hostname**:
  * `blooket.huypham.io.vn`      → `blooket-web:80`
  * `blooket-api.huypham.io.vn`  → `blooket-api:3000`
  * `ssh.huypham.io.vn`          → **đường SSH mà GitHub Actions dùng để deploy** (qua `cloudflared access ssh`)
* **Mất `.env` = sập cả Web + API + pipeline CI/CD** (Cloudflare trả `530`).
* Portainer stack `blooket-backend-stack` (Id 40) có `"Env": null` → **Portainer KHÔNG lưu token này**, chỉ có trong `.env`. Đừng trông vào Portainer DB để khôi phục.

### 6.2 Nguyên nhân sự cố 06/12/2026 (đã khắc phục)
`rsync --delete` trong workflow deploy đã xoá `.env` → tunnel crash-loop → Web + API 530 trong ~1 giờ.

**Đã sửa trong `.github/workflows/deploy.yml`:**
* `rsync` loại trừ `--exclude '.env' --exclude '.env.*' --exclude '*.log'`
* `docker-compose up` **chỉ scope đúng service `blooket-api`** → không bao giờ recreate `blooket-tunnel`
* Không dùng `git pull/reset` trên Armbian nữa (đã gây lỗi `dubious ownership` + exit 128)
* Toàn bộ lệnh remote gộp vào **1 phiên SSH duy nhất** — mở nhiều phiên liên tiếp làm Cloudflare Tunnel trả `websocket: bad handshake`

### 6.3 Port host: **3015**, không phải 3005
`3005` đã bị container `adguardhome` chiếm. `docker-compose.yaml` phải là `"3015:3000"` (khớp health check `http://127.0.0.1:3015/api/v1/health`).

### 6.4 `docker compose` (plugin) KHÔNG có trên Armbian
Chỉ có **`docker-compose`** (v2.36.2 legacy binary). Workflow phải thử `command -v docker-compose` **trước** `docker compose`.

### 6.5 Chẩn đoán nhanh khi site 502/530
```bash
ssh ha-armbian                      # có sẵn trong ~/.ssh/config
docker ps -a --format '{{.Names}} | {{.Status}}' | grep blooket
docker inspect blooket-api --format '{{.State.Error}}'   # vd: port already allocated
curl -s http://127.0.0.1:3015/api/v1/health              # nội bộ
curl -s http://127.0.0.1:3016/ -o /dev/null -w '%{http_code}\n'
docker logs --tail 20 blooket-tunnel | grep -iE 'Registered tunnel|Unauthorized'
```
* `502` = tunnel OK, origin (container) chết.
* `530` = tunnel chết/thiếu token.

### 6.6 Cách khôi phục tunnel nếu mất `.env` lần nữa
```bash
cd /sd/stacks/blooket/backend
sudo sh -c 'printf "TUNNEL_TOKEN=<token>\n" > .env'
sudo chmod 600 .env
sudo docker-compose up -d cloudflared
```
Token lấy tại: Cloudflare Zero Trust → Networks → Tunnels → tunnel `9cfa63e9-...` → Configure → Token.

---

## 7. Runbook Web / CDN (chốt 06/12/2026)

### 7.1 Trigger
* `frontend/.github/workflows/deploy.yml` → `on: push: branches: [uat]`
* Push `uat` = Web Production cập nhật **ngay**. `main` **không** deploy Web (tránh rsync lặp → mòn thẻ nhớ microSD).
* Hotfix push thẳng `main`: Actions → **Build & Deploy Flutter Web** → **Run workflow**.

### 7.2 `paths:` filter của Android
`android_deploy.yml` chỉ chạy khi đổi `lib/**`, `assets/**`, `pubspec.yaml`, `pubspec.lock`, `android/**`, hoặc chính file workflow đó.
→ Push chỉ sửa `.md` **không** build APK (tiết kiệm ~3 phút/lần). Tag `v*` **không** bị lọc paths (vẫn release Play bình thường).

### 7.3 Chống cache CDN (3 lớp)
1. **nginx** (`frontend/nginx.conf`) trả `Cache-Control: no-cache, must-revalidate` cho các entry point không có content-hash:
   `index.html`, `flutter_bootstrap.js`, `flutter.js`, `main.dart.js`, `manifest.json`, `service_worker.js`, `version.json`.
2. **Cloudflare zone setting** → Caching → Configuration → **Browser Cache TTL = `Respect Existing Headers`**
   (nếu để mặc định 4h, Cloudflare sẽ ghi đè `no-cache` thành `max-age=14400` → browser giữ JS cũ 4h).
3. **Purge tự động sau deploy** — bước `Purge Cloudflare cache` trong `deploy.yml`, cần secret **`CLOUDFLARE_API_TOKEN`**:
   * Tạo tại https://dash.cloudflare.com/profile/api-tokens → Create Custom Token
   * Permissions: `Zone | Zone | Read` + `Zone | Cache Purge | Purge`
   * Zone Resources: Include → Specific zone → `huypham.io.vn`
   * GitHub: repo `blooket-app` → Settings → Secrets → Actions → `CLOUDFLARE_API_TOKEN`
   * Không có secret ⇒ bước tự skip (không làm fail deploy).

### 7.4 Verify sau deploy
```bash
curl -sI https://blooket.huypham.io.vn/main.dart.js | grep -iE 'cache-control|cf-cache-status'
# mong đợi: cache-control: no-cache, must-revalidate  |  cf-cache-status: REVALIDATED
curl -s -o /dev/null -w '%{size_download}\n' https://blooket.huypham.io.vn/main.dart.js
# v1.0.11 = 2064345 bytes  (v1.0.10 cũ = 2060024)
```
Trong app: footer hiển thị `App v1.0.11 (11) • BE v1.2.0`.
