import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Bảng màu riêng của Lật Mảnh Ghép: bàn ghép hình nhiều màu, chữ trên mảnh màu luôn là mực chàm đậm (>= 5:1).
class MauGhep {
  const MauGhep._({required this.nen, required this.vachNen, required this.chu, required this.the, required this.oTrong, required this.vienTrong});
  final Color nen, vachNen, chu, the, oTrong, vienTrong;

  static const muc = Color(0xFF14264F);
  static const manh = [
    Color(0xFFFFC23D), // vàng
    Color(0xFFFF8A7A), // san hô
    Color(0xFF4CC7B5), // ngọc
    Color(0xFF8FB0FF), // lam
    Color(0xFFC3A6F7), // tím
    Color(0xFF93D36B), // lá
  ];

  static const _sang = MauGhep._(
    nen: Color(0xFFE4EBFC),
    vachNen: Color(0xFFCDD9F7),
    chu: muc,
    the: Color(0xFFF9FBFF),
    oTrong: Color(0xFFD5DFF7),
    vienTrong: Color(0xFF6B7FB3),
  );
  static const _toi = MauGhep._(
    nen: Color(0xFF0E1730),
    vachNen: Color(0xFF1A2850),
    chu: Color(0xFFEAF0FF),
    the: Color(0xFF172345),
    oTrong: Color(0xFF172345),
    vienTrong: Color(0xFF7E92C8),
  );

  static MauGhep cua(BuildContext context) => Theme.of(context).brightness == Brightness.light ? _sang : _toi;
}

/// Nối thêm vào [d] một cạnh từ a tới b; [dau] 1 = núm lồi ra bên trái hướng đi, -1 = lõm vào, 0 = phẳng.
void _canh(Path d, Offset a, Offset b, int dau, double num) {
  if (dau == 0) {
    d.lineTo(b.dx, b.dy);
    return;
  }
  final dai = (b - a).distance;
  final u = (b - a) / dai; // dọc cạnh
  final n = Offset(u.dy, -u.dx) * dau.toDouble(); // ra ngoài (đi theo chiều kim đồng hồ)
  Offset p(double doc, double ra) => a + u * (dai / 2 + doc * num) + n * (ra * num);
  void cong(Offset x, Offset y, Offset z) => d.cubicTo(x.dx, x.dy, y.dx, y.dy, z.dx, z.dy);
  final v = p(-0.26, 0);
  d.lineTo(v.dx, v.dy);
  cong(p(-0.14, 0.16), p(-0.56, 0.26), p(-0.5, 0.62));
  cong(p(-0.44, 1.04), p(0.44, 1.04), p(0.5, 0.62));
  cong(p(0.56, 0.26), p(0.14, 0.16), p(0.26, 0));
  d.lineTo(b.dx, b.dy);
}

/// Bốn cạnh của một mảnh: trên, phải, dưới, trái.
typedef CanhManh = (int, int, int, int);

/// Hình mảnh ghép, thân đúng bằng khung; núm lồi vẽ tràn ra ngoài khung để cài vào mảnh bên cạnh.
class HinhManh extends ShapeBorder {
  const HinhManh(this.canh, {this.num = 22, this.vien = BorderSide.none});
  final CanhManh canh;
  final double num;
  final BorderSide vien;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final (tren, phai, duoi, trai) = canh;
    final d = Path()..moveTo(rect.left, rect.top);
    _canh(d, rect.topLeft, rect.topRight, tren, num);
    _canh(d, rect.topRight, rect.bottomRight, phai, num);
    _canh(d, rect.bottomRight, rect.bottomLeft, duoi, num);
    _canh(d, rect.bottomLeft, rect.topLeft, trai, num);
    return d..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (vien.style != BorderStyle.none) canvas.drawPath(getOuterPath(rect), vien.toPaint()..strokeJoin = StrokeJoin.round);
  }

  @override
  ShapeBorder scale(double t) => HinhManh(canh, num: num * t, vien: vien.scale(t));

  @override
  bool operator ==(Object other) => other is HinhManh && other.canh == canh && other.num == num && other.vien == vien;

  @override
  int get hashCode => Object.hash(canh, num, vien);
}

