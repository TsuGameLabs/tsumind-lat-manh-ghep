import 'package:lat_manh_ghep/giao_dien/mat_the.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lat_manh_ghep/loi/cap_do.dart';
import 'package:lat_manh_ghep/loi/van_choi.dart';

/// Tìm vị trí cặp của thẻ i.
int cap(VanChoi v, int i) => [for (var j = 0; j < v.the.length; j++) j].firstWhere((j) => j != i && v.the[j].mat == v.the[i].mat);

/// Chỉ số một thẻ không cùng cặp với i và còn úp.
int khac(VanChoi v, int i) =>
    [for (var j = 0; j < v.the.length; j++) j].firstWhere((j) => j != i && v.the[j].mat != v.the[i].mat && !v.the[j].ngua);

void main() {
  test('mọi cấp có số thẻ chẵn, mỗi mặt đúng hai thẻ', () {
    for (final c in dsCapDo) {
      final v = VanChoi(c, hatGiong: 1);
      expect(v.the.length, c.soThe);
      final dem = <int, int>{};
      for (final t in v.the) {
        dem[t.mat] = (dem[t.mat] ?? 0) + 1;
      }
      expect(dem.length, c.soCap);
      expect(dem.values.every((n) => n == 2), isTrue);
    }
  });

  test('cùng hạt giống thì cùng thứ tự, khác hạt giống thì khác', () {
    final a = VanChoi(dsCapDo[6], hatGiong: 7).the.map((t) => t.mat).toList();
    final b = VanChoi(dsCapDo[6], hatGiong: 7).the.map((t) => t.mat).toList();
    final c = VanChoi(dsCapDo[6], hatGiong: 8).the.map((t) => t.mat).toList();
    expect(a, b);
    expect(a, isNot(c));
  });

  test('lật một thẻ rồi thẻ cùng cặp: khớp, cộng điểm, tính một lượt', () {
    final v = VanChoi(dsCapDo[2], hatGiong: 3);
    expect(v.cham(0), SuKien.latMot);
    expect(v.cham(cap(v, 0)), SuKien.khop);
    expect(v.luot, 1);
    expect(v.diem, dsCapDo[2].diemMoiCap);
    expect(v.the[0].trangThai, TrangThaiThe.daKhop);
  });

  test('không khớp: phạt, chờ úp; upLai úp hai thẻ', () {
    final c = dsCapDo[2];
    final v = VanChoi(c, hatGiong: 3);
    v.cham(0);
    v.cham(cap(v, 0));
    final a = v.the.indexWhere((t) => !t.ngua);
    v.cham(a);
    final b = khac(v, a);
    expect(v.cham(b), SuKien.khongKhop);
    expect(v.dangCho, isTrue);
    expect(v.diem, c.diemMoiCap - c.phatMoiLan);
    expect(v.soLanSai, 1);
    v.upLai();
    expect(v.the[a].trangThai, TrangThaiThe.up);
    expect(v.the[b].trangThai, TrangThaiThe.up);
    expect(v.dangCho, isFalse);
  });

  test('chạm thẻ khác khi đang chờ: tự úp hai thẻ sai rồi lật thẻ mới', () {
    final v = VanChoi(dsCapDo[3], hatGiong: 5);
    v.cham(0);
    final b = khac(v, 0);
    v.cham(b);
    final c = [for (var j = 0; j < v.the.length; j++) j].firstWhere((j) => j != 0 && j != b);
    expect(v.cham(c), SuKien.latMot);
    expect(v.the[0].trangThai, TrangThaiThe.up);
    expect(v.the[b].trangThai, TrangThaiThe.up);
    expect(v.the[c].ngua, isTrue);
  });

  test('chạm lại thẻ đang ngửa hoặc đã khớp: bỏ qua, không tính lượt', () {
    final v = VanChoi(dsCapDo[0], hatGiong: 2);
    v.cham(0);
    expect(v.cham(0), SuKien.boQua);
    v.cham(cap(v, 0));
    expect(v.cham(0), SuKien.boQua);
    expect(v.luot, 1);
  });

  test('điểm không âm', () {
    final v = VanChoi(dsCapDo[6], hatGiong: 9);
    for (var k = 0; k < 5; k++) {
      final a = v.the.indexWhere((t) => !t.ngua);
      v.cham(a);
      v.cham(khac(v, a));
      v.upLai();
    }
    expect(v.diem, 0);
  });

  test('chơi hoàn hảo: thắng, 3 sao, thưởng chuỗi', () {
    final c = dsCapDo[1];
    final v = VanChoi(c, hatGiong: 4);
    SuKien? cuoi;
    for (var i = 0; i < v.the.length; i++) {
      if (v.the[i].ngua) continue;
      v.cham(i);
      cuoi = v.cham(cap(v, i));
    }
    expect(cuoi, SuKien.thang);
    expect(v.xong, isTrue);
    expect(v.luot, c.soCap);
    expect(v.sao, 3);
    expect(v.chuoiDaiNhat, c.soCap);
    // Tổng = n*diem + 2*(0+1+...+(n-1))
    expect(v.diem, c.soCap * c.diemMoiCap + c.soCap * (c.soCap - 1));
    expect(v.cham(0), SuKien.boQua);
  });

  test('ngưỡng sao theo số lượt', () {
    final c = dsCapDo[3]; // 8 cặp
    expect(c.saoTheoLuot(c.luot3Sao), 3);
    expect(c.saoTheoLuot(c.luot3Sao + 1), 2);
    expect(c.saoTheoLuot(c.luot2Sao), 2);
    expect(c.saoTheoLuot(c.luot2Sao + 1), 1);
  });

  test('chạm ngoài phạm vi: bỏ qua', () {
    final v = VanChoi(dsCapDo[0]);
    expect(v.cham(-1), SuKien.boQua);
    expect(v.cham(999), SuKien.boQua);
  });

  test('hai người: khớp thì giữ lượt, sai thì đổi lượt, đếm cặp riêng, có người thắng', () {
    final v = VanChoi(dsCapDo[0], hatGiong: 7, haiNguoi: true);
    int doi(int i) => [for (var k = 0; k < v.the.length; k++) k].firstWhere((k) => k != i && v.the[k].mat == v.the[i].mat);
    v
      ..cham(0)
      ..cham(doi(0));
    expect(v.nguoi, 0);
    expect(v.capCuaNguoi, [1, 0]);
    final con = [for (var k = 0; k < v.the.length; k++) if (!v.the[k].ngua) k];
    final a = con.first, saiVoi = con.firstWhere((k) => v.the[k].mat != v.the[a].mat);
    v
      ..cham(a)
      ..cham(saiVoi);
    expect(v.nguoi, 1);
    for (final k in con) {
      if (v.the[k].trangThai == TrangThaiThe.daKhop) continue;
      v
        ..cham(k)
        ..cham(doi(k));
    }
    expect(v.xong, isTrue);
    expect(v.capCuaNguoi, [1, 2]);
    expect(v.nguoiThang, 1);
  });

  test('chủ đề đã lưu ở bản cũ mà nay bỏ thì về chủ đề đầu', () {
    for (final cu in ['dong-vat', 'trai-cay']) {
      expect(chuDeTheoId(cu).id, 'thien-nhien');
    }
    expect(chuDeTheoId('con-so').id, 'con-so');
  });
}
