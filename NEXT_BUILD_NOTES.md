# NEXT BUILD NOTES — BLOOKET ÔN LUYỆN

> Đồng bộ với tài liệu root ngày 2026-12-09. Root `HANDOFF.md` là nguồn trạng thái mới nhất; phần dưới giữ backlog/runbook hữu ích và đã sửa các mô tả CI/CD đã lỗi thời.

Tài liệu này lưu các dự định, quy trình phân nhánh và lưu ý kỹ thuật để **AI ở các session sau** và **lần build kế tiếp** đọc lại và thực hiện tiếp chuẩn xác.

---

## 1. Trạng thái hiện tại

Xem [`../HANDOFF.md`](../HANDOFF.md) để biết trạng thái/version/commit mới nhất. Theo handoff ngày 2026-12-09:
* Frontend `uat`: `1.0.18+18`, commit `552a001`; Web đã deploy, APK đã phân phối Firebase.
* Frontend `main`: `1.0.17+17`, commit `498c0ec`; AAB đã upload lên Play internal track, chưa phát hành production.
* Backend `uat` = `main`: `backendVersion 1.2.0`, commit `dbf0e4d`.
* iOS / TestFlight chưa triển khai; không tự thêm workflow iOS khi chưa có yêu cầu.

## 1.1 Bảng trigger CI/CD chuẩn

| Repo | Nhánh push | Việc gì chạy | Ghi chú |
|---|---|---|---|
| **frontend** | `uat` | Build APK → Firebase App Distribution; build/deploy Web → Armbian | Android workflow có `paths` filter; Web deploy chạy trên `uat` |
| **frontend** | `main` | Build AAB → Google Play | Internal upload; không deploy Web |
| **frontend** | tag `v*` | APK + AAB → GitHub Release | `paths` không lọc tag |
| **backend** | `uat` | Deploy `data/` + `src/`, rebuild/restart `blooket-api`, poll health | `main` không deploy |

> Hotfix Web push thẳng `main` cần chạy workflow **Build & Deploy Flutter Web** bằng `workflow_dispatch`. Tránh deploy Web lặp khi merge `uat` → `main` vì có thể upload lại toàn bộ `dist/`.

---

## 2. Quy trình làm việc với Frontend (Git Branching)

1. Phát triển tính năng/fix từ nhánh `uat` (ví dụ `feat/...`, `fix/...`).
2. Trước khi merge vào `uat`, tăng version `pubspec.yaml`, cập nhật `release_notes_data.dart` và `RELEASE_NOTES.md`.
3. Merge/push `uat`: CI build APK phân phối Firebase và deploy Web production. Kiểm tra APK với testers trước khi phát hành Play.
4. Chỉ merge `uat` → `main` khi bản test được xác nhận sẵn sàng. Push `main` build/upload AAB lên Play; đây không tự động có nghĩa là phát hành production.

---

## 3. Backlog dự định cho các đợt cập nhật tiếp theo

1. ~~**TTS tiếng Việt (`vi-VN`)**~~ → Đã làm ở `v1.0.11` (uat): `tts_service.dart` nhận diện locale (`ko-KR`, `vi-VN`, `en-US`), chọn voice phù hợp và lược bỏ phiên âm trong ngoặc khi đọc tiếng Hàn. Kiểm tra handoff để biết các thay đổi/giới hạn mới hơn.
2. **Sửa điều hướng Next (`->`) và text cứng `Tuần 9`** trong `frontend/lib/ui/screens/weeks_screen.dart`: tự động lấy tuần nổi bật hoặc tuần cuối trong `widget.subject.weeks`. Trạng thái chưa được handoff mới nhất xác nhận; kiểm tra code trước khi triển khai.
3. **Icon môn học:** mapping `public` và `headphones` đã được bổ sung trong `subjects_screen.dart`; `menu_book` hiện là icon fallback mặc định cho `school`. Xem backlog mục này là hoàn tất ở code hiện tại.
4. **Đồng bộ dữ liệu offline fallback:** kiểm tra và đồng bộ `frontend/assets/data/` từ `backend/data/` khi cần; so sánh trước để không ghi đè khác biệt có chủ đích. Handoff mới nhất chưa xác nhận trạng thái.
5. **Đồng bộ tài liệu:** root `AGENTS.md` và `NEXT_BUILD_NOTES.md` là bản chuẩn; cập nhật bản trong `frontend/` khi có thay đổi quy tắc/trạng thái.

---

## 6. Hạ tầng Armbian — Các điểm PHẢI biết

