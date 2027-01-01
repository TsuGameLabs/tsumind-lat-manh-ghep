import 'package:flutter_test/flutter_test.dart';
import 'package:lat_manh_ghep/giao_dien/man_choi.dart';
import 'package:lat_manh_ghep/giao_dien/man_phu.dart';
import 'package:lat_manh_ghep/loi/cap_do.dart';
import 'package:lat_manh_ghep/loi/van_choi.dart';
import 'package:lat_manh_ghep/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

/// Nơi lưu đã xem hướng dẫn, để test không bị bảng hướng dẫn che.
NoiLuuBoNho noiDaXemHuongDan() {
  final n = NoiLuuBoNho();
  CaiDat(n, thongTinGame.id).daXemHuongDan = true;
  return n;
}

void main() {
  testWidgets('màn chính hiện tên game, nút chơi và các nút phụ', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(find.text('Lật Mảnh\nGhép'), findsOneWidget);
    expect(find.text('Chơi ngay'), findsOneWidget);
    expect(find.text('Chọn cấp'), findsOneWidget);
    expect(find.text('Kỷ lục'), findsOneWidget);
  });

  testWidgets('chọn cấp: cấp 1 mở, cấp 2 khoá', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChonCap()));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^Cấp 1, Làm quen.*sao')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Cấp 2, .*đang khoá')), findsOneWidget);
  });

  testWidgets('chơi trọn cấp 1 không sai: 3 sao, ghi kỷ lục, mở cấp 2', (t) async {
    const hat = 11;
    final n = noiDaXemHuongDan();
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(chiSoCap: 0, hatGiong: hat)));
    await t.pumpAndSettle();
    expect(t.widget<GiuVan>(find.byType(GiuVan)).ban, isFalse, reason: 'chưa bắt đầu thì không hoãn khoá cập nhật');
    final mau = VanChoi(dsCapDo[0], hatGiong: hat).the.map((e) => e.mat).toList();
    final daLat = <int>{};
    for (var i = 0; i < mau.length; i++) {
      if (daLat.contains(i)) continue;
      final j = [for (var k = 0; k < mau.length; k++) k].firstWhere((k) => k != i && mau[k] == mau[i]);
      daLat.addAll([i, j]);
      await t.tap(find.byKey(ValueKey('the-$i')));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.byKey(ValueKey('the-$j')));
      await t.pump(const Duration(milliseconds: 400));
    }
    await t.pumpAndSettle();
    expect(find.text('Hoàn thành cấp 1'), findsOneWidget);
    expect(t.widget<GiuVan>(find.byType(GiuVan)).ban, isTrue, reason: 'hộp kết quả còn mở: vẫn hoãn khoá');
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.bySemanticsLabel('3 trên 3 sao')), findsOneWidget);
    expect(find.text('Kỷ lục mới!'), findsOneWidget);
    expect(SoKyLuc(n, thongTinGame.id).daMo(1), isTrue);
    await t.widget<GiuVan>(find.byType(GiuVan)).ghi!();
    expect(SoKyLuc(n, thongTinGame.id).top(0).length, 1, reason: 'ghi trước khi khoá không ghi trùng kỷ lục');

    // Ván sau đồng hồ phải chạy lại từ 0, không đứng ở 0:00.
    await t.tap(find.text('Chơi lại'));
    await t.pumpAndSettle();
    expect(t.widget<GiuVan>(find.byType(GiuVan)).ban, isFalse, reason: 'ván mới chưa bắt đầu');
    await t.tap(find.byKey(const ValueKey('the-0')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('0:03'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('hai người chơi: mọi cỡ bàn mở, xong thì báo người thắng, không ghi kỷ lục', (t) async {
    final n = noiDaXemHuongDan();
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChonCap(haiNguoi: true)));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    await t.pumpWidget(UngDungGame(key: UniqueKey(), thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(chiSoCap: 0, hatGiong: 5, haiNguoi: true)));
    await t.pumpAndSettle();
    expect(find.text('Đến lượt'), findsOneWidget);
    final mau = VanChoi(dsCapDo[0], hatGiong: 5).the.map((e) => e.mat).toList();
    for (var m = 0; m < dsCapDo[0].soCap; m++) {
      for (var i = 0; i < mau.length; i++) {
        if (mau[i] != m) continue;
        await t.tap(find.byKey(ValueKey('the-$i')));
        await t.pump(const Duration(milliseconds: 400));
      }
    }
    await t.pumpAndSettle();
    expect(find.text('Người 1 thắng!'), findsOneWidget);
    expect(SoKyLuc(n, thongTinGame.id).tot(0), isNull);
  });

  testWidgets('lật sai thì hai thẻ tự úp lại sau thời gian chờ', (t) async {
    const hat = 5;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChoi(chiSoCap: 0, hatGiong: hat)));
    await t.pumpAndSettle();
    final mau = VanChoi(dsCapDo[0], hatGiong: hat).the.map((e) => e.mat).toList();
    final j = [for (var k = 1; k < mau.length; k++) k].firstWhere((k) => mau[k] != mau[0]);
    await t.tap(find.byKey(const ValueKey('the-0')));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.byKey(ValueKey('the-$j')));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.bySemanticsLabel('Thẻ úp'), findsNWidgets(mau.length - 2));
    await t.pump(Duration(milliseconds: dsCapDo[0].choMs + 50));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Thẻ úp'), findsNWidgets(mau.length));
  });

  // Cổng ADR-0002 mục 3.3: 4,7 inch, máy tính bảng dọc/ngang, cỡ chữ hệ thống 1,3 và 2,0, Sáng/Tối.
  for (final (ten, co) in const [('4,7 inch', Size(375, 667)), ('nhỏ 320', Size(320, 568)), ('dài', Size(412, 915)), ('bảng dọc', Size(800, 1280)), ('bảng ngang', Size(1280, 800))]) {
    for (final chu in const [1.0, 1.3, 2.0]) {
      testWidgets('không tràn: $ten, chữ $chu', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = co;
        t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        t.platformDispatcher.textScaleFactorTestValue = chu;
        t.platformDispatcher.platformBrightnessTestValue = chu == 1.3 ? Brightness.dark : Brightness.light;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        final n = noiDaXemHuongDan();
        await SoKyLuc(n, thongTinGame.id).ghi(0, KetQuaLuot(diem: 1234, sao: 2, giay: 65, luot: 7, ngay: DateTime(2026)));
        for (final man in <Widget>[const ManChinh(), const ManChoi(chiSoCap: 3, hatGiong: 4), const ManChoi(chiSoCap: 6, hatGiong: 4), const ManChonCap(), const ManChuDe(), const ManKyLuc()]) {
          await t.pumpWidget(UngDungGame(key: UniqueKey(), thongTin: thongTinGame, noi: n, manDau: (_) => man));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: '${man.runtimeType}');
          // Màn 320 dp nhỏ hơn mức hỗ trợ (4,7 inch): chỉ cần không tràn.
          if (co.width >= 360) await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        }
      });
    }
  }

  testWidgets('giảm chuyển động: màn chính hiện đủ ngay, không chờ hoạt ảnh', (t) async {
    final n = noiDaXemHuongDan();
    CaiDat(n, thongTinGame.id).giamChuyenDong = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChinh()));
    await t.pump();
    await t.pump();
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('màn 384x592: nút chơi thấy ngay, không phải cuộn', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(384, 592);
    t.view.padding = const FakeViewPadding(top: 24);
    addTearDown(t.view.reset);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(t.getRect(find.text('Kỷ lục')).bottom, lessThanOrEqualTo(592));
  });
}
