/// Luật lật thẻ - Dart thuần, không phụ thuộc Flutter (ADR-0002 game-kit mục 3.2).
library;

import 'dart:math';

import 'cap_do.dart';

enum TrangThaiThe { up, ngua, daKhop }

class The {
  The(this.mat);

  /// Chỉ số mặt thẻ (hai thẻ cùng [mat] là một cặp).
  final int mat;
  TrangThaiThe trangThai = TrangThaiThe.up;

  bool get ngua => trangThai != TrangThaiThe.up;
}

/// Kết quả một lần chạm thẻ.
enum SuKien {
  /// Chạm không có tác dụng (thẻ đang ngửa/đã khớp, ván đã xong).
  boQua,

  /// Lật thẻ thứ nhất của lượt.
  latMot,

  /// Lật thẻ thứ hai, khớp cặp.
  khop,

  /// Lật thẻ thứ hai, không khớp - hai thẻ chờ úp lại.
  khongKhop,

  /// Khớp cặp cuối cùng.
  thang,
}

/// Một ván chơi. Cách dùng: [cham] khi người chơi chạm thẻ; khi [SuKien.khongKhop], giao diện chờ [CapDo.choMs] rồi gọi
/// [upLai] (hoặc người chơi chạm thẻ khác - [cham] tự úp hai thẻ sai trước, để chơi nhanh không phải chờ).
class VanChoi {
  VanChoi(this.capDo, {int? hatGiong}) : the = _xepBai(capDo, Random(hatGiong));

  final CapDo capDo;
  final List<The> the;

  int luot = 0;
  int soCapDaKhop = 0;
  int diem = 0;
  int chuoi = 0;
  int chuoiDaiNhat = 0;
  int soLanSai = 0;

  int? _dauTien;
  List<int> _choUp = const [];

  bool get xong => soCapDaKhop == capDo.soCap;
  bool get dangCho => _choUp.isNotEmpty;
  bool get daBatDau => luot > 0 || _dauTien != null;
  List<int> get choUp => List.unmodifiable(_choUp);
  int get sao => xong ? capDo.saoTheoLuot(luot) : 0;

  static List<The> _xepBai(CapDo c, Random r) {
    assert(c.soThe.isEven, 'số thẻ phải chẵn');
    final ds = [for (var m = 0; m < c.soCap; m++) ...[The(m), The(m)]]..shuffle(r);
    return ds;
  }

  /// Úp hai thẻ sai đang chờ (nếu có).
  void upLai() {
    for (final i in _choUp) {
      the[i].trangThai = TrangThaiThe.up;
    }
    _choUp = const [];
  }

  SuKien cham(int i) {
    if (xong || i < 0 || i >= the.length) return SuKien.boQua;
    if (dangCho) upLai();
    final t = the[i];
    if (t.ngua) return SuKien.boQua;
    t.trangThai = TrangThaiThe.ngua;
    final dau = _dauTien;
    if (dau == null) {
      _dauTien = i;
      return SuKien.latMot;
    }
    _dauTien = null;
    luot++;
    if (the[dau].mat == t.mat) {
      the[dau].trangThai = TrangThaiThe.daKhop;
      t.trangThai = TrangThaiThe.daKhop;
      soCapDaKhop++;
      chuoi++;
      chuoiDaiNhat = max(chuoiDaiNhat, chuoi);
      // Khớp liên tiếp được thưởng thêm 2 điểm mỗi bậc chuỗi.
      diem += capDo.diemMoiCap + 2 * (chuoi - 1);
      return xong ? SuKien.thang : SuKien.khop;
    }
    chuoi = 0;
    soLanSai++;
    diem = max(0, diem - capDo.phatMoiLan);
    _choUp = [dau, i];
    return SuKien.khongKhop;
  }
}
