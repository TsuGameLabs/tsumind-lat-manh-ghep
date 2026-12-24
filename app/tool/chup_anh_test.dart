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
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/1-man-chinh.png'));
  });

  testWidgets('2-dang-choi', (t) async {
    await manHinh(t);
    const hat = 4;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChoi(chiSoCap: 3, hatGiong: hat)));
    await t.pumpAndSettle();
    final mat = VanChoi(dsCapDo[3], hatGiong: hat).the.map((e) => e.mat).toList();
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
    await t.tap(find.byKey(const ValueKey('the-15')));
    await t.pumpAndSettle();
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/2-dang-choi.png'));
  });

  testWidgets('3-chon-cap', (t) async {
    await manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChonCap()));
    await t.pumpAndSettle();
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/3-chon-cap.png'));
  });
}
