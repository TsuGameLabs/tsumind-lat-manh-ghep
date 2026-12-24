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
    expect(find.text('Lật Mảnh Ghép'), findsOneWidget);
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
    expect(find.bySemanticsLabel('3 trên 3 sao'), findsOneWidget);
    expect(find.text('Kỷ lục mới!'), findsOneWidget);
    expect(SoKyLuc(n, thongTinGame.id).daMo(1), isTrue);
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
}
