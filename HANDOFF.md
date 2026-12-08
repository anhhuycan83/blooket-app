# HANDOFF — Blooket Ôn Luyện

> **Cập nhật:** 2026-12-08 · Dùng file này để bắt đầu session mới mà không cần lịch sử chat cũ.
> Thứ tự đọc: **`HANDOFF.md`** (file này) → `NEXT_BUILD_NOTES.md` (backlog + runbook §6, §7) → `AGENTS.md` (quy tắc bắt buộc).

---

## 1. Trạng thái hiện tại (đã verify)

| Repo | Nhánh | Version | Commit | Ý nghĩa |
|---|---|---|---|---|
| `blooket-app` (frontend) | **`uat`** | **`1.0.12+12`** | `4a247f9` | Web Production + APK Firebase |
| `blooket-app` (frontend) | `main` | `1.0.10+10` | `f11b976` | Google Play (build 10) — **chưa có 1.0.12** |
| `blooket-backend` | `uat` = `main` | `backendVersion 1.2.0` | `dbf0e4d` | API + dữ liệu học tập |

**Live (kiểm 2026-12-08):**

```
https://blooket.huypham.io.vn/                    → 200
https://blooket-api.huypham.io.vn/api/v1/health   → 200 {"version":"1.2.0","backendVersion":"1.2.0"}
main.dart.js                                      → 2.113.909 bytes (v1.0.12, có zh-CN)
```

**Nội dung đã có:** 5 khối (Lớp 5 · Lớp 6 · Lớp 7 · TOEIC · Tiếng Hàn) — 6 môn của Lớp 5 (Anh, Toán, Khoa học Cambridge, Địa Lý, Khoa Học 5 HK1, Tiếng Hàn Kanata) + 5 môn TOEIC ETS 2026.

---

## 2. Kiến trúc CI/CD (bắt buộc tuân thủ)

| Repo | Push nhánh | Workflow chạy | Ghi chú |
|---|---|---|---|
| frontend | **`uat`** | `android_deploy.yml` → **APK → Firebase** + `deploy.yml` → **Web → Armbian** | Mọi thay đổi code đi qua `uat` trước |
| frontend | `main` | `android_deploy.yml` → **AAB → Google Play** | **Không** deploy Web |
| frontend | tag `v*` | GitHub Release (APK + AAB) | `paths` không lọc tag |
| backend | **`uat`** | `deploy.yml` → rsync `data/`+`src/` → rebuild/restart `blooket-api` | `main` **không** deploy |

**`paths:` filter của `android_deploy.yml`** — chỉ build khi đổi `lib/**`, `assets/**`, `pubspec.yaml`, `pubspec.lock`, `android/**`. Push chỉ sửa `.md` ⇒ **không** build APK.

**Quy tắc version:** mỗi lần merge vào `uat` phải tăng `version:` trong `pubspec.yaml` + cập nhật `lib/services/release_notes_data.dart` + `RELEASE_NOTES.md`. Backend phải tăng `backendVersion` trong `backend/data/curriculum_tree.json`.

---

## 3. Hạ tầng Armbian (tóm tắt — chi tiết ở `NEXT_BUILD_NOTES.md` §6)

* Thư mục: `/sd/stacks/blooket/backend` và `/sd/stacks/blooket/web/dist`
* Port host API = **3015** (3005 đã bị `adguardhome` chiếm)
* `docker compose` (plugin) **không có** — chỉ có `docker-compose` (v2.36.2)
* `backend/.env` (quyền 600) chứa `TUNNEL_TOKEN` — tunnel phục vụ **3 hostname**: `blooket`, `blooket-api`, và **`ssh.huypham.io.vn`** (đường SSH cho GitHub Actions)
* Truy cập nhanh: `ssh ha-armbian` (LAN `192.168.31.76`, key `id_rsa_privatekey_cty`)
* Stack do **Portainer** quản lý (`blooket-backend-stack`, `Env: null`) — token **không** nằm trong Portainer DB

---

## 4. Cache / CDN (tóm tắt — chi tiết ở `NEXT_BUILD_NOTES.md` §7)

1. `frontend/nginx.conf` trả `Cache-Control: no-cache, must-revalidate` cho entry points (không có content-hash)
2. Cloudflare zone: **Browser Cache TTL = `Respect Existing Headers`**
3. Secret GitHub **`CLOUDFLARE_API_TOKEN`** đã cài → workflow tự purge sau mỗi lần deploy Web

---

## 5. Việc TIẾP THEO (ưu tiên từ trên xuống)

### 🔴 5.1 Apply for Production trên Google Play (đang chờ)
Closed test đã đạt **đủ 12 testers + 14 ngày** → nút **Apply for production** đã bật.

> Việc này **phải làm thủ công** trên Play Console bằng tài khoản chủ app (không API nào thay được):
> Play Console → app `com.blooket.learn.frontend` → **Production → Apply for production** → trả lời bảng hỏi về closed test.

