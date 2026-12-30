import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/cap_do.dart';
import 'man_choi.dart';
import 'manh_ghep.dart';
import 'mat_the.dart';
import 'tuy_chon.dart';

/// Màn chính: bức tranh ghép 3x3 tự lật ngửa, menu là ba mảnh cài vào nhau.
class ManChinh extends StatefulWidget {
  const ManChinh({super.key});

  @override
  State<ManChinh> createState() => _ManChinhState();
}

class _ManChinhState extends State<ManChinh> with SingleTickerProviderStateMixin {
  late final _mo = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  bool _daChay = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_daChay) return;
    _daChay = true;
    final giam = DichVuGame.cua(context).caiDat.giamChuyenDong || MediaQuery.of(context).disableAnimations;
    giam ? _mo.value = 1 : _mo.forward();
  }

  @override
  void dispose() {
    _mo.dispose();
    super.dispose();
  }

  Future<void> _sang(Widget man) async {
    DichVuGame.cua(context).phanHoi.cham();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => man));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final kl = dv.kyLuc;
    var cap = TuyChon.cua(dv.noi).capCuoi.clamp(0, dsCapDo.length - 1);
    if (!kl.daMo(cap)) cap = 0;
    final sao = kl.tongSao(dsCapDo.length);
    final mau = MauGhep.cua(context);
    final tt = Theme.of(context).textTheme;

    final dau = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: Text(
                'Lật Mảnh\nGhép',
                textScaler: TextScaler.noScaling,
                style: TextStyle(fontSize: 42, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -1, color: mau.chu),
              ),
            ),
          ),
        ),
        for (final (nhan, bt, ham) in <(String, IconData, VoidCallback)>[
          ('Cách chơi', Icons.help_rounded, () => moHuongDan(context)),
          ('Cài đặt', Icons.settings_rounded, () => _sang(const ManCaiDat())),
          ('Giới thiệu', Icons.info_rounded, () => _sang(const ManGioiThieu())),
        ])
          IconButton(tooltip: nhan, onPressed: ham, icon: Icon(bt), color: mau.chu, constraints: const BoxConstraints(minWidth: 48, minHeight: 48)),
      ],
    );
    final tranh = FittedBox(child: _TranhGhep(tienDo: _mo));
    final nut = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Builder(
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sao > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('Đã có $sao/${dsCapDo.length * 3} sao', style: tt.titleMedium?.copyWith(color: mau.chu, fontWeight: FontWeight.w800)),
              ),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _sang(ManChoi(chiSoCap: cap)),
                  style: FilledButton.styleFrom(
                    backgroundColor: MauGhep.manh[0],
                    foregroundColor: MauGhep.muc,
                    minimumSize: const Size.fromHeight(64),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: MauGhep.muc, width: 2.5)),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 32),
                  label: FittedBox(fit: BoxFit.scaleDown, child: Text(sao > 0 ? 'Chơi tiếp · Cấp ${cap + 1}' : 'Chơi ngay', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 92,
                height: 64,
                child: FilledButton(
                  onPressed: () => _sang(const ManChonCap(haiNguoi: true)),
                  style: FilledButton.styleFrom(
                    backgroundColor: MauGhep.manh[4],
                    foregroundColor: MauGhep.muc,
                    padding: const EdgeInsets.all(6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: MauGhep.muc, width: 2.5)),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(children: [Icon(Icons.people_alt_rounded, size: 28), Text('Hai người', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800))]),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(20) + 62,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (nhan, bt, man)) in <(String, IconData, Widget)>[
                    ('Chọn cấp', Icons.extension_rounded, const ManChonCap()),
                    ('Chủ đề thẻ', Icons.style_rounded, const ManChuDe()),
                    ('Kỷ lục', Icons.emoji_events_rounded, const ManKyLuc()),
                  ].indexed)
                    Expanded(
                      child: NutManh(
                        canh: (0, i == 2 ? 0 : 1, 0, i == 0 ? 0 : -1),
                        num: 20,
                        mau: MauGhep.manh[const [2, 3, 1][i]],
                        vien: const BorderSide(color: MauGhep.muc, width: 2.5),
                        khiCham: () => _sang(man),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(i == 0 ? 6 : 22, 8, 6, 8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(bt, color: MauGhep.muc),
                              const SizedBox(height: 4),
                              FittedBox(fit: BoxFit.scaleDown, child: Text(nhan, maxLines: 1, style: const TextStyle(color: MauGhep.muc, fontWeight: FontWeight.w800, fontSize: 14))),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return NenGhep(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(builder: (context, k) {
            if (k.maxWidth > k.maxHeight) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Row(children: [
                  Expanded(child: Padding(padding: const EdgeInsets.all(16), child: tranh)),
                  const SizedBox(width: 32),
                  Expanded(child: Center(child: SingleChildScrollView(child: Column(children: [dau, const SizedBox(height: 32), nut])))),
                ]),
              );
            }
            return CustomScrollView(slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: Column(children: [
                        dau,
                        Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: SizedBox(width: double.infinity, child: tranh))),
                        nut,
                      ]),
                    ),
                  ),
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }
}

