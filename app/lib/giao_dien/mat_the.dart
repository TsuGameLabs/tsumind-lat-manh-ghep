import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Chủ đề mặt thẻ, mỗi chủ đề đủ 18 mặt khác nhau (cấp lớn nhất 6x6 = 18 cặp). Chủ đề đầu là bộ tranh tự vẽ
/// theo lối khắc gỗ (nguồn SVG: `brand/hinh/`); con số và hình khối vẽ bằng Flutter trên cùng kiểu giấy, khung mực.
class ChuDeThe {
  const ChuDeThe({required this.id, required this.ten, required this.mat, required this.mauNen});

  final String id;
  final String ten;

  /// (nhãn đọc màn hình, cách vẽ).
  final List<(String, MatThe)> mat;
  final List<Color> mauNen;
}

sealed class MatThe {
  const MatThe();
}

class MatSo extends MatThe {
  const MatSo(this.so);
  final int so;
}

/// Tranh trong `assets/`, tự có nền giấy và khung.
class MatTranh extends MatThe {
  const MatTranh(this.tep);
  final String tep;
  ImageProvider get anh => AssetImage('assets/thien-nhien/$tep.webp');
}

class MatHinh extends MatThe {
  const MatHinh(this.hinh, this.mau, [this.kieu = KieuHinh.dac]);
  final HinhKhoi hinh;
  final Color mau;
  final KieuHinh kieu;
}

/// Cùng một hình thì khác kiểu tô, để người mù màu vẫn phân biệt được.
enum KieuHinh { dac, rong, cham }

/// Giấy và mực của bộ tranh khắc gỗ.
const giay = Color(0xFFF7EBD3);
const mucIn = Color(0xFF2B211C);

/// Màu in trầm cho nền thẻ số: số màu giấy trên các nền này đạt từ 4,5:1.
const _mauKhac = [Color(0xFF9C3B2A), Color(0xFF20636A), Color(0xFF4B6B2C), Color(0xFF8A5A12), Color(0xFF5B3F73), Color(0xFF34507F), Color(0xFF7A3B52)];

const _tenKieu = {KieuHinh.dac: '', KieuHinh.rong: ' rỗng', KieuHinh.cham: ' có chấm'};

enum HinhKhoi { tron, vuong, tamGiac, ngoiSao, thoi, lucGiac, tim, chuThap }

const _mauSac = [
  Color(0xFFE53935), Color(0xFF1E88E5), Color(0xFF43A047), Color(0xFFFB8C00), Color(0xFF8E24AA), Color(0xFF00ACC1), //
  Color(0xFFD81B60), Color(0xFF6D4C41), Color(0xFF3949AB), Color(0xFF7CB342), Color(0xFFF4511E), Color(0xFF00897B),
  Color(0xFF5E35B1), Color(0xFFC0CA33), Color(0xFF039BE5), Color(0xFF546E7A), Color(0xFFFFB300), Color(0xFF26A69A),
];

const _thienNhien = [
  ('Trâu', 'trau'),
  ('Hoa sen', 'sen'),
  ('Cá chép', 'ca-chep'),
  ('Công', 'cong'),
  ('Rùa', 'rua'),
  ('Hoa mai', 'hoa-mai'),
  ('Voi', 'voi'),
  ('Ếch', 'ech'),
  ('Bướm', 'buom'),
  ('Hổ', 'ho'),
  ('Tre', 'tre'),
  ('Gà trống', 'ga'),
  ('Sếu', 'seu'),
  ('Cua đồng', 'cua'),
  ('Chuồn chuồn', 'chuon-chuon'),
  ('Tê tê', 'te-te'),
  ('Thốt nốt', 'thot-not'),
  ('Chà vá', 'cha-va'),
];

const _tenMau = [
  'đỏ', 'xanh dương', 'xanh lá', 'cam', 'tím', 'xanh ngọc', 'hồng', 'nâu', 'chàm', //
  'xanh nõn chuối', 'đỏ cam', 'xanh rêu', 'tím đậm', 'vàng chanh', 'xanh trời', 'xám xanh', 'vàng', 'lục lam',
];

const _tenHinh = {
  HinhKhoi.tron: 'Hình tròn', HinhKhoi.vuong: 'Hình vuông', HinhKhoi.tamGiac: 'Tam giác', HinhKhoi.ngoiSao: 'Ngôi sao', //
  HinhKhoi.thoi: 'Hình thoi', HinhKhoi.lucGiac: 'Lục giác', HinhKhoi.tim: 'Trái tim', HinhKhoi.chuThap: 'Chữ thập',
};