Sau khi Google duyệt → mới được phát hành bản production.

### 🟠 5.2 Phát hành `v1.0.12` lên Google Play (khi muốn)
`main` vẫn là `1.0.10`, Play đang có build 10. Muốn đưa `1.0.12` (có TTS 4 ngôn ngữ + cài tốc độ) lên Play:

```powershell
git -C frontend checkout main
git -C frontend merge uat --no-edit
git -C frontend push origin main        # → workflow build AAB build 12 → Play
git -C frontend checkout uat
```

⚠️ Lưu ý: `main` chưa có `paths` conflict; build AAB sẽ upload track `internal` (theo `android/fastlane/Fastfile`).

### 🟡 5.3 iOS / TestFlight
**Chưa triển khai** — chủ dự án chưa có kế hoạch. Không tự thêm workflow iOS.

### 🟢 5.4 Việc nhỏ còn treo
* Đồng bộ bản copy `AGENTS.md` / `NEXT_BUILD_NOTES.md` trong repo `frontend/` với root (hiện root là bản chuẩn).
* `NEXT_BUILD_NOTES.md` §3 backlog: mục icon môn học (`public`, `headphones`) chưa làm.

---

## 6. Secrets / token — **nơi lấy, không lưu giá trị ở đây**

| Mục | Vị trí |
|---|---|
| Cloudflare API token (purge) | `temp.log` (workspace) hoặc tạo mới; **đã set** GitHub secret `CLOUDFLARE_API_TOKEN` |
| Tunnel token | `temp.log` + `/sd/stacks/blooket/backend/.env` |
| GitHub PAT (đọc Actions API khi cần) | `git credential fill` → host `github.com` |
| SSH key Armbian | `~/.ssh/id_rsa_privatekey_cty` (host `ha-armbian`) |
| FABLEAI / commandcode keys | `~/.dsh/profiles/web/cordis.patch.yml` (`apiKeyEnv`) |

---

## 7. Bẫy đã gặp — TUYỆT ĐỐI tránh lặp lại

| Bẫy | Hậu quả | Cách đúng |
|---|---|---|
| `rsync --delete` không exclude `.env` | **Mất TUNNEL_TOKEN → sập Web + API + CI** (~1 giờ downtime) | Đã exclude `.env`, `.env.*`, `*.log` |
| `docker-compose up -d` (toàn stack) | Recreate `blooket-tunnel` | **Chỉ** `up -d --build blooket-api` |
| SSH giữ kết nối > 5 phút qua tunnel | `exit 255`, `websocket: bad handshake` | Build chạy **detached** (`setsid nohup`), runner poll health bằng SSH ngắn |
| Dùng `secrets.*` trong `if:` | Workflow **invalid**, fail ngay không có job | Đưa secret ra **job-level `env:`**, so sánh `env.X` |
| Đổi port API sang 3005 | `port already allocated` (adguardhome) | Giữ **3015** |
| Quên purge/không set cache header | Người dùng nhận JS cũ **4 giờ** | nginx `no-cache` + purge secret (đã có) |

---

## 8. Lệnh verify nhanh (chạy trước khi báo cáo với chủ dự án)

```powershell
# Web đúng bản mới?
curl.exe -s -o NUL -w "%{size_download}`n" https://blooket.huypham.io.vn/main.dart.js   # v1.0.12 = 2113909
curl.exe -sI https://blooket.huypham.io.vn/main.dart.js | Select-String "cache-control|cf-cache-status"

# API sống?
curl.exe -s https://blooket-api.huypham.io.vn/api/v1/health

# Container trên Armbian
ssh ha-armbian "docker ps --format '{{.Names}} | {{.Status}}' | grep blooket"
ssh ha-armbian "sudo ls -l /sd/stacks/blooket/backend/.env; curl -s http://127.0.0.1:3015/api/v1/health"

# CI gần nhất (cần PAT)
# GET https://api.github.com/repos/anhhuycan83/blooket-app/actions/runs?per_page=5
```

---

## 9. Lưu ý cho session mới

* Session trước bị **`Output token limit reached`** vì lịch sử quá dài (57 turns, 806 steps, 301M token). Đây **không** phải lỗi quota ChatGPT Plus — `5h 100%` vẫn còn. ⇒ Làm việc trong session mới, tránh yêu cầu in nguyên văn file/log lớn ra chat; dùng "ghi ra file rồi tóm tắt".
* Không đọc lại nội dung dài trong lịch sử — mọi thứ cần thiết đã nằm trong `HANDOFF.md`, `NEXT_BUILD_NOTES.md`, `AGENTS.md`, `RELEASE_NOTES.md`.
* Ngôn ngữ làm việc với chủ dự án: **tiếng Việt**.
