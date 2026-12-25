import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/cap_do.dart';
import '../loi/van_choi.dart';
import 'mat_the.dart';
import 'the_bai.dart';
import 'tuy_chon.dart';

class ManChoi extends StatefulWidget {
  const ManChoi({super.key, required this.chiSoCap, this.hatGiong});
  final int chiSoCap;

  /// Cho test: cố định thứ tự thẻ.
  final int? hatGiong;

  @override
  State<ManChoi> createState() => _ManChoiState();
}

class _ManChoiState extends State<ManChoi> {
  late int _cap = widget.chiSoCap;
  late VanChoi _van;
  late ChuDeThe _chuDe;
  Timer? _dongHo;
  Timer? _henUp;
  int _giay = 0;
  bool _tamDung = false;
  bool _dangMoHop = false;
  List<int> _vuaSai = const [];

  CapDo get _c => dsCapDo[_cap];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_daKhoiTao) {
      _daKhoiTao = true;
      _batDau();
      final dv = DichVuGame.cua(context);
      if (!dv.caiDat.daXemHuongDan) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) moHuongDan(context);
        });
      }
    }
  }

  bool _daKhoiTao = false;

  void _batDau() {
    _dongHo?.cancel();
    _henUp?.cancel();
    final tc = TuyChon.cua(DichVuGame.cua(context).noi);
    tc.capCuoi = _cap;
    _chuDe = chuDeTheoId(tc.chuDe == TuyChon.theoCap ? _c.chuDe : tc.chuDe);
    _van = VanChoi(_c, hatGiong: widget.hatGiong);
    _giay = 0;
    _tamDung = false;
    _vuaSai = const [];
  }

  void _chayDongHo() {
    _dongHo ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_tamDung && !_van.xong && mounted) setState(() => _giay++);
    });
  }

  @override
  void dispose() {
    _dongHo?.cancel();
    _henUp?.cancel();
    super.dispose();
  }

  Duration get _thoiLuongLat {
    final dv = DichVuGame.cua(context);
    return dv.caiDat.thoiLuong(Duration(milliseconds: _c.latMs), heThongGiam: MediaQuery.of(context).disableAnimations);
  }

  void _cham(int i) {
    if (_tamDung || _dangMoHop) return;
    final dv = DichVuGame.cua(context);
    _henUp?.cancel();
    final sk = _van.cham(i);
    if (sk == SuKien.boQua) return;
    _chayDongHo();
    setState(() => _vuaSai = sk == SuKien.khongKhop ? _van.choUp : const []);
    switch (sk) {
      case SuKien.latMot:
        dv.phanHoi.cham();
      case SuKien.khop:
        dv.phanHoi.dung();
      case SuKien.khongKhop:
        dv.phanHoi.sai();
        _henUp = Timer(Duration(milliseconds: _c.choMs), () {
          if (!mounted) return;
          setState(() {
            _van.upLai();
            _vuaSai = const [];
          });
        });
      case SuKien.thang:
        dv.phanHoi.thang();
        _dongHo?.cancel();
        unawaited(_ketThuc());
      case SuKien.boQua:
        break;
    }
  }

  Future<void> _ketThuc() async {
    final dv = DichVuGame.cua(context);
    // Để thẻ cuối lật xong trước khi hiện kết quả.
    await Future<void>.delayed(_thoiLuongLat + const Duration(milliseconds: 250));
    if (!mounted) return;
    final kq = KetQuaLuot(diem: _van.diem, sao: _van.sao, giay: _giay, luot: _van.luot, ngay: DateTime.now());
    final moi = await dv.kyLuc.ghi(_cap, kq);
    if (!mounted) return;
    _dangMoHop = true;
    final coTiep = _cap + 1 < dsCapDo.length;
    final chon = await moKetQua(
      context,
      tieuDe: 'Hoàn thành cấp ${_cap + 1}',
      sao: kq.sao,
      kyLucMoi: moi,
      coCapTiep: coTiep,
      soLieu: [
        ('Điểm', '${kq.diem}'),
        ('Số lượt', '${kq.luot}  (3 sao: ≤ ${_c.luot3Sao})'),
        ('Thời gian', dinhDangGiay(kq.giay)),
        ('Chuỗi đúng dài nhất', '${_van.chuoiDaiNhat}'),
      ],
    );
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonKetQua.capTiep:
        setState(() {
          _cap++;
          _batDau();
        });
      case LuaChonKetQua.choiLai:
        setState(_batDau);
      case LuaChonKetQua.veManChinh:
        Navigator.of(context).pop();
    }
  }

  Future<void> _moTamDung() async {
    if (_dangMoHop || _van.xong) return;
    setState(() => _tamDung = true);
    _dangMoHop = true;
    final chon = await moTamDung(context);
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonTamDung.tiepTuc:
        setState(() => _tamDung = false);
      case LuaChonTamDung.choiLai:
        setState(_batDau);
      case LuaChonTamDung.veManChinh:
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return TuTamDung(
      khiAn: () {
        if (_van.daBatDau && !_van.xong && !_tamDung && !_dangMoHop) unawaited(_moTamDung());
      },
      child: PopScope(
        canPop: !_van.daBatDau || _van.xong,
        onPopInvokedWithResult: (daPop, _) {
          if (!daPop) unawaited(_moTamDung());
        },
        child: Scaffold(
          appBar: AppBar(
            title: Column(
              children: [
                Text('Cấp ${_cap + 1} · ${_c.ten}'),
                Text('${_c.hang} x ${_c.cot} · ${_chuDe.ten}', style: tt.bodySmall),
              ],
            ),
            actions: [
              IconButton(tooltip: 'Tạm dừng', onPressed: _van.daBatDau && !_van.xong ? _moTamDung : null, icon: const Icon(Icons.pause_rounded)),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      OSoLieu(nhan: 'Điểm', giaTri: '${_van.diem}', bieuTuong: Icons.emoji_events_outlined),
                      OSoLieu(nhan: 'Lượt', giaTri: '${_van.luot}', bieuTuong: Icons.touch_app_outlined),
                      OSoLieu(nhan: 'Cặp', giaTri: '${_van.soCapDaKhop}/${_c.soCap}', bieuTuong: Icons.grid_view_rounded),
                      OSoLieu(nhan: 'Giờ', giaTri: dinhDangGiay(_giay), bieuTuong: Icons.timer_outlined),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: LayoutBuilder(builder: (context, k) => _luoi(k.biggest)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Chọn hướng lưới và cỡ thẻ để thẻ lớn nhất có thể trong vùng còn lại (thẻ tỉ lệ 4:5).
  Widget _luoi(Size vung) {
    const khe = 8.0;
    const tiLe = 0.8; // rộng / cao
    ({int hang, int cot, double rong}) thu(int h, int c) {
      final rTheoRong = (vung.width - khe * (c - 1)) / c;
      final rTheoCao = ((vung.height - khe * (h - 1)) / h) * tiLe;
      return (hang: h, cot: c, rong: max(0, min(rTheoRong, rTheoCao)));
    }

    final doc = thu(_c.hang, _c.cot);
    final ngang = thu(_c.cot, _c.hang);
    final b = ngang.rong > doc.rong ? ngang : doc;
    final rong = b.rong;
    final cao = rong / tiLe;
    final thoiLuong = _thoiLuongLat;
    return Center(
      child: SizedBox(
        width: rong * b.cot + khe * (b.cot - 1),
        height: cao * b.hang + khe * (b.hang - 1),
        child: Wrap(
          spacing: khe,
          runSpacing: khe,
          children: [
            for (var i = 0; i < _van.the.length; i++)
              SizedBox(
                key: ValueKey('the-$i'),
                width: rong,
                height: cao,
                child: TheBai(
                  trangThai: _van.the[i].trangThai,
                  chuDe: _chuDe,
                  mat: _van.the[i].mat,
                  nhan: _chuDe.mat[_van.the[i].mat % _chuDe.mat.length].$1,
                  thoiLuongLat: thoiLuong,
                  rungSai: _vuaSai.contains(i),
                  khiCham: () => _cham(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
