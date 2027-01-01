import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'mat_the.dart';

/// Tuỳ chọn riêng của Lật Mảnh Ghép: chủ đề thẻ và cấp chơi gần nhất.
class TuyChon {
  TuyChon._(this._kho) {
    final d = _kho.doc();
    final cd = d['chu_de'] as String? ?? theoCap;
    _chuDe = cd == theoCap ? cd : chuDeTheoId(cd).id; // chủ đề bản cũ đã bỏ thì về chủ đề đầu
    _capCuoi = d['cap_cuoi'] as int? ?? 0;
  }

  static const theoCap = 'theo-cap';
  static final _bo = Expando<TuyChon>();

  /// Một bản cho mỗi nơi lưu (tránh đọc lại kho mỗi lần dựng màn).
  static TuyChon cua(NoiLuu noi) => _bo[noi] ??= TuyChon._(KhoLuu(noi: noi, tienTo: 'lat-manh-ghep.tuy-chon', phienBan: 1));

  final KhoLuu _kho;
  late String _chuDe;
  late int _capCuoi;

  String get chuDe => _chuDe;
  int get capCuoi => _capCuoi;

  set chuDe(String v) {
    _chuDe = v;
    _luu();
  }

  set capCuoi(int v) {
    if (v == _capCuoi) return;
    _capCuoi = v;
    _luu();
  }

  void _luu() => _kho.ghi({'chu_de': _chuDe, 'cap_cuoi': _capCuoi});
}
