import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/cap_do.dart';
import '../loi/van_choi.dart';
import 'manh_ghep.dart';
import 'mat_the.dart';
import 'the_bai.dart';
import 'tuy_chon.dart';

class ManChoi extends StatefulWidget {
  const ManChoi({super.key, required this.chiSoCap, this.hatGiong, this.haiNguoi = false});
  final int chiSoCap;
  final bool haiNguoi;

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

  /// Lượt ghi kỷ lục của ván này; `null` là chưa ghi.
  Future<bool>? _luotGhi;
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

  /// Thẻ dựng gần nhất: (khoá, widget). Khoá không đổi thì trả lại đúng widget cũ để Flutter bỏ qua, mỗi lượt chạm chỉ dựng lại chỗ thay đổi.
  final _daDung = <int, (Object, Widget)>{};

  Widget _nho(int id, Object khoa, Widget Function() tao) {
    if (_daDung[id] case (final k, final w) when k == khoa) return w;
    final w = tao();
    _daDung[id] = (khoa, w);
    return w;
  }

  /// Báo riêng cho bảng số và lưới thẻ; đồng hồ chỉ báo bảng số. Khung màn (thanh tiêu đề, nền) không dựng lại theo lượt chạm.
  final _nhip = ValueNotifier(0), _nhipGio = ValueNotifier(0);

  /// Đổi trạng thái trong ván: chỉ dựng lại khung màn khi ván vừa bắt đầu hoặc vừa xong (nút Tạm dừng, chặn nút Quay lại).
  void _doi(VoidCallback f) {
    final truoc = (_van.daBatDau, _van.xong);
    f();
    _nhip.value++;
    if (truoc != (_van.daBatDau, _van.xong)) setState(() {});
  }

  /// Số thẻ đã dựng của ván này. Bàn mới dựng rải ra vài khung hình: dựng hết trong một khung thì máy yếu khựng thấy rõ.
  int _soHien = 0;
  static const _moiKhung = 6;

  /// [luot] phân biệt ván: đổi ván giữa chừng thì chuỗi cũ tự dừng.
  void _xepDan(int luot) {
    if (!mounted || luot != _luotXep) return;
    _soHien += _moiKhung;
    _nhip.value++;
    if (_soHien < _van.the.length) WidgetsBinding.instance.addPostFrameCallback((_) => _xepDan(luot));
  }

  int _luotXep = 0;

  void _batDau() {
    _daDung.clear();
    _nhip.value++;
    _dongHo?.cancel();
    _dongHo = null; // để ván sau tạo đồng hồ mới
    _henUp?.cancel();
    final tc = TuyChon.cua(DichVuGame.cua(context).noi);
    if (!widget.haiNguoi) tc.capCuoi = _cap;
    _chuDe = chuDeTheoId(tc.chuDe == TuyChon.theoCap ? _c.chuDe : tc.chuDe);
    napTranh(context, _chuDe);
    _van = VanChoi(_c, hatGiong: widget.hatGiong, haiNguoi: widget.haiNguoi);
    _giay = 0;
    _luotGhi = null;
    _soHien = _moiKhung;
    final luot = ++_luotXep;
    WidgetsBinding.instance.addPostFrameCallback((_) => _xepDan(luot));
    _tamDung = false;
    _vuaSai = const [];
  }

