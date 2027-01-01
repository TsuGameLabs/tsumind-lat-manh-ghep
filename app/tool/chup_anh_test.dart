// Ảnh chụp app cho trang giới thiệu (Phase G2) - KHÔNG phải test CI (nằm ngoài test/).
import 'package:flutter_test/flutter_test.dart';
import 'package:lat_manh_ghep/giao_dien/man_choi.dart';
import 'package:lat_manh_ghep/giao_dien/man_phu.dart';
import 'package:lat_manh_ghep/loi/cap_do.dart';
import 'package:lat_manh_ghep/loi/van_choi.dart';
import 'package:lat_manh_ghep/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'phong_chup.dart';

void main() {
  setUpAll(napPhong);

  NoiLuuBoNho noi() {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    return n;
  }

  Future<void> manHinh(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
  }

  testWidgets('1-man-chinh', (t) async {
    await manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/1-man-chinh.png');
  });

  testWidgets('2-dang-choi', (t) async {
    await manHinh(t);
    const hat = 4;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChoi(chiSoCap: 2, hatGiong: hat)));
    await t.pumpAndSettle();
    final mat = VanChoi(dsCapDo[2], hatGiong: hat).the.map((e) => e.mat).toList();
    // Ghép 3 cặp, rồi lật một thẻ.
    var ghep = 0;
    for (var i = 0; i < mat.length && ghep < 3; i++) {
      final j = mat.indexOf(mat[i], i + 1);
      if (j < 0) continue;
      await t.tap(find.byKey(ValueKey('the-$i')));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.byKey(ValueKey('the-$j')));
      await t.pumpAndSettle();
      ghep++;
    }
    await choAnh(t);
    final doi = [for (var i = 0; i < mat.length; i++) i].where((i) => mat.indexOf(mat[i]) == i).toList()[ghep];
    await t.tap(find.byKey(ValueKey('the-$doi')));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/2-dang-choi.png');
    // Lúc vừa khớp: lá và cánh hoa đang bay.
    await t.tap(find.byKey(ValueKey('the-${mat.indexOf(mat[doi], doi + 1)}')));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await chup(t, 'anh/ra-soat/khop.png');
    await t.pumpAndSettle();
  });

  testWidgets('3-chon-cap', (t) async {
    await manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChonCap()));
    await t.pumpAndSettle();
    await chup(t, 'anh/3-chon-cap.png');
  });

  // Ảnh rà soát (không đưa lên trang): Tối, cỡ chữ lớn, màn nhỏ, máy tính bảng ngang.
  Future<void> raSoat(WidgetTester t, String ten, Widget man, {bool toi = false, Size co = const Size(1080, 2340), double dpr = 2.625, double chu = 1}) async {
    t.view.physicalSize = co;
    t.view.devicePixelRatio = dpr;
    t.view.padding = FakeViewPadding(top: 24 * dpr, bottom: 24 * dpr);
    t.platformDispatcher.textScaleFactorTestValue = chu;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final n = noi();
    CaiDat(n, thongTinGame.id).cheDoSang = toi ? CheDoSang.toi : CheDoSang.sang;
    for (var i = 0; i < 3; i++) {
      await SoKyLuc(n, thongTinGame.id).ghi(i, KetQuaLuot(diem: 320 - i * 40, sao: 3 - i, giay: 65, luot: 9, ngay: DateTime(2026, 12, 27)));
    }
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => man));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/ra-soat/$ten.png');
  }

  testWidgets('rs chinh-toi', (t) => raSoat(t, 'chinh-toi', const ManChinh(), toi: true));
  testWidgets('rs chinh-chu-2', (t) => raSoat(t, 'chinh-chu-2', const ManChinh(), co: const Size(750, 1334), dpr: 2, chu: 2));
  testWidgets('rs chinh-ngang', (t) => raSoat(t, 'chinh-ngang', const ManChinh(), co: const Size(1280, 800), dpr: 1));
  testWidgets('rs choi-toi', (t) => raSoat(t, 'choi-toi', const ManChoi(chiSoCap: 0, hatGiong: 4), toi: true));
  testWidgets('rs choi-6x6', (t) => raSoat(t, 'choi-6x6', const ManChoi(chiSoCap: 6, hatGiong: 4), co: const Size(750, 1334), dpr: 2));
  testWidgets('rs choi-ngang', (t) => raSoat(t, 'choi-ngang', const ManChoi(chiSoCap: 4, hatGiong: 4), co: const Size(1280, 800), dpr: 1));
  testWidgets('rs cap', (t) => raSoat(t, 'cap', const ManChonCap()));
  testWidgets('rs cap-toi-13', (t) => raSoat(t, 'cap-toi-13', const ManChonCap(), toi: true, chu: 1.3));
  testWidgets('rs chu-de', (t) => raSoat(t, 'chu-de', const ManChuDe()));
  testWidgets('rs ky-luc', (t) => raSoat(t, 'ky-luc', const ManKyLuc()));
  testWidgets('rs hai-cap', (t) => raSoat(t, 'hai-cap', const ManChonCap(haiNguoi: true)));
  testWidgets('rs hai-choi', (t) => raSoat(t, 'hai-choi', const ManChoi(chiSoCap: 2, hatGiong: 4, haiNguoi: true)));
  testWidgets('rs hai-choi-chu-2', (t) => raSoat(t, 'hai-choi-chu-2', const ManChoi(chiSoCap: 2, hatGiong: 4, haiNguoi: true), toi: true, co: const Size(750, 1334), dpr: 2, chu: 2));
}

/// Chụp có bóng đổ thật (flutter test mặc định vẽ bóng thành khối đen).
Future<void> chup(WidgetTester t, String tep) async {
  debugDisableShadows = false;
  void veLai(RenderObject o) {
    o.markNeedsPaint();
    o.visitChildren(veLai);
  }

  veLai(t.binding.renderViews.first);
  await t.pump();
  await expectLater(find.byType(UngDungGame), matchesGoldenFile(tep));
  debugDisableShadows = true;
}