/// Cạnh của mảnh (h, c) trong lưới soHang x soCot sao cho mọi mảnh cài khít nhau, viền ngoài phẳng.
CanhManh canhTrongLuoi(int h, int c, int soHang, int soCot) {
  int phai(int h, int c) => c >= soCot - 1 ? 0 : ((h + c).isEven ? 1 : -1);
  int duoi(int h, int c) => h >= soHang - 1 ? 0 : ((h + c).isEven ? -1 : 1);
  return (h == 0 ? 0 : -duoi(h - 1, c), phai(h, c), duoi(h, c), c == 0 ? 0 : -phai(h, c - 1));
}

class _VanNen extends CustomPainter {
  _VanNen(this.nen, this.vach);
  final Color nen, vach;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = nen);
    const o = 104.0;
    final d = Path();
    for (var h = 0; h * o < s.height + 20; h++) {
      for (var c = 0; c * o < s.width + 30; c++) {
        final x = c * o - 30, y = h * o - 20;
        d.moveTo(x, y);
        _canh(d, Offset(x, y), Offset(x + o, y), (h + c).isEven ? 1 : -1, 24);
        d.moveTo(x, y);
        _canh(d, Offset(x, y), Offset(x, y + o), (h + c).isEven ? -1 : 1, 24);
      }
    }
    canvas.drawPath(
      d,
      Paint()
        ..color = vach
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_VanNen cu) => cu.nen != nen || cu.vach != vach;
}

/// Nền vân mảnh ghép + màu biểu tượng thanh trạng thái. [nhuom] pha nhẹ màu chủ đề thẻ vào nền.
class NenGhep extends StatelessWidget {
  const NenGhep({super.key, required this.child, this.nhuom});
  final Widget child;
  final Color? nhuom;

  static Color _pha(BuildContext context, Color c, Color? nhuom) =>
      nhuom == null ? c : Color.lerp(c, nhuom, Theme.of(context).brightness == Brightness.light ? 0.28 : 0.10)!;

  /// Màu nền đã pha [nhuom].
  static Color mauNen(BuildContext context, Color? nhuom) => _pha(context, MauGhep.cua(context).nen, nhuom);

  @override
  Widget build(BuildContext context) {
    final m = MauGhep.cua(context);
    final sang = Theme.of(context).brightness == Brightness.light;
    Color pha(Color c) => _pha(context, c, nhuom);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (sang ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light).copyWith(statusBarColor: Colors.transparent),
      child: Stack(
        fit: StackFit.expand,
        children: [RepaintBoundary(child: CustomPaint(painter: _VanNen(pha(m.nen), pha(m.vachNen)))), child],
      ),
    );
  }
}

/// Mảnh ghép bấm được, chữ màu mực.
class NutManh extends StatelessWidget {
  const NutManh({super.key, required this.canh, required this.mau, required this.khiCham, required this.child, this.num = 22, this.vien = BorderSide.none});
  final CanhManh canh;
  final Color mau;
  final VoidCallback khiCham;
  final Widget child;
  final double num;
  final BorderSide vien;

  @override
  Widget build(BuildContext context) => Material(
        color: mau,
        shape: HinhManh(canh, num: num, vien: vien),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: khiCham, child: child),
      );
}

/// Thanh tiến độ: mỗi cặp đã tìm là một mảnh cài thêm vào dãy.
class ThanhManh extends StatelessWidget {
  const ThanhManh({super.key, required this.tong, required this.xong});
  final int tong, xong;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Đã ghép $xong trên $tong cặp',
        child: SizedBox(height: 26, width: double.infinity, child: CustomPaint(painter: _VeThanh(tong, xong, MauGhep.cua(context)))),
      );
}

class _VeThanh extends CustomPainter {
  _VeThanh(this.tong, this.xong, this.mau);
  final int tong, xong;
  final MauGhep mau;

  @override
  void paint(Canvas canvas, Size s) {
    final rong = min(s.width / tong, 56.0), trai = (s.width - rong * tong) / 2;
    final num = min(rong * 0.42, 11.0);
    for (var i = 0; i < tong; i++) {
      final hinh = HinhManh((0, i == tong - 1 ? 0 : 1, 0, i == 0 ? 0 : -1), num: num).getOuterPath(Rect.fromLTWH(trai + i * rong, 0, rong, s.height));
      canvas.drawPath(hinh, Paint()..color = i < xong ? MauGhep.manh[i % MauGhep.manh.length] : mau.oTrong);
      canvas.drawPath(
        hinh,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = i < xong ? MauGhep.muc : mau.vienTrong,
      );
    }
  }

  @override
  bool shouldRepaint(_VeThanh cu) => cu.xong != xong || cu.tong != tong || cu.mau != mau;
}
