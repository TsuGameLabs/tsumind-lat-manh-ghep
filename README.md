<img src="app/assets/logo.png" alt="Lật Mảnh Ghép" width="48" height="48" />

# Lật Mảnh Ghép

Lật thẻ tìm cặp hình giống nhau qua nhiều cấp độ và chủ đề - rèn trí nhớ, sự tập trung và tư duy logic.

Một sản phẩm của [TsuMIND](https://tsudev.com) (thương hiệu trò chơi: TsuGameLabs). <!-- TMNC-EXCEPTION: tên miền cũ còn phục vụ tới khi tsumind.com trả 200 (TM4/TM6) -->

- **Hạng sản phẩm**: C - ngoại tuyến (`AUTH_AND_ACCOUNT.md` mục 1): mở ra là chơi, không tài khoản, không máy chủ.
- **Thể loại**: Trò chơi giải đố
- **Trang giới thiệu**: https://game.tsumind.com/lat-manh-ghep/ (dựng từ `TsuGameLabs/tsumind-game-kit`, ADR-0003). Tên miền cũ
  `lat-manh-ghep.tsumind.com` / `lat-manh-ghep.tsudev.com` chuyển hướng 301 về đó (26/12/2026). <!-- TMNC-EXCEPTION: tên miền cũ đang chuyển hướng (D-07) -->
- **Tải app**: https://github.com/TsuGameLabs/tsumind-lat-manh-ghep-releases/releases/latest (APK ký, kèm `SHA256SUMS.txt`)
- **Repo**: `TsuGameLabs/tsumind-lat-manh-ghep` (private) - danh mục chung ở `TsuGameLabs/tsumind-game-kit`.

## App Android (ADR-0002 game-kit: app cài đặt, Android trước)

Từ 25/12/2026 trò chơi phát hành bằng **app Android** (`app/`, Flutter 3.50.3). Bản chơi trên trình duyệt (`web/`) đã gỡ 26/12/2026
(ADR-0003 game-kit mục 4.4), còn trong lịch sử git. App không có quyền mạng, không quảng cáo, không thu thập dữ liệu.

```bash
cd app
flutter pub get
flutter analyze --fatal-infos && flutter test          # lõi luật chơi + giao diện
flutter run                                            # máy thật / giả lập Android 7.0+
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64
```

| Phần | Nơi |
| --- | --- |
| Luật chơi Dart thuần (không Flutter) | `app/lib/loi/` - 7 cấp `cap_do.dart`, ván chơi `van_choi.dart` |
| Giao diện | `app/lib/giao_dien/` - màn chơi, thẻ lật 3D, chọn cấp, chủ đề, kỷ lục |
| Khung chung (chép từ game-kit, KHÔNG sửa) | `app/goi/tsumind_game_kit/` |
| CI | `.github/workflows/android.yml` - phân tích, test, APK tách ABI + AAB, kiểm quyền, tải ≤ 10 MiB |

## Cổng kiểm

Yêu cầu: Node >= 22, `gitleaks` (hook pre-commit bắt buộc), bash.

```bash
npm run prepare           # bật hook .githooks/pre-commit (một lần sau khi clone)
npm run kiem-tra          # cổng kiểm khung: LF, tệp bí mật, gitleaks, dấu vết hệ thống cũ (repo chỉ còn app)
npm run check-standards   # cổng kiểm quy ước TsuMIND
```

## Cấu trúc

```
app/                 app Android Flutter (luật chơi, giao diện, test, tool/chup_anh_test.dart)
app/goi/             gói tsumind_game_kit chép từ game-kit (đừng sửa tại đây)
brand/nguon/         logo gốc của game
docs/                tài liệu riêng của repo
logs/                STATE.md, LOCKS.md, handover/ - phối hợp giữa các phiên
.standards/          bản sao CHỈ-ĐỌC bộ quy ước TsuMIND
tools/, .githooks/   công cụ + hook (đồng bộ từ tsumind-game-kit)
```

## Phát hành

CI (`.github/workflows/android.yml`) dựng APK tách ABI trên mỗi lượt `main`; chủ dự án ký ngoại tuyến và đăng lên
`TsuGameLabs/tsumind-lat-manh-ghep-releases` bằng `tools/ky-phat-hanh-apk.sh` của game-kit (`docs/PHAT_HANH.md` ở đó). Dấu vân tay
chứng chỉ ký (SHA-256): `E0:9D:0C:A4:C3:07:89:6D:C6:62:9A:2C:D9:DB:AC:ED:16:B5:CE:6A:E6:63:8B:7F:2D:8E:03:FB:A7:6D:7D:46`.
Phiên bản và CHANGELOG theo `.standards/docs/VERSIONING.md`.

Bảo mật: `SECURITY.md`. Ghi công: `NOTICE.md`. Giấy phép: `LICENSE`.
