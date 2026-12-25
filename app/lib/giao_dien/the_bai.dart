import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../loi/van_choi.dart';
import 'mat_the.dart';

/// Một thẻ: hoạt ảnh lật quanh trục dọc có phối cảnh, mặt sau mang hoa văn thương hiệu, thẻ đã khớp mờ nhẹ + dấu tích.
class TheBai extends StatefulWidget {
  const TheBai({
    super.key,
    required this.trangThai,
    required this.chuDe,
    required this.mat,
    required this.thoiLuongLat,
    required this.khiCham,
    required this.nhan,
    this.rungSai = false,
  });

  final TrangThaiThe trangThai;
  final ChuDeThe chuDe;
  final int mat;
  final Duration thoiLuongLat;
  final VoidCallback khiCham;

  /// Nhãn đọc màn hình của mặt (vd. "Mèo").
  final String nhan;

  /// Lắc nhẹ khi vừa lật sai.
  final bool rungSai;

  @override
  State<TheBai> createState() => _TheBaiState();
}

class _TheBaiState extends State<TheBai> with TickerProviderStateMixin {
  late final AnimationController _lat = AnimationController(vsync: this, duration: widget.thoiLuongLat, value: widget.trangThai == TrangThaiThe.up ? 0 : 1);
  late final AnimationController _lac = AnimationController(vsync: this, duration: const Duration(milliseconds: 360));

  @override
  void didUpdateWidget(TheBai old) {
    super.didUpdateWidget(old);
    _lat.duration = widget.thoiLuongLat;
    final ngua = widget.trangThai != TrangThaiThe.up;
    if (ngua && _lat.value < 1 && _lat.status != AnimationStatus.forward) {
      _lat.forward();
    } else if (!ngua && _lat.value > 0 && _lat.status != AnimationStatus.reverse) {
      _lat.reverse();
    }
    if (widget.rungSai && !old.rungSai && widget.thoiLuongLat > Duration.zero) _lac.forward(from: 0);
  }

  @override
  void dispose() {
    _lat.dispose();
    _lac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme;
    final daKhop = widget.trangThai == TrangThaiThe.daKhop;
    final ngua = widget.trangThai != TrangThaiThe.up;
    return Semantics(
      button: !ngua,
      label: ngua ? '${widget.nhan}${daKhop ? ', đã ghép' : ''}' : 'Thẻ úp',
      onTap: ngua ? null : widget.khiCham,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: ngua ? null : (_) => widget.khiCham(),
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: Listenable.merge([_lat, _lac]),
              builder: (context, _) {
                final t = Curves.easeInOut.transform(_lat.value);
                final goc = t * pi;
                final hienMat = goc > pi / 2;
                final lech = sin(_lac.value * pi * 4) * 6 * (1 - _lac.value);
                return Transform.translate(
                  offset: Offset(lech, 0),
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateY(goc),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 250),
                      opacity: daKhop ? 0.55 : 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: mau.shadow.withValues(alpha: 0.12), blurRadius: 6, offset: const Offset(0, 2))],
                        ),
                        child: hienMat
                            ? Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.rotationY(pi),
                                child: Stack(fit: StackFit.expand, children: [
                                  VeMatThe(chuDe: widget.chuDe, chiSo: widget.mat),
                                  if (daKhop)
                                    Align(
                                      alignment: Alignment.topRight,
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(Icons.check_circle_rounded, size: 18, color: Colors.green.shade700),
                                      ),
                                    ),
                                ]),
                              )
                            : _MatSau(mau: mau.primary),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MatSau extends StatelessWidget {
  const _MatSau({required this.mau});
  final Color mau;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: CustomPaint(painter: _HoaVan(mau), child: const SizedBox.expand()),
    );
  }
}

class _HoaVan extends CustomPainter {
  _HoaVan(this.mau);
  final Color mau;

  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [mau, Color.lerp(mau, Colors.black, 0.35)!],
        ).createShader(r),
    );
    // Hoa văn mảnh ghép: lưới chấm tròn nhạt + một mảnh ghép ở giữa.
    final cham = Paint()..color = Colors.white.withValues(alpha: 0.10);
    final b = min(s.width, s.height) / 5;
    for (var y = b / 2; y < s.height; y += b) {
      for (var x = b / 2; x < s.width; x += b) {
        canvas.drawCircle(Offset(x, y), b * 0.12, cham);
      }
    }
    final m = min(s.width, s.height) * 0.34;
    final c = s.center(Offset.zero);
    final vien = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(2, m * 0.09)
      ..strokeJoin = StrokeJoin.round;
    final o = Rect.fromCenter(center: c, width: m, height: m);
    final path = Path()
      ..moveTo(o.left, o.top)
      ..lineTo(o.center.dx - m * 0.14, o.top)
      ..arcToPoint(Offset(o.center.dx + m * 0.14, o.top), radius: Radius.circular(m * 0.15), clockwise: false)
      ..lineTo(o.right, o.top)
      ..lineTo(o.right, o.center.dy - m * 0.14)
      ..arcToPoint(Offset(o.right, o.center.dy + m * 0.14), radius: Radius.circular(m * 0.15))
      ..lineTo(o.right, o.bottom)
      ..lineTo(o.left, o.bottom)
      ..close();
    canvas.drawPath(path, vien);
  }

  @override
  bool shouldRepaint(_HoaVan old) => old.mau != mau;
}
