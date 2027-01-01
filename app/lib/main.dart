import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'giao_dien/man_phu.dart';

const thongTinGame = ThongTinGame(
  id: 'lat-manh-ghep',
  ten: 'Lật Mảnh Ghép',
  moTa: 'Lật thẻ tìm cặp hình giống nhau qua 7 cấp độ và 4 chủ đề - rèn trí nhớ, sự tập trung và tư duy logic.',
  phienBan: '1.1.2',
  logo: 'assets/logo.png',
  mauNhan: Color(0xFF1F4E8C),
  trangWeb: 'game.tsumind.com/lat-manh-ghep/',
  cachChoi: [
    ('Lật hai thẻ', 'Chạm vào một thẻ để lật, rồi chạm thẻ thứ hai. Mỗi lần lật hai thẻ là một lượt.', Icons.touch_app_rounded),
    ('Tìm cặp giống nhau', 'Hai thẻ giống nhau thì giữ ngửa và được điểm. Khác nhau thì tự úp lại - hãy nhớ vị trí của chúng.', Icons.join_inner_rounded),
    ('Chuỗi và sao', 'Ghép đúng liên tiếp được thưởng thêm điểm. Càng ít lượt càng nhiều sao; có 1 sao là mở cấp kế tiếp.', Icons.star_rounded),
    ('Hai người chơi', 'Thay phiên nhau trên một máy: lật đúng thì được lật tiếp, lật sai thì tới người kia. Ai tìm được nhiều cặp hơn thì thắng.', Icons.people_alt_rounded),
  ],
);

Future<void> main() => chayGame(thongTin: thongTinGame, manDau: (_) => const ManChinh());