  void _chayDongHo() {
    _dongHo ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (_tamDung || _van.xong || !mounted) return;
      _giay++;
      _nhipGio.value++;
    });
  }

  @override
  void dispose() {
    _dongHo?.cancel();
    _henUp?.cancel();
    _nhip.dispose();
    _nhipGio.dispose();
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
    var sk = SuKien.boQua;
    _doi(() {
      sk = _van.cham(i);
      if (sk != SuKien.boQua) _vuaSai = sk == SuKien.khongKhop ? _van.choUp : const [];
    });
    if (sk == SuKien.boQua) return;
    _chayDongHo();
    switch (sk) {
      case SuKien.latMot:
        dv.phanHoi.cham();
      case SuKien.khop:
        dv.phanHoi.dung(_van.chuoi);
      case SuKien.khongKhop:
        dv.phanHoi.sai();
        _henUp = Timer(Duration(milliseconds: _c.choMs), () {
          if (!mounted) return;
          _doi(() {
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

  KetQuaLuot get _ketQua => KetQuaLuot(diem: _van.diem, sao: _van.sao, giay: _giay, luot: _van.luot, ngay: DateTime.now());

  /// Ghi kỷ lục của ván vừa xong, mỗi ván đúng một lần.
  Future<bool> _ghiKyLuc() => _luotGhi ??= DichVuGame.cua(context).kyLuc.ghi(_cap, _ketQua);

  /// Màn khoá cập nhật sắp hiện: ván đã xong mà chưa ghi thì ghi ngay. Ván dở không có kết quả để ghi.
  Future<void> _ghiTruocKhoa() async {
    if (_van.xong && !widget.haiNguoi) await _ghiKyLuc();
  }

  Future<void> _ketThuc() async {
    // Để thẻ cuối lật xong trước khi hiện kết quả.
    await Future<void>.delayed(_thoiLuongLat + const Duration(milliseconds: 250));
    if (!mounted) return;
    if (widget.haiNguoi) {
      _dangMoHop = true;
      final [a, b] = _van.capCuaNguoi;
      final chon = await moKetQua(
        context,
        tieuDe: switch (_van.nguoiThang) { final n? => 'Người ${n + 1} thắng!', null => 'Hoà nhau!' },
        sao: null,
        soLieu: [('Người 1', '$a cặp'), ('Người 2', '$b cặp'), ('Thời gian', dinhDangGiay(_giay))],
      );
      _dangMoHop = false;
      if (!mounted) return;
      chon == LuaChonKetQua.veManChinh ? Navigator.of(context).pop() : setState(_batDau);
      return;
    }
    final kq = _ketQua;
    final moi = await _ghiKyLuc();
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
    return GiuVan(
      ban: _van.daBatDau,
      ghi: _ghiTruocKhoa,
      child: TuTamDung(
        khiAn: () {
          if (_van.daBatDau && !_van.xong && !_tamDung && !_dangMoHop) unawaited(_moTamDung());
        },
        child: PopScope(
          canPop: !_van.daBatDau || _van.xong,
          onPopInvokedWithResult: (daPop, _) {
            if (!daPop) unawaited(_moTamDung());
          },
          child: NenGhep(
            nhuom: mauLung(_chuDe.id),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Text(widget.haiNguoi ? 'Hai người · ${_c.hang} x ${_c.cot}' : 'Cấp ${_cap + 1} · ${_c.ten}'),
                actions: [
                  IconButton(tooltip: 'Tạm dừng', onPressed: _van.daBatDau && !_van.xong ? _moTamDung : null, icon: const Icon(Icons.pause_rounded)),
                ],
              ),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: Column(children: [
                    // Chữ quá lớn ở đây làm thẻ 6x6 nhỏ dưới 48 dp.
                    RepaintBoundary(
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.3,
                        child: ListenableBuilder(listenable: Listenable.merge([_nhip, _nhipGio]), builder: (context, _) => widget.haiNguoi ? _bangHaiNguoi() : _thongTin()),
                      ),
                    ),
                    const SizedBox(height: 10),
                    RepaintBoundary(child: ListenableBuilder(listenable: _nhip, builder: (_, _) => ThanhManh(tong: _c.soCap, xong: _van.soCapDaKhop))),
                    const SizedBox(height: 12),
                    Expanded(child: LayoutBuilder(builder: (context, k) => ListenableBuilder(listenable: _nhip, builder: (_, _) => _luoi(k.biggest)))),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Sao còn giữ được (tính cả số lượt tối thiểu để ghép nốt), số lượt còn lại cho mức sao đó, điểm và giờ.
  Widget _thongTin() {
    final mau = MauGhep.cua(context);
    final canThem = _c.soCap - _van.soCapDaKhop;
    final sao = _c.saoTheoLuot(_van.luot + canThem);
    final con = switch (sao) { 3 => _c.luot3Sao - _van.luot, 2 => _c.luot2Sao - _van.luot, _ => null };
    final chu = TextStyle(color: mau.chu, fontWeight: FontWeight.w700, fontSize: 14, fontFeatures: const [FontFeature.tabularFigures()]);
    return DecoratedBox(
      decoration: BoxDecoration(color: mau.the, borderRadius: BorderRadius.circular(16), border: Border.all(color: mau.vachNen, width: 2)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(children: [
          Expanded(
            flex: 5,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              HangSao(sao: sao, co: 24),
              Text(con == null ? 'Lượt ${_van.luot}' : 'Còn $con lượt cho $sao sao', style: chu),
            ]),
          ),
          Expanded(flex: 3, child: _so('Điểm', '${_van.diem}', chu)),
          Expanded(flex: 3, child: _so('Giờ', dinhDangGiay(_giay), chu)),
        ]),
      ),
    );
  }

  /// Bảng hai người: ô của người đang tới lượt sáng màu của người đó và có chữ "Đến lượt".
  Widget _bangHaiNguoi() {
    final mau = MauGhep.cua(context);
    return Row(children: [
      for (var n = 0; n < 2; n++) ...[
        if (n == 1) const SizedBox(width: 10),
        Expanded(
          child: Builder(builder: (context) {
            final luot = _van.nguoi == n && !_van.xong;
            final chu = luot ? MauGhep.muc : mau.chu;
            return Semantics(
              liveRegion: luot,
              label: 'Người ${n + 1}: ${_van.capCuaNguoi[n]} cặp${luot ? ', đến lượt' : ''}',
              excludeSemantics: true,
              child: AnimatedContainer(
                duration: DichVuGame.cua(context).caiDat.thoiLuong(const Duration(milliseconds: 220), heThongGiam: MediaQuery.of(context).disableAnimations),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: luot ? MauGhep.manh[n == 0 ? 0 : 2] : mau.the,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: luot ? MauGhep.muc : mau.vachNen, width: luot ? 3 : 2),
                ),
                child: Row(children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Người ${n + 1}', style: TextStyle(color: chu, fontSize: 16, fontWeight: FontWeight.w800, height: 1.2)),
                        Text(luot ? 'Đến lượt' : 'Chờ', style: TextStyle(color: chu, fontSize: 13, fontWeight: FontWeight.w600, height: 1.2)),
                      ]),
                    ),
                  ),
                  Text('${_van.capCuaNguoi[n]}', style: TextStyle(color: chu, fontSize: 28, height: 1.1, fontWeight: FontWeight.w900, fontFeatures: const [FontFeature.tabularFigures()])),
                ]),
              ),
            );
          }),
        ),
      ],
    ]);
  }

  Widget _so(String nhan, String so, TextStyle chu) => Semantics(
        label: '$nhan $so',
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(children: [Text(so, style: chu.copyWith(fontSize: 22, fontWeight: FontWeight.w900, height: 1.1)), Text(nhan, style: chu)]),
        ),
      );

  Widget _veThe(int i, Duration thoiLuong) {
    final the = _van.the[i], trangThai = the.trangThai, mat = the.mat, rungSai = _vuaSai.contains(i);
    return _nho(
      i,
      (trangThai, _chuDe, mat, thoiLuong, rungSai),
      () => TheBai(
        trangThai: trangThai,
        chuDe: _chuDe,
        mat: mat,
        nhan: _chuDe.mat[mat % _chuDe.mat.length].$1,
        thoiLuongLat: thoiLuong,
        rungSai: rungSai,
        khiCham: () => _cham(i),
      ),
    );
  }

  /// Chọn hướng lưới và cỡ thẻ để thẻ phủ kín vùng còn lại; tỉ lệ rộng/cao của thẻ co giãn từ 0,68 tới 1.
  Widget _luoi(Size vung) {
    const khe = 8.0;
    ({int hang, int cot, double rong, double cao}) thu(int h, int c) {
      var rong = max(0.0, (vung.width - khe * (c - 1)) / c);
      var cao = max(0.0, (vung.height - khe * (h - 1)) / h);
      rong = min(rong, cao);
      cao = min(cao, rong / 0.68);
      return (hang: h, cot: c, rong: rong, cao: cao);
    }

    final doc = thu(_c.hang, _c.cot);
    final ngang = thu(_c.cot, _c.hang);
    final b = ngang.rong * ngang.cao > doc.rong * doc.cao ? ngang : doc;
    // Trừ một phần rất nhỏ để sai số cộng dồn không đẩy thẻ cuối xuống hàng dưới.
    final rong = max(0.0, b.rong - 0.01), cao = b.cao;
    final thoiLuong = _thoiLuongLat;
    return Center(
      child: SizedBox(
        width: b.rong * b.cot + khe * (b.cot - 1),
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
                child: i < _soHien ? _veThe(i, thoiLuong) : null,
              ),
          ],
        ),
      ),
    );
  }
}