/// Tranh ghép 3x3: từng mảnh lật từ mặt sau sang mặt trước theo [tienDo]. Cỡ gốc nhỏ, `FittedBox` bên ngoài phóng theo chỗ trống.
class _TranhGhep extends StatelessWidget {
  const _TranhGhep({required this.tienDo});
  final Animation<double> tienDo;

  static const _o = 72.0;
  static const _mat = [('dong-vat', 0), ('hinh-khoi', 6), ('trai-cay', 0), ('con-so', 6), ('dong-vat', 7), ('trai-cay', 7), ('trai-cay', 5), ('hinh-khoi', 11), ('dong-vat', 13)];
  static const _mau = [3, 0, 5, 1, 2, 4, 2, 4, 0];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox.square(
          dimension: _o * 3 + 4,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < 9; i++)
                Positioned(
                  left: 2 + (i % 3) * _o,
                  top: 2 + (i ~/ 3) * _o,
                  width: _o,
                  height: _o,
                  child: AnimatedBuilder(
                    animation: tienDo,
                    builder: (context, _) {
                      final t = Interval(i * 0.07, i * 0.07 + 0.42, curve: Curves.easeInOutBack).transform(tienDo.value);
                      final ngua = t > 0.5;
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0015)
                          ..rotateY((1 - t) * pi),
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: ngua ? MauGhep.manh[_mau[i]] : const Color(0xFF2F5FC4),
                            shape: HinhManh(canhTrongLuoi(i ~/ 3, i % 3, 3, 3), num: 17, vien: const BorderSide(color: MauGhep.muc, width: 2)),
                          ),
                          child: ngua ? Padding(padding: const EdgeInsets.all(8), child: VeMatThe(chuDe: chuDeTheoId(_mat[i].$1), chiSo: _mat[i].$2, coNen: false)) : null,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
}

class ManChonCap extends StatefulWidget {
  const ManChonCap({super.key, this.haiNguoi = false});

  /// Chọn cỡ bàn cho hai người: mọi cấp đều mở, không chấm sao.
  final bool haiNguoi;

  @override
  State<ManChonCap> createState() => _ManChonCapState();
}

/// Bảy cấp là bảy mảnh của một bức ghép; mảnh thứ tám cho biết tổng sao.
class _ManChonCapState extends State<ManChonCap> {
  @override
  Widget build(BuildContext context) {
    final kl = DichVuGame.cua(context).kyLuc;
    final mau = MauGhep.cua(context);
    final phong = MediaQuery.textScalerOf(context).scale(16) / 16;
    return NenGhep(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(widget.haiNguoi ? 'Hai người: chọn cỡ bàn' : 'Chọn cấp')),
        body: SafeArea(
          child: LayoutBuilder(builder: (context, k) {
            final soCot = k.maxWidth >= 700 ? 4 : 2;
            final soHang = 8 ~/ soCot;
            final cao = max(84 + 74 * phong, min(230.0, (k.maxHeight - 24) / soHang));
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Column(children: [
                for (var h = 0; h < soHang; h++)
                  SizedBox(
                    height: cao,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (var c = 0; c < soCot; c++) Expanded(child: _manh(h * soCot + c, canhTrongLuoi(h, c, soHang, soCot), kl, mau)),
                    ]),
                  ),
              ]),
            );
          }),
        ),
      ),
    );
  }

  Widget _manh(int i, CanhManh canh, SoKyLuc kl, MauGhep mau) {
    // Chừa phần núm lõm ăn vào thân mảnh.
    final le = EdgeInsets.fromLTRB(canh.$4 < 0 ? 28 : 12, canh.$1 < 0 ? 28 : 10, canh.$2 < 0 ? 28 : 12, canh.$3 < 0 ? 28 : 10);
    Widget khung(List<Widget> con) => Padding(
          padding: le,
          child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisSize: MainAxisSize.min, children: con))),
        );
    TextStyle chu(double co, Color m, [FontWeight d = FontWeight.w800]) => TextStyle(fontSize: co, color: m, fontWeight: d, height: 1.2);
    if (i >= dsCapDo.length) {
      return DecoratedBox(
        decoration: ShapeDecoration(color: mau.the, shape: HinhManh(canh, vien: BorderSide(color: mau.vienTrong, width: 2))),
        child: khung(widget.haiNguoi
            ? [Icon(Icons.people_alt_rounded, size: 34, color: mau.chu), Text('Khớp thì lật tiếp,\nsai thì đổi lượt', textAlign: TextAlign.center, style: chu(15, mau.chu))]
            : [
          const Icon(Icons.star_rounded, size: 34, color: Color(0xFFF5B301)),
          Text('${kl.tongSao(dsCapDo.length)}/${dsCapDo.length * 3} sao', style: chu(17, mau.chu)),
        ]),
      );
    }
    final c = dsCapDo[i];
    final hai = widget.haiNguoi;
    final mo = hai || kl.daMo(i);
    final tot = hai ? null : kl.tot(i);
    final muc = mo ? MauGhep.muc : mau.chu;
    return Semantics(
      button: mo,
      label: 'Cấp ${i + 1}, ${c.ten}, ${c.hang} nhân ${c.cot}${mo ? (hai ? '' : ', ${kl.sao(i)} sao') : ', đang khoá'}',
      excludeSemantics: true,
      onTap: () => _cham(i, mo),
      child: NutManh(
        canh: canh,
        mau: mo ? MauGhep.manh[i % MauGhep.manh.length] : mau.oTrong,
        vien: BorderSide(color: mo ? MauGhep.muc : mau.vienTrong, width: 2),
        khiCham: () => _cham(i, mo),
        child: khung([
          Row(mainAxisSize: MainAxisSize.min, children: [
            if (!mo) Icon(Icons.lock_rounded, color: muc, size: 22),
            Text('${i + 1}', style: chu(34, muc, FontWeight.w900)),
          ]),
          Text(c.ten, style: chu(16, muc)),
          Text('${c.hang} x ${c.cot}${tot == null ? '' : ' · ${tot.diem} điểm'}', style: chu(13, muc, FontWeight.w600)),
          if (mo && !hai)
            Row(mainAxisSize: MainAxisSize.min, children: [
              for (var k = 0; k < 3; k++) Icon(k < kl.sao(i) ? Icons.star_rounded : Icons.star_outline_rounded, size: 22, color: MauGhep.muc),
            ]),
        ]),
      ),
    );
  }

  Future<void> _cham(int i, bool mo) async {
    if (!mo) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Đạt ít nhất 1 sao ở cấp $i để mở cấp ${i + 1}')));
      return;
    }
    DichVuGame.cua(context).phanHoi.cham();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ManChoi(chiSoCap: i, haiNguoi: widget.haiNguoi)));
    if (mounted) setState(() {});
  }
}