### 6.1 File `.env` chứa `TUNNEL_TOKEN` là huyết mạch
* Đường dẫn: `/sd/stacks/blooket/backend/.env` (quyền `600`), chứa token tunnel; không lưu giá trị token trong tài liệu.
* Tunnel phục vụ ba hostname: `blooket.huypham.io.vn` → `blooket-web:80`; `blooket-api.huypham.io.vn` → `blooket-api:3000`; `ssh.huypham.io.vn` → đường SSH deploy GitHub Actions (qua `cloudflared access ssh`).
* Mất `.env` có thể làm Web, API và pipeline CI/CD ngừng hoạt động (Cloudflare 530). Portainer stack không lưu token này.

### 6.2 Nguyên nhân sự cố 06/12/2026 (đã khắc phục)
`rsync --delete` trong workflow deploy đã xoá `.env`, làm tunnel crash-loop và Web/API trả 530.

Đã sửa trong `.github/workflows/deploy.yml`:
* `rsync` loại trừ `.env`, `.env.*`, `*.log`.
* `docker-compose up` chỉ scope service `blooket-api`, tránh recreate `blooket-tunnel`.
* Không dùng `git pull/reset` trên Armbian; toàn bộ lệnh remote gom trong một phiên SSH.

### 6.3 Port host: **3015**, không phải 3005
`3005` do `adguardhome` sử dụng. Compose mapping cần là `3015:3000`, khớp health check `http://127.0.0.1:3015/api/v1/health`.

### 6.4 `docker compose` plugin không có trên Armbian
Chỉ có binary `docker-compose` (v2.36.2). Workflow cần thử `command -v docker-compose` trước `docker compose`.

### 6.5 Chẩn đoán nhanh khi site 502/530
```bash
ssh ha-armbian
docker ps -a --format '{{.Names}} | {{.Status}}' | grep blooket
docker inspect blooket-api --format '{{.State.Error}}'
curl -s http://127.0.0.1:3015/api/v1/health
curl -s http://127.0.0.1:3016/ -o /dev/null -w '%{http_code}\n'
docker logs --tail 20 blooket-tunnel | grep -iE 'Registered tunnel|Unauthorized'
```
* `502` thường là tunnel còn hoạt động nhưng origin/container chết.
* `530` thường là tunnel chết hoặc thiếu token.

### 6.6 Cách khôi phục tunnel nếu mất `.env`
```bash
cd /sd/stacks/blooket/backend
sudo sh -c 'printf "TUNNEL_TOKEN=<token>\n" > .env'
sudo chmod 600 .env
sudo docker-compose up -d cloudflared
```
Lấy token từ Cloudflare Zero Trust → Networks → Tunnels → tunnel cấu hình tương ứng → Configure → Token.

---

## 7. Runbook Web / CDN

### 7.1 Trigger
* `frontend/.github/workflows/deploy.yml`: push nhánh `uat` sẽ cập nhật Web production.
* `main` không deploy Web để tránh rsync lặp và ghi không cần thiết lên microSD.
* Hotfix push thẳng `main`: chạy workflow **Build & Deploy Flutter Web** bằng `workflow_dispatch`.

### 7.2 `paths` filter của Android
`android_deploy.yml` chỉ chạy khi đổi `lib/**`, `assets/**`, `pubspec.yaml`, `pubspec.lock`, `android/**`, hoặc chính workflow. Chỉ sửa Markdown thường không build APK; tag `v*` không bị lọc.

### 7.3 Chống cache CDN (3 lớp)
1. **nginx:** `frontend/nginx.conf` trả `Cache-Control: no-cache, must-revalidate` cho entry points không có content-hash như `index.html`, `flutter_bootstrap.js`, `flutter.js`, `main.dart.js`, `manifest.json`, `service_worker.js`, `version.json`.
2. **Cloudflare:** Browser Cache TTL = `Respect Existing Headers`; nếu không, cache có thể giữ JS cũ.
3. **Purge tự động:** workflow deploy gọi Cloudflare purge bằng secret GitHub `CLOUDFLARE_API_TOKEN`; thiếu secret thì bước tự skip, không làm fail deploy.

### 7.4 Verify sau deploy
```bash
curl -sI https://blooket.huypham.io.vn/main.dart.js | grep -iE 'cache-control|cf-cache-status'
curl -s -o /dev/null -w '%{size_download}\n' https://blooket.huypham.io.vn/main.dart.js
```
Kiểm tra `version.json` và version hiển thị trong app; kỳ vọng cache-control `no-cache, must-revalidate`.