final dsChuDe = <ChuDeThe>[
  ChuDeThe(
    id: 'thien-nhien',
    ten: 'Thiên nhiên Việt Nam',
    mat: [for (final (ten, tep) in _thienNhien) (ten, MatTranh(tep))],
    mauNen: const [giay],
  ),
  ChuDeThe(
    id: 'con-so',
    ten: 'Con số',
    mat: [for (var i = 1; i <= 18; i++) ('Số $i', MatSo(i))],
    mauNen: _mauKhac,
  ),
  ChuDeThe(
    id: 'hinh-khoi',
    ten: 'Hình khối',
    mat: [
      // 8 hình x màu, chọn 18 tổ hợp dễ phân biệt (không lặp màu trong cùng hình).
      for (var i = 0; i < 18; i++)
        (
          '${_tenHinh[HinhKhoi.values[i % 8]]} ${_tenMau[(i * 5) % 18]}${_tenKieu[KieuHinh.values[i ~/ 8]]}',
          MatHinh(HinhKhoi.values[i % 8], _mauSac[(i * 5) % 18], KieuHinh.values[i ~/ 8]),
        ),
    ],
    mauNen: const [Color(0xFFEFDDB8)],
  ),
];

/// Màu mặt lưng thẻ và màu nhuộm nền theo chủ đề.
Color mauLung(String id) => switch (id) {
      'thien-nhien' => const Color(0xFF1F5E58),
      'con-so' => const Color(0xFF2F4F86),
      _ => const Color(0xFF6B3A55),
    };

/// Id lạ (chủ đề của bản cũ đã bỏ) về chủ đề đầu.
ChuDeThe chuDeTheoId(String id) => dsChuDe.firstWhere((c) => c.id == id, orElse: () => dsChuDe.first);

/// Nạp trước tranh của chủ đề để thẻ lật lên là thấy hình ngay.
void napTranh(BuildContext context, ChuDeThe chuDe) {
  for (final (_, mat) in chuDe.mat) {
    if (mat is MatTranh) precacheImage(mat.anh, context);
  }
}

/// Bo góc chung của mặt ngửa và mặt lưng theo cạnh ngắn của thẻ.
double boThe(Size s) => min(s.width, s.height) * 0.11;

/// Vẽ mặt ngửa của thẻ. Thẻ cao hơn rộng đủ nhiều thì có thêm tên hình ở dưới.
class VeMatThe extends StatelessWidget {
  const VeMatThe({super.key, required this.chuDe, required this.chiSo});

  final ChuDeThe chuDe;
  final int chiSo;

  @override
  Widget build(BuildContext context) {
    final (ten, mat) = chuDe.mat[chiSo % chuDe.mat.length];
    final nen = chuDe.mauNen[chiSo % chuDe.mauNen.length];
    return LayoutBuilder(builder: (context, c) {
      final co = min(c.maxWidth, c.maxHeight), du = c.maxHeight - co;
      final coTen = mat is MatTranh && du >= 22 && co >= 84;
      final hinh = SizedBox(
        width: mat is MatTranh ? co : c.maxWidth,
        height: mat is MatTranh ? co : c.maxHeight,
        child: switch (mat) {
          MatTranh() => Image(image: mat.anh, filterQuality: FilterQuality.medium, gaplessPlayback: true, excludeFromSemantics: true),
          MatSo(:final so) => CustomPaint(
              painter: _VeKhung(nen),
              child: Center(
                child: Text(
                  '$so',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: co * 0.5,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: giay,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    shadows: [Shadow(color: mucIn, offset: Offset(co * 0.018, co * 0.022))],
                  ),
                ),
              ),
            ),
          MatHinh(:final hinh, :final mau, :final kieu) => CustomPaint(
              painter: _VeKhung(nen),
              child: Center(child: CustomPaint(size: Size.square(co * 0.56), painter: _VeHinh(hinh, mau, kieu))),
            ),
        },
      );
      return DecoratedBox(
        decoration: BoxDecoration(color: giay, borderRadius: BorderRadius.circular(boThe(c.biggest))),
        child: !coTen
            ? Center(child: hinh)
            : Column(children: [
                hinh,
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(co * 0.06, 0, co * 0.06, co * 0.03),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(ten, textScaler: TextScaler.noScaling, style: const TextStyle(color: mucIn, fontSize: 15, height: 1.1, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
              ]),
      );
    });
  }
}

/// Khung mực bo góc trên giấy, cùng kích thước với khung trong tranh.
class _VeKhung extends CustomPainter {
  const _VeKhung(this.nen);
  final Color nen;