class ManChuDe extends StatefulWidget {
  const ManChuDe({super.key});

  @override
  State<ManChuDe> createState() => _ManChuDeState();
}

class _ManChuDeState extends State<ManChuDe> {
  @override
  Widget build(BuildContext context) {
    final tc = TuyChon.cua(DichVuGame.cua(context).noi);
    final ds = [(TuyChon.theoCap, 'Theo cấp (đổi dần khi lên cấp)', null), for (final c in dsChuDe) (c.id, c.ten, c)];
    return NenGhep(
      child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Chủ đề thẻ')),
      body: RadioGroup<String>(
        groupValue: tc.chuDe,
        onChanged: (v) => setState(() => tc.chuDe = v ?? TuyChon.theoCap),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            for (final (id, ten, cd) in ds)
              RadioListTile<String>(
                value: id,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                title: Text(ten),
                subtitle: cd == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(children: [
                          for (var k = 0; k < 5; k++)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: SizedBox(width: 40, height: 40, child: VeMatThe(chuDe: cd, chiSo: k)),
                            ),
                        ]),
                      ),
              ),
          ],
        ),
      ),
      ),
    );
  }
}

class ManKyLuc extends StatefulWidget {
  const ManKyLuc({super.key});

  @override
  State<ManKyLuc> createState() => _ManKyLucState();
}

class _ManKyLucState extends State<ManKyLuc> {
  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final kl = dv.kyLuc;
    final tt = Theme.of(context).textTheme;
    return NenGhep(
      child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Kỷ lục'),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ManCaiDat(khiXoaTienDo: kl.xoaHet)));
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: dsCapDo.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final c = dsCapDo[i];
          final top = kl.top(i);
          return Card(
            child: ExpansionTile(
              shape: const Border(),
              title: Text('Cấp ${i + 1} · ${c.ten}', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: top.isEmpty ? const Text('Chưa chơi') : Text('Tốt nhất ${top.first.diem} điểm · ${dinhDangGiay(top.first.giay)}'),
              trailing: HangSao(sao: kl.sao(i), co: 20),
              children: [
                for (final (k, r) in top.indexed)
                  ListTile(
                    dense: true,
                    leading: CircleAvatar(radius: 14, child: Text('${k + 1}')),
                    title: Text('${r.diem} điểm · ${r.luot} lượt · ${dinhDangGiay(r.giay)}'),
                    subtitle: Text('${r.ngay.day.toString().padLeft(2, '0')}/${r.ngay.month.toString().padLeft(2, '0')}/${r.ngay.year}'),
                    trailing: HangSao(sao: r.sao, co: 16),
                  ),
              ],
            ),
          );
        },
      ),
      ),
    );
  }
}
