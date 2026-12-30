# STATE.md - Trạng thái project

> **Phiên kế tiếp (phiếu toàn hệ 20261117-P2):** đọc `~/projects/logs/handover/20261117-P2_ke-hoach-phan-phoi-tin-cay-da-nen-tang.md` hàng 11 (`tsugamelabs`) ở mục 3
> + `.standards/docs/DISTRIBUTION_TRUST.md` (chuẩn v3.7.0) + `.standards/docs/VERSIONING.md` mục 2. Khuôn thẻ/tên tệp mới chỉ áp
> cho bản phát hành KẾ TIẾP, đọc mục 2.4 (updater đã cài) trước khi đổi.

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên.
> Quy trình: `.standards/docs/AGENT_PROTOCOL.md`.

## Hàng đợi task (làm từ trên xuống)

- [ ] **Phase G1 (ADR-0002 game-kit, chủ dự án 25/12/2026)**: bỏ chơi trên trình duyệt, game thành app Android Flutter - xem `docs/PLAN.md` Phase G1.
- [ ] **Phase G1 (ADR-0002 game-kit, 25/12/2026)**: app Android `app/` - xong mã + 14 test + CI `android.yml` (PR `lm/feat/app-android-flutter`).
  Còn: chơi thử trên máy thật/giả lập, đo khởi động lạnh và khung hình (ADR-0002 mục 3.3), ảnh chụp app cho trang giới thiệu, khoá ký phát hành (chủ dự án).
> Kế hoạch chung của mảng game (CSP, deploy, danh mục, token): `../tsudev-game-kit/logs/handover/20261112-02_ban-giao-gd3-gd5-mang-tro-choi.md`.


## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |

## Đã hoàn thành (mới nhất trên cùng)

- 30/12/2026 - Nâng cấp thêm vào bản 1.1.0 (chưa ký, chưa đăng): Chế độ Hai người trên một máy: khớp thì được lật tiếp, sai thì đổi lượt, ai nhiều cặp hơn thì thắng. Mọi cỡ bàn đều mở, không ghi kỷ lục. Âm thanh từ gói chung. Chi tiết ở `CHANGELOG.md`.
- 26/12/2026 - Gỡ `web/` (ADR-0003 game-kit mục 4.4): APK 1.0.0 đã phát hành (`TsuGameLabs/tsumind-lat-manh-ghep-releases`), tên miền cũ
  301 về `https://game.tsumind.com/lat-manh-ghep/`; khung đồng bộ bản chấp nhận repo chỉ còn app. Pages `tsudev-lat-manh-ghep` GIỮ (chủ dự án gỡ
  sau 12 tháng). Bỏ 2 việc web cũ (danh mục tsudev.com, màu CSS sang token) - không còn web.
- 01/12/2026 - TM7b B9 (phiếu game-kit 20261201-TM7H): tên miền chính `https://lat-manh-ghep.tsumind.com` (canonical / og / og-image), khung đồng bộ game-kit 217011c, deploy Pages `tsudev-lat-manh-ghep`; `lat-manh-ghep.tsudev.com` giữ song song tới TM11.
- 01/12/2026 - TM7 lên production: Pages `tsudev-lat-manh-ghep` deploy từ main (token `~/.config/tsumind/cloudflare.env`); `https://lat-manh-ghep.tsudev.com` tiêu đề `| TsuMIND`, chân trang TsuMIND, Chromium 0 CSP / 0 lỗi console. Ảnh: `docs/anh-chup/tm7-lat-manh-ghep.webp`.
- 01/12/2026 - TM7 (phiếu 20261130-TM7 mục 9): đổi tên TsuDEV → TsuMIND, khung `tsumind-*`, kiểm tên nghiêm 0; phần chờ ở `docs/PLAN.md` Phase TM7b.
- 12/11/2026 - Lên production https://lat-manh-ghep.tsudev.com (Cloudflare Pages `tsudev-lat-manh-ghep`, tài khoản tsudev, CNAME proxied); header CSP / HSTS / nosniff / X-Frame-Options đúng `_headers`, og-image / favicon / manifest 200, chơi thử Chromium không lỗi. Deploy lại: `README.md` của `tsudev-game-kit` mục "Triển khai".
- 12/11/2026 - CSP bỏ `'unsafe-inline'` (script-src + style-src): 2 khối `<style>` -> `web/game.css` + `web/game-sau.css`, `style=""` (HTML + chuỗi `innerHTML`) -> lớp CSS, nạp `src/game.js` trực tiếp bằng `<script type="module">`, fallback bảng xếp hạng -> `src/du-phong-bxh.js`. Kiểm Chromium headless (CSP thật qua `tools/serve.mjs`) khi chơi: 0 vi phạm, 0 lỗi console; computed style khớp bản cũ.
- 12/11/2026 - Dựng repo độc lập trong hệ sinh thái tsudev, chuẩn hoá theo bộ quy ước tsudev v3.5.0 (xem `CHANGELOG.md`).

## Quyết định quan trọng

> Quyết định kiến trúc lớn thì viết ADR riêng theo `docs/templates/ADR.md` và chỉ
> ghi một dòng tham chiếu ở đây.

- 12/11/2026 - Game thuộc hệ sinh thái tsudev, repo private ở org `TsuGameLabs`; hạng C, dữ liệu D0; nơi khác tích hợp
  bằng liên kết. Khung dùng chung đồng bộ một chiều từ `TsuGameLabs/tsudev-game-kit`.

## Sự cố bảo mật

> Ghi theo `.standards/docs/SECURITY_BASELINE.md` mục 9. Để trống nếu chưa có.

- (chưa có)
