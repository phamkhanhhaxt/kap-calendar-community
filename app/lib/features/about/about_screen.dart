import 'package:flutter/material.dart';

/// Màn hình "Giới thiệu / Lịch pháp" — giải thích ngắn gọn, dễ hiểu về các
/// khái niệm thiên văn - lịch pháp đứng sau âm lịch Việt Nam mà app này
/// dùng để tính toán. Nội dung được rút gọn từ tài liệu nghiên cứu gốc
/// của dự án (docs/lich-am-nghien-cuu.md) cho phù hợp đọc trên di động.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _sections = <_AboutSection>[
    _AboutSection(
      icon: Icons.brightness_2_outlined,
      title: 'Ngày Sóc là gì?',
      paragraphs: [
        'Sóc là thời điểm Mặt Trời, Mặt Trăng và Trái Đất thẳng hàng — lúc '
            'đó Mặt Trăng gần như không phản chiếu ánh sáng nên ta gọi là '
            '"trăng non". Ngày dương lịch chứa thời điểm Sóc chính là mùng '
            '1 âm lịch.',
        'Khoảng cách giữa hai lần trăng non liên tiếp (chu kỳ synodic) dài '
            'trung bình 29,53059 ngày. Đây là con số app dùng để tính lịch — '
            'khác với chu kỳ sidereal (~27,32 ngày, thời gian Mặt Trăng đi '
            'hết một vòng quanh Trái Đất so với các vì sao).',
        'Vì sao hai con số này khác nhau? Trong lúc Mặt Trăng quay quanh '
            'Trái Đất thì Trái Đất cũng đang di chuyển quanh Mặt Trời, nên '
            'Mặt Trăng phải "đuổi theo" thêm một chút mới lặp lại đúng vị '
            'trí thẳng hàng với Mặt Trời. Âm lịch cần biết đúng lúc trăng '
            'non xuất hiện nên phải dùng chu kỳ synodic, không phải '
            'sidereal.',
        'Vì quỹ đạo Mặt Trăng là hình elip (tốc độ di chuyển không đều), '
            'khoảng cách giữa hai điểm Sóc thực tế dao động 29,27–29,83 '
            'ngày. Do đó tháng đủ (30 ngày) và tháng thiếu (29 ngày) xen kẽ '
            'không theo quy luật cố định nào — phải tính riêng cho từng '
            'tháng bằng thiên văn học.',
      ],
    ),
    _AboutSection(
      icon: Icons.event_repeat_outlined,
      title: 'Tháng nhuận & trung khí',
      paragraphs: [
        'Một năm mặt trời có 24 tiết khí, chia đều theo vị trí Mặt Trời '
            'trên hoàng đạo (cứ 15° một tiết khí). Trong đó 12 điểm chẵn '
            'gọi là trung khí (Vũ Thủy, Xuân Phân, Cốc Vũ, Hạ Chí, Đại '
            'Thử...), cách nhau trung bình 30,44 ngày.',
        'Vì trung khí (30,44 ngày) dài hơn một tháng âm lịch (29,53 ngày), '
            'nên sau một thời gian sẽ có một tháng âm lịch "lọt lưới" — '
            'không chứa trung khí nào cả. Tháng đó được chọn làm tháng '
            'nhuận, mang tên tháng liền trước kèm chữ "nhuận".',
        'Quy tắc đầy đủ (theo thuật toán Hồ Ngọc Đức) gồm 5 điều: mùng 1 '
            'luôn là ngày Sóc; năm thường có 12 tháng, năm nhuận có 13 '
            'tháng; ngày Đông Chí luôn nằm trong tháng 11; tháng không có '
            'trung khí là tháng nhuận (nếu năm đó có 2 tháng như vậy, chỉ '
            'tháng đầu tiên sau Đông Chí được tính là nhuận); và mọi phép '
            'tính đều theo kinh tuyến pháp định của từng nước (Việt Nam: '
            '105°Đ).',
      ],
    ),
    _AboutSection(
      icon: Icons.anchor_outlined,
      title: 'Vì sao lấy Đông Chí làm mốc?',
      paragraphs: [
        'Đông Chí là ngày Mặt Trời ở kinh độ 270° trên hoàng đạo — ngày '
            'ngắn nhất trong năm ở Bắc bán cầu. Đây là một trong bốn điểm '
            'chí/phân (Xuân Phân 0°, Hạ Chí 90°, Thu Phân 180°, Đông Chí '
            '270°) nhưng là điểm duy nhất mà người xưa có thể xác định '
            'chính xác gần như tuyệt đối chỉ bằng quan sát bóng nắng, nên '
            'được chọn làm mốc neo để tránh sai số cộng dồn qua nhiều năm.',
        'App quy ước tháng chứa Đông Chí luôn là tháng 11 âm lịch, rồi đếm '
            'tiến và lùi để đánh số các tháng còn lại trong năm. Cách làm '
            'này cũng khớp với lịch cổ thời nhà Chu, vốn coi tháng Tý '
            '(tháng 11) là tháng mở đầu năm.',
      ],
    ),
    _AboutSection(
      icon: Icons.schedule_outlined,
      title: 'Lịch sử múi giờ Việt Nam',
      paragraphs: [
        'Vì âm lịch phụ thuộc vào đúng thời khắc trăng non xuất hiện theo '
            'giờ địa phương, múi giờ chính thức của một quốc gia ảnh hưởng '
            'trực tiếp đến việc tính ngày Sóc, tháng đủ/thiếu và tháng '
            'nhuận. Múi giờ Việt Nam đã thay đổi nhiều lần: UTC+7 trước '
            '1943, UTC+8 thời Pháp/Nhật, rồi tách hai miền dùng hai múi '
            'giờ khác nhau (Bắc: UTC+8 giai đoạn 1945–1967; Nam: UTC+7 rồi '
            'UTC+8 giai đoạn 1955–1975).',
        'Ngày 8/8/1967, miền Bắc ban hành quyết định đổi về UTC+7 kể từ '
            '1/1/1968 để lịch khớp với giờ thực tế trên đất nước. Vì miền '
            'Nam khi đó vẫn dùng múi giờ khác, hai miền đã đón giao thừa '
            'Tết Mậu Thân 1968 lệch nhau gần một ngày — một chi tiết lịch '
            'sử thú vị, được cho là một phần nguyên nhân khiến cuộc Tổng '
            'tiến công Tết Mậu Thân không diễn ra đồng loạt như dự tính.',
        'Từ 13/6/1975 đến nay, cả nước thống nhất dùng UTC+7. Đây cũng là '
            'múi giờ app dùng làm mặc định khi tính lịch cho các mốc thời '
            'gian gần đây.',
      ],
    ),
    _AboutSection(
      icon: Icons.public_outlined,
      title: 'Vì sao âm lịch Việt Nam và Trung Quốc đôi khi khác nhau?',
      paragraphs: [
        'Việt Nam tính lịch theo kinh tuyến 105°Đ (múi giờ UTC+7), trong '
            'khi Trung Quốc tính theo kinh tuyến 120°Đ (giờ Bắc Kinh, '
            'UTC+8) — chênh nhau 1 giờ. Bình thường sự chênh lệch này '
            'không ảnh hưởng gì, nhưng nếu thời điểm Sóc hoặc trung khí '
            'rơi đúng vào khoảng sát nửa đêm, ngày mùng 1 tính theo hai '
            'múi giờ có thể lệch nhau 1 ngày.',
        'Một khi mùng 1 của một tháng bị lệch, phép xác định tháng nhuận '
            'phía sau cũng có thể lệch theo, khiến lịch âm hai nước khác '
            'nhau hẳn 1 tháng trong cả năm đó. Đây chính là điều đã xảy ra '
            'vào các năm 1985 và 2007. Vì vậy app này tính theo kinh tuyến '
            '105°Đ để bảo đảm khớp với lịch chính thức của Việt Nam, thay '
            'vì lấy theo lịch Trung Quốc.',
      ],
    ),
    _AboutSection(
      icon: Icons.wb_sunny_outlined,
      title: 'Giờ Mặt Trời thực & giờ Tý, Ngọ chính xác',
      paragraphs: [
        'Giờ đồng hồ chúng ta dùng hằng ngày là giờ hành chính thống nhất '
            'theo múi giờ (UTC+7), không hoàn toàn trùng với "giờ Mặt Trời '
            'thực" tại từng nơi — thời điểm Mặt Trời thực sự lên đến điểm '
            'cao nhất trên bầu trời (chính Ngọ). Độ lệch này đến từ hai '
            'nguồn: kinh độ của địa điểm khác kinh tuyến chuẩn 105°, và '
            '"phương trình thời gian" (Equation of Time) — dao động '
            'khoảng −14 đến +16 phút trong năm do quỹ đạo Trái Đất là '
            'hình elip và trục Trái Đất nghiêng.',
        'Tính đúng giờ chính Tý, chính Ngọ theo từng vị trí cụ thể đòi hỏi '
            'thuật toán thiên văn khá phức tạp (theo Jean Meeus), với mục '
            'tiêu sai số dưới 1 giây.',
        'Đây là TÍNH NĂNG NÂNG CAO chưa có trong phiên bản hiện tại của '
            'app. Bản v1 này mới dừng ở việc hiển thị lịch âm dương, tiết '
            'khí và Can Chi theo giờ hành chính chung. Tính năng hiệu '
            'chỉnh theo giờ Mặt Trời thực dự kiến sẽ được bổ sung ở phiên '
            'bản sau.',
      ],
    ),
    _AboutSection(
      icon: Icons.warning_amber_rounded,
      title: 'Thái Tuế trong app này — khác với cách tính truyền thống',
      paragraphs: [
        'Thái Tuế theo đúng sách vở/lịch vạn niên phổ thông chỉ có ở cấp '
            'NĂM (Chi năm hiện tại xung với Chi năm sinh). App này mở rộng '
            'thêm Thái Tuế THÁNG/NGÀY/GIỜ, dùng lại cùng công thức tứ hành '
            'xung — đây là mở rộng riêng của app theo yêu cầu người dùng, '
            'không phải khái niệm có tên gọi/công thức chuẩn truyền thống '
            'ở các cấp đó.',
        'Ngoài mức "phạm nặng" (tứ hành xung), app còn có mức "phạm nhẹ" '
            'riêng cho cấp năm: Chi năm sinh trùng Chi của năm ngay trước '
            'năm hiện tại. Đây là quy tắc tùy chỉnh theo yêu cầu người '
            'dùng, chưa được đối chiếu với 1 nguồn tử vi truyền thống cụ '
            'thể nào — không nên coi là tra cứu đã kiểm chứng.',
        'Mặc định, năm Thái Tuế đổi đúng vào Mùng 1 Tết — khớp cách tính '
            'phổ biến của đa số lịch vạn niên. Mục Cài đặt có thêm 1 tùy '
            'chọn (tắt theo mặc định) đổi năm Thái Tuế sớm hơn, từ tháng '
            '11 âm lịch năm trước — đây là tùy chỉnh riêng theo yêu cầu '
            'người dùng, không phải cách làm phổ biến.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Giới thiệu & Lịch pháp')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.error.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: theme.colorScheme.error, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Lưu ý: các nội dung liên quan tử vi, phong thủy trong app '
                      '(Thái Tuế, Cung Phi Bát Trạch, Nạp Âm...) chỉ mang tính '
                      'tham khảo dân gian, thể hiện góc nhìn cá nhân của người '
                      'phát triển — không phải kết luận đã được khoa học kiểm '
                      'chứng. Mong bạn xem đây là một góc nhìn để tham khảo, và '
                      'tự cân nhắc khi áp dụng vào quyết định của mình; người '
                      'phát triển không chịu trách nhiệm với mọi hệ quả phát sinh.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Text(
              'App tính âm lịch dựa trên vị trí thiên văn thực của Mặt '
              'Trời và Mặt Trăng, theo đúng quy tắc lịch pháp Việt Nam. '
              'Dưới đây là phần giải thích ngắn gọn về cách tính này, dành '
              'cho ai tò mò muốn hiểu vì sao ngày mùng 1, tháng nhuận hay '
              'ngày lễ Tết lại rơi vào đúng những ngày đó.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final section in _sections)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  leading: Icon(section.icon, color: theme.colorScheme.primary),
                  title: Text(
                    section.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final paragraph in section.paragraphs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          paragraph,
                          style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _AboutSection {
  const _AboutSection({
    required this.icon,
    required this.title,
    required this.paragraphs,
  });

  final IconData icon;
  final String title;
  final List<String> paragraphs;
}
