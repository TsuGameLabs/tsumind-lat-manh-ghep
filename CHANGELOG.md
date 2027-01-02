# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

## [1.2.1] - 02/01/2027

### Sửa

- Hình không còn khựng mỗi khi phát tiếng.
- Chạm mượt hơn: mỗi lượt chỉ vẽ lại chỗ thay đổi.
- Vào màn mới mượt hơn trên máy yếu.
- Lần chạm nút đầu tiên sau khi cài không còn khựng.
- Hộp kết quả hiện ra lần đầu không còn khựng.

## [1.2.0] - 02/01/2027

### Thêm
- Chủ đề "Thiên nhiên Việt Nam": 18 tranh tự vẽ theo lối khắc gỗ (trâu, sen, cá chép, sếu, chà vá, thốt nốt...), có ghi tên hình khi thẻ đủ cao.
- Thẻ khớp thì nảy lên, tung lá và cánh hoa rơi theo trọng lực. Tắt khi máy bật giảm chuyển động.

### Đổi
- Mục Quyền riêng tư ở màn Giới thiệu chỉ nói nơi lưu tiến độ và các kết nối mạng.
- Thẻ nhấc lên khi lật, nảy nhẹ khi mở; mặt lưng mới có hoa văn trống đồng ôm mảnh ghép.
- Con số và hình khối vẽ lại theo cùng kiểu giấy và khung mực.

### Bỏ
- Hai chủ đề biểu tượng cảm xúc "Động vật" và "Trái cây". Máy đang chọn hai chủ đề này tự chuyển sang "Thiên nhiên Việt Nam".

## [1.1.2] - 01/01/2027

### Đổi
- Có bản mới khi đang chơi thì màn "Cần cập nhật ứng dụng" chờ tới hết ván (tối đa 10 phút), không làm mất ván và kết quả.
- Kết quả luôn được ghi xuống máy trước khi màn này hiện.

## [1.1.0] - 30/12/2026

### Thêm
- Chế độ Hai người trên một máy: khớp thì được lật tiếp, sai thì đổi lượt, ai nhiều cặp hơn thì thắng. Mọi cỡ bàn đều mở, không ghi kỷ lục.
- Bộ âm thanh riêng tự tổng hợp cho chạm, đúng, sai, thắng thay tiếng "tách" của hệ thống; tắt được trong Cài đặt.

### Đổi
- Giao diện riêng (phiếu game-kit BG-0043): nền, tranh mở đầu tự lật, menu, chọn cấp và thanh tiến độ đều là mảnh ghép cài vào nhau.
- Bàn thẻ co giãn lấp chỗ trống; mặt lưng thẻ và nền đổi màu theo chủ đề.
- Khi chơi cho biết còn bao nhiêu lượt để giữ mức sao.
- Chủ đề Hình khối có thêm kiểu rỗng và có chấm để phân biệt không cần nhìn màu.

### Sửa
- Đồng hồ đứng ở 0:00 từ ván thứ hai trở đi trong cùng một lần mở màn chơi.
- Chế độ Tối: chữ và nút màu nhấn đạt tương phản 4,5:1. Cỡ chữ hệ thống 2,0 không còn tràn. Biểu tượng thanh trạng thái đọc được.
- Cấp đang khoá đọc được tên và kích thước (trước quá mờ).

### Thêm
- App Android `app/` (Flutter 3.50.3, `com.tsumind.latmanhghep`, ADR-0002 game-kit Phase G1): 7 cấp giữ từ bản web (2x3 tới
  6x6), 4 chủ đề thẻ vẽ bằng Flutter (động vật, trái cây, con số, hình khối), thẻ lật 3D, thưởng chuỗi khớp liên tiếp, 3 sao theo
  số lượt, mở khoá cấp, kỷ lục 10 lượt tốt nhất mỗi cấp, tạm dừng/tự dừng khi rời app, hướng dẫn lần đầu, cài đặt âm thanh/rung/
  giảm chuyển động/Sáng-Tối, không quyền mạng. 14 test (10 luật chơi + 4 giao diện). CI `android.yml`.

### Đổi
- Đổi tên TsuDEV → TsuMIND (TM7, 01/12/2026): khung `tsumind-*` (chân trang, lõi game, biểu tượng TsuMIND), `<head>` sinh bởi `chuan-hoa-tsumind.py` (tiêu đề `| TsuMIND`), README / giấy phép / `package.json` `@tsumind/*`, kiểm tên nghiêm thoát 0 (ngoại lệ ở `allowlist-legacy.txt`). Tên miền giữ `*.tsudev.com` tới khi `tsumind.com` trả 200 (`docs/PLAN.md` Phase TM7b).

### Bảo mật
- CSP bỏ `'unsafe-inline'` (script-src + style-src) (12/11/2026): 2 khối `<style>` -> `web/game.css` + `web/game-sau.css`, `style=""` (HTML + chuỗi `innerHTML`) -> lớp CSS, nạp `src/game.js` trực tiếp bằng `<script type="module">`, fallback bảng xếp hạng -> `src/du-phong-bxh.js`.
- `kiem-tra` (khung): chặn `'unsafe-inline'` trong `_headers`, `<script>` / `<style>` / `style=""` / `on*=""` nội tuyến
  trong HTML và chuỗi `style=""` trong mã nguồn JS.

### Thêm
- Triển khai production https://lat-manh-ghep.tsudev.com (Cloudflare Pages `tsudev-lat-manh-ghep`) (12/11/2026).
- Repo độc lập trong hệ sinh thái tsudev (12/11/2026): bộ quy ước tsudev v3.5.0, nhận diện tsudev (siêu dữ liệu,
  chân trang, token, bộ favicon / og-image / manifest), CSP, cổng kiểm `kiem-tra` + CI + hook gitleaks.

### Sửa
- `<html data-theme="dark">`, `<body data-platform="web">`: token màu tsudev có giá trị (12/11/2026).
- `kiem-tra`: trong bản build bỏ qua `http://localhost` trần (không cổng, không đường dẫn) - thư viện dùng làm URL gốc
  để phân tích đường dẫn, không gọi mạng; mã nguồn vẫn bắt mọi dạng (12/11/2026).
