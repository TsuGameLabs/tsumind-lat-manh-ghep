/// Cấp độ của Lật Mảnh Ghép - giữ đúng 7 cấp của bản web (`web/src/game.js` LEVEL_FLOW), thêm ngưỡng sao.
library;

class CapDo {
  const CapDo({
    required this.ten,
    required this.hang,
    required this.cot,
    required this.chuDe,
    required this.latMs,
    required this.choMs,
    required this.diemMoiCap,
    required this.phatMoiLan,
  });

  final String ten;

  /// Kích thước theo chiều dọc màn hình (hàng ≥ cột); giao diện tự xoay khi màn ngang.
  final int hang;
  final int cot;
  final String chuDe;

  /// Thời lượng hoạt ảnh lật (ms).
  final int latMs;

  /// Thời gian hai thẻ sai còn ngửa trước khi tự úp lại (ms).
  final int choMs;
  final int diemMoiCap;
  final int phatMoiLan;

  int get soThe => hang * cot;
  int get soCap => soThe ~/ 2;

  /// Số lượt (mỗi lượt = lật 2 thẻ) để đạt 3 sao / 2 sao. Lượt tối thiểu khi nhớ hoàn hảo xấp xỉ 1,5 lần số cặp.
  int get luot3Sao => (soCap * 1.5).ceil();
  int get luot2Sao => (soCap * 2.2).ceil();

  int saoTheoLuot(int luot) => luot <= luot3Sao ? 3 : (luot <= luot2Sao ? 2 : 1);
}

const dsCapDo = <CapDo>[
  CapDo(ten: 'Làm quen', hang: 3, cot: 2, chuDe: 'thien-nhien', latMs: 360, choMs: 1050, diemMoiCap: 10, phatMoiLan: 0),
  CapDo(ten: 'Ghi nhớ', hang: 4, cot: 2, chuDe: 'thien-nhien', latMs: 340, choMs: 1000, diemMoiCap: 12, phatMoiLan: 0),
  CapDo(ten: 'Tập trung', hang: 4, cot: 3, chuDe: 'thien-nhien', latMs: 320, choMs: 940, diemMoiCap: 14, phatMoiLan: 1),
  CapDo(ten: 'Nhanh mắt', hang: 4, cot: 4, chuDe: 'con-so', latMs: 300, choMs: 880, diemMoiCap: 16, phatMoiLan: 1),
  CapDo(ten: 'Bứt tốc', hang: 5, cot: 4, chuDe: 'thien-nhien', latMs: 270, choMs: 820, diemMoiCap: 18, phatMoiLan: 2),
  CapDo(ten: 'Cao thủ', hang: 6, cot: 4, chuDe: 'hinh-khoi', latMs: 250, choMs: 760, diemMoiCap: 20, phatMoiLan: 2),
  CapDo(ten: 'Siêu trí nhớ', hang: 6, cot: 6, chuDe: 'thien-nhien', latMs: 230, choMs: 700, diemMoiCap: 24, phatMoiLan: 3),
];