  @override
  void paint(Canvas canvas, Size s) {
    final co = min(s.width, s.height), r = RRect.fromRectAndRadius((Offset.zero & s).deflate(co * 0.06), Radius.circular(co * 0.065));
    canvas
      ..drawRRect(r, Paint()..color = nen)
      ..save()
      ..clipRRect(r);
    // Vệt dao khắc thưa, cố định theo màu nền.
    final n = Random(nen.toARGB32());
    final vet = Paint()
      ..color = giay.withValues(alpha: 0.24)
      ..strokeWidth = co * 0.008
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 26; i++) {
      final a = Offset(n.nextDouble() * s.width, n.nextDouble() * s.height);
      canvas.drawLine(a, a + Offset(co * (0.03 + 0.07 * n.nextDouble()), 0), vet);
    }
    canvas
      ..restore()
      ..drawRRect(
        r,
        Paint()
          ..color = mucIn
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(1.2, co * 0.02),
      );
  }

  @override
  bool shouldRepaint(_VeKhung cu) => cu.nen != nen;
}

class _VeHinh extends CustomPainter {
  _VeHinh(this.hinh, this.mau, this.kieu);
  final HinhKhoi hinh;
  final Color mau;
  final KieuHinh kieu;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = mau..isAntiAlias = true;
    final w = s.width, h = s.height, c = Offset(w / 2, h / 2), r = w / 2;
    final net = Paint()
      ..color = mucIn
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = max(1, w * 0.045);
    Path da(int n, double r0, {double xoay = -pi / 2, double? rTrong}) {
      final path = Path();
      final k = rTrong == null ? n : n * 2;
      for (var i = 0; i < k; i++) {
        final rr = rTrong == null ? r0 : (i.isEven ? r0 : rTrong);
        final g = xoay + i * 2 * pi / k;
        final o = c + Offset(cos(g) * rr, sin(g) * rr);
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      return path..close();
    }

    void ve(Path d) {
      if (kieu != KieuHinh.rong) {
        canvas.drawPath(d, p);
        canvas.drawPath(d, net);
        if (kieu == KieuHinh.cham) canvas.drawCircle(c + Offset(0, hinh == HinhKhoi.tamGiac ? r * 0.16 : 0), r * 0.2, Paint()..color = Colors.white);
        return;
      }
      // Rỗng: nét nằm trong hình để không to hơn bản đặc.
      canvas
        ..save()
        ..clipPath(d)
        ..drawPath(
          d,
          Paint()
            ..color = mau
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * (hinh == HinhKhoi.chuThap || hinh == HinhKhoi.ngoiSao ? 0.3 : 0.5),
        )
        ..restore()
        ..drawPath(d, net);
    }

    switch (hinh) {
      case HinhKhoi.tron:
        ve(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
      case HinhKhoi.vuong:
        ve(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCircle(center: c, radius: r * 0.88), Radius.circular(r * 0.18))));
      case HinhKhoi.tamGiac:
        ve(da(3, r).shift(Offset(0, r * 0.12)));
      case HinhKhoi.ngoiSao:
        ve(da(5, r, rTrong: r * 0.45));
      case HinhKhoi.thoi:
        ve(da(4, r));
      case HinhKhoi.lucGiac:
        ve(da(6, r, xoay: 0));
      case HinhKhoi.tim:
        final path = Path()
          ..moveTo(w / 2, h * 0.92)
          ..cubicTo(-w * 0.15, h * 0.45, w * 0.2, -h * 0.1, w / 2, h * 0.25)
          ..cubicTo(w * 0.8, -h * 0.1, w * 1.15, h * 0.45, w / 2, h * 0.92)
          ..close();
        ve(path);
      case HinhKhoi.chuThap:
        final t = w * 0.32;
        Path thanh(double rong, double cao) =>
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: rong, height: cao), Radius.circular(t * 0.25)));
        ve(Path.combine(PathOperation.union, thanh(w, t), thanh(t, h)));
    }
  }

  @override
  bool shouldRepaint(_VeHinh old) => old.hinh != hinh || old.mau != mau || old.kieu != kieu;
}
