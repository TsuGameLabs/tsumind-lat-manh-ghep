import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../loi/van_choi.dart';
import 'manh_ghep.dart';
import 'mat_the.dart';

/// Một thẻ: nhấc lên rồi lật quanh trục dọc có phối cảnh và nảy nhẹ khi chạm bàn; mặt lưng là hoa văn trống đồng ôm
/// mảnh ghép; khớp thì nảy lên, tung lá và cánh hoa rơi theo trọng lực rồi mờ nhẹ + dấu tích.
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
  late final AnimationController _hoa = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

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
    if (widget.trangThai == TrangThaiThe.daKhop && old.trangThai != TrangThaiThe.daKhop && widget.thoiLuongLat > Duration.zero) _hoa.forward(from: 0);
  }

  @override
  void dispose() {
    _lat.dispose();
    _lac.dispose();
    _hoa.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme;
    final nen = NenGhep.mauNen(context, mauLung(widget.chuDe.id));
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
            child: LayoutBuilder(builder: (context, c) {
              final bo = BorderRadius.circular(boThe(c.biggest));
              // Hai mặt dựng một lần cho mỗi trạng thái; hoạt ảnh chỉ đổi phép biến hình quanh chúng, không dựng lại chữ và tranh.
              final lung = RepaintBoundary(child: ClipRRect(borderRadius: bo, child: MatLung(mau: mauLung(widget.chuDe.id))));
              final mat = Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(pi),
                child: RepaintBoundary(
                  child: Stack(fit: StackFit.expand, children: [
                    VeMatThe(chuDe: widget.chuDe, chiSo: widget.mat),
                    if (daKhop)
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: DecoratedBox(
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: Icon(Icons.check_circle_rounded, size: 20, color: Colors.green.shade800),
                          ),
                        ),
                      ),
                  ]),
                ),
              );
              return AnimatedBuilder(
                animation: Listenable.merge([_lat, _lac, _hoa]),
                builder: (context, _) {
                  // Lật lên: qua đích một chút rồi về (nảy); úp xuống: êm, không nảy.
                  final t = (_lat.status == AnimationStatus.reverse ? Curves.easeInOut : const Cubic(0.35, 0.1, 0.3, 1.28)).transform(_lat.value);
                  final goc = t * pi;
                  final nhac = sin(_lat.value * pi); // 0 ở bàn, 1 khi thẻ dựng đứng
                  final lech = sin(_lac.value * pi * 4) * 6 * (1 - _lac.value);
                  final k = _hoa.isAnimating ? _hoa.value : 1.0;
                  final nay = daKhop && k < 0.4 ? sin(k / 0.4 * pi) * 0.12 : 0.0;
                  // Nửa sau của hoạt ảnh khớp: thẻ thu nhỏ và mờ vào nền. Phủ màu nền lên thay vì giảm độ đục: cùng hình, không tốn lớp vẽ phụ.
                  final lui = daKhop ? ((k - 0.5) / 0.3).clamp(0.0, 1.0) : 0.0;
                  final co = (1 + 0.05 * nhac + nay) * (1 - 0.1 * Curves.easeOutBack.transform(lui));
                  return CustomPaint(
                    foregroundPainter: k < 1 ? _VeHoa(k, widget.mat) : null,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.translationValues(lech, -4 * nhac, 0)
                        ..setEntry(3, 2, 0.0012)
                        ..rotateY(goc)
                        ..scaleByDouble(co, co, 1, 1),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: bo,
                          boxShadow: [BoxShadow(color: mau.shadow.withValues(alpha: 0.26 * (1 - 0.34 * lui)), blurRadius: 4 + 10 * nhac, offset: Offset(0, 2 + 6 * nhac))],
                        ),
                        child: DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: BoxDecoration(borderRadius: bo, color: lui > 0 ? nen.withValues(alpha: 0.34 * lui) : null),
                          child: goc > pi / 2 ? mat : lung,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Lá và cánh hoa bung ra từ giữa thẻ, bay theo đường ném có trọng lực và sức cản gió, vừa bay vừa xoay.
class _VeHoa extends CustomPainter {
  const _VeHoa(this.t, this.hat);
  final double t;
  final int hat;

  static const _mau = [Color(0xFFF2B33D), Color(0xFFE2806F), Color(0xFF5F9A4A), Color(0xFFF6D9E0), Color(0xFF2F8C84)];

  @override
  void paint(Canvas canvas, Size s) {
    final n = Random(hat), w = min(s.width, s.height), giay = t * 0.9;
    for (var i = 0; i < 14; i++) {
      final huong = -pi / 2 + (n.nextDouble() - 0.5) * 2.6, toc = w * (2.2 + 2.2 * n.nextDouble());
      final can = (1 - exp(-3 * giay)) / 3; // quãng đường khi vận tốc giảm dần vì gió cản
      final o = s.center(Offset.zero) + Offset(cos(huong), sin(huong)) * (toc * can) + Offset(0, w * 1.5 * giay * giay);
      final dai = w * (0.07 + 0.05 * n.nextDouble()), xoay = n.nextDouble() * 2 * pi + giay * (n.nextDouble() - 0.5) * 16;
      canvas
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(xoay)
        ..scale(1, 0.55 + 0.45 * cos(giay * 9 + i)) // cánh lật nghiêng khi rơi
        ..drawPath(
          Path()
            ..moveTo(-dai, 0)
            ..quadraticBezierTo(0, -dai * 0.8, dai, 0)
            ..quadraticBezierTo(0, dai * 0.8, -dai, 0),
          Paint()..color = _mau[i % _mau.length].withValues(alpha: t < 0.6 ? 1 : (1 - t) / 0.4),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_VeHoa cu) => cu.t != t;
}

/// Mặt lưng vẽ sẵn thành một ảnh dùng chung cho mọi thẻ cùng cỡ: hoa văn có hơn năm mươi nét, vẽ lại cho cả bàn ở mỗi khung hình thì nặng.
class MatLung extends StatelessWidget {
  const MatLung({super.key, required this.mau});
  final Color mau;

  static (Color, int, int)? _khoa;
  static ui.Image? _anh;

  static ui.Image _ve(Color mau, int rong, int cao) {
    final khoa = (mau, rong, cao);
    if (_khoa == khoa) return _anh!;
    final ghi = ui.PictureRecorder();
    VeMatLung(mau).paint(Canvas(ghi), Size(rong.toDouble(), cao.toDouble()));
    final tranh = ghi.endRecording();
    _khoa = khoa;
    // Ảnh cũ do bộ dọn rác thu: thẻ của màn đang đóng còn có thể dùng nó.
    _anh = tranh.toImageSync(rong, cao);
    tranh.dispose();
    return _anh!;
  }

  @override
  Widget build(BuildContext context) {
    // Gấp rưỡi điểm ảnh thật để nét không nhoè khi thẻ nằm lệch nửa điểm ảnh hoặc đang nhấc lên.
    final tiLe = MediaQuery.devicePixelRatioOf(context) * 1.5;
    return LayoutBuilder(builder: (context, c) {
      final rong = (c.maxWidth * tiLe).ceil(), cao = (c.maxHeight * tiLe).ceil();
      if (rong <= 0 || cao <= 0) return const SizedBox();
      return CustomPaint(painter: _VeAnh(_ve(mau, rong, cao)), child: const SizedBox.expand());
    });
  }
}

class _VeAnh extends CustomPainter {
  const _VeAnh(this.anh);
  final ui.Image anh;

  @override
  void paint(Canvas canvas, Size s) =>
      canvas.drawImageRect(anh, Rect.fromLTWH(0, 0, anh.width.toDouble(), anh.height.toDouble()), Offset.zero & s, Paint()..filterQuality = FilterQuality.medium);

  @override
  bool shouldRepaint(_VeAnh cu) => cu.anh != anh;
}

/// Mặt lưng: viền giấy, nền màu in, vành trống đồng quanh mảnh ghép.
class VeMatLung extends CustomPainter {
  const VeMatLung(this.mau);
  final Color mau;

  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s, w = min(s.width, s.height), tam = s.center(Offset.zero);
    final khung = RRect.fromRectAndRadius(r.deflate(w * 0.055), Radius.circular(w * 0.065));
    final sang = Color.lerp(mau, giay, 0.55)!, vang = const Color(0xFFE9B949);
    Paint net(Color c, double day) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(0.8, w * day);
    canvas
      ..drawRect(r, Paint()..color = giay)
      ..drawRRect(khung, Paint()..shader = RadialGradient(radius: 0.8, colors: [Color.lerp(mau, Colors.white, 0.1)!, Color.lerp(mau, Colors.black, 0.22)!]).createShader(r))
      ..save()
      ..clipRRect(khung);
    // Góc thẻ: gợn sóng nước đồng tâm.
    for (final g in [khung.outerRect.topLeft, khung.outerRect.topRight, khung.outerRect.bottomLeft, khung.outerRect.bottomRight]) {
      for (var i = 1; i <= 3; i++) {
        canvas.drawCircle(g, w * 0.075 * i, net(sang.withValues(alpha: 0.55), 0.011));
      }
    }
    canvas.drawCircle(tam, w * 0.385, Paint()..color = Color.lerp(mau, Colors.black, 0.2)!);
    canvas.drawCircle(tam, w * 0.385, net(vang, 0.014));
    canvas.drawCircle(tam, w * 0.3, net(sang, 0.01));
    // Vành răng cưa giữa hai vòng tròn.
    final rang = Path();
    for (var i = 0; i < 24; i++) {
      final a = i * pi / 12, b = a + pi / 24, d = a + pi / 12;
      rang
        ..moveTo(tam.dx + cos(a) * w * 0.315, tam.dy + sin(a) * w * 0.315)
        ..lineTo(tam.dx + cos(b) * w * 0.365, tam.dy + sin(b) * w * 0.365)
        ..lineTo(tam.dx + cos(d) * w * 0.315, tam.dy + sin(d) * w * 0.315)
        ..close();
    }
    canvas.drawPath(rang, Paint()..color = vang);
    // Tia sáng quanh mảnh ghép.
    for (var i = 0; i < 14; i++) {
      final a = i * pi / 7;
      canvas.drawLine(tam + Offset(cos(a), sin(a)) * w * 0.23, tam + Offset(cos(a), sin(a)) * w * 0.275, net(sang, 0.016)..strokeCap = StrokeCap.round);
    }
    final m = w * 0.25;
    final manh = HinhManh(const (1, 1, -1, -1), num: m * 0.34).getOuterPath(Rect.fromCenter(center: tam + Offset(-m * 0.1, m * 0.1), width: m, height: m));
    canvas
      ..drawPath(manh.shift(Offset(w * 0.012, w * 0.016)), Paint()..color = mucIn.withValues(alpha: 0.55))
      ..drawPath(manh, Paint()..color = giay)
      ..restore()
      ..drawRRect(khung, net(mucIn, 0.02));
  }

  @override
  bool shouldRepaint(VeMatLung cu) => cu.mau != mau;
}
