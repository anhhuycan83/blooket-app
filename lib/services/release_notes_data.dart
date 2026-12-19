import 'package:flutter/material.dart';
import '../ui/theme/app_theme.dart';

class ReleaseNoteItem {
  final String version;
  final String date;
  final String build;
  final String summary;
  final List<String> features;
  final List<String> fixes;

  const ReleaseNoteItem({
    required this.version,
    required this.date,
    required this.build,
    required this.summary,
    required this.features,
    required this.fixes,
  });
}

class ReleaseNotesData {
  static const String currentVersion = '1.0.25';
  static const int currentBuild = 25;

  static const List<ReleaseNoteItem> history = [
    ReleaseNoteItem(
      version: 'v1.0.25',
      date: '19/12/2026',
      build: 'Build 25',
      summary: 'Thêm bài học Tiếng Hàn mới',
      features: [
        'Thêm Bài 6: 50+ câu giao tiếp hằng ngày (chào hỏi, câu hỏi, điện thoại, mua sắm, đi lại).',
        'Thêm Bài 7: Mua sắm, đi lại và cảm xúc thực tế.',
        'Cập nhật dữ liệu offline cho Tiếng Hàn (Korea).',
      ],
      fixes: [],
    ),
    ReleaseNoteItem(
      version: 'v1.0.24',
      date: '11/12/2026',
      build: 'Build 24',
      summary: 'Bổ sung bài học và tinh gọn danh sách môn',
      features: [
        'Bổ sung bài học tuần 10, 11 và 14 cho Tiếng Anh, Toán và Science lớp 5, bao gồm dữ liệu học offline.',
        'Giữ lại các bài ôn học kỳ 1 hiện có.',
      ],
      fixes: [
        'Ẩn môn Tiếng Hàn trùng ở danh sách Lớp 5; vẫn truy cập qua tab Tiếng Hàn.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.23',
      date: '11/12/2026',
      build: 'Build 23',
      summary: 'Cải thiện trải nghiệm ôn tập',
      features: [
        'Bật hoặc tắt xáo trộn đáp án và lưu lựa chọn trên thiết bị.',
        'Mở rộng thẻ lý thuyết và đặt các nút điều hướng gần cuối màn hình.',
      ],
      fixes: [
        'Bỏ thanh chuyển khối khỏi màn hình danh sách bài học.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.22',
      date: '11/12/2026',
      build: 'Build 22',
      summary: 'Đồng bộ biểu tượng Học Vui',
      features: [
        'Biểu tượng Học Vui thống nhất trên Android, tab trình duyệt và ứng dụng Web được cài đặt.',
      ],
      fixes: [],
    ),
    ReleaseNoteItem(
      version: 'v1.0.21',
      date: '10/12/2026',
      build: 'Build 21',
      summary: 'Học Vui và cải thiện giao diện',
      features: [
        'Ứng dụng có tên mới Học Vui và cập nhật chính sách quyền riêng tư.',
        'Tinh gọn màn hình chính, bỏ tab Lớp 6, Lớp 7 và dòng thông tin phiên bản.',
      ],
      fixes: [
        'Sửa nhãn phiên bản mới trong nhật ký phát hành trên màn hình hẹp.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.20',
      date: '10/12/2026',
      build: 'Build 20',
      summary: 'Giao diện học tập Botanical Mint',
      features: [
        'Làm mới giao diện học tập trên Android và Web.',
        'Bài trắc nghiệm hiển thị kết quả ngay sau khi hoàn thành.',
      ],
      fixes: [
        'Gỡ tính năng tiến độ, cờ và thành tích; dữ liệu cũ trên thiết bị được xóa, cài đặt giọng đọc được giữ lại.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.19',
      date: '09/12/2026',
      build: 'Build 19',
      summary: 'Bổ sung biểu tượng môn học',
      features: [
        'Thêm biểu tượng địa cầu và tai nghe cho các môn học tương ứng.',
      ],
      fixes: [],
    ),
    ReleaseNoteItem(
      version: 'v1.0.18',
      date: '09/12/2026',
      build: 'Build 18',
      summary: 'Sửa tốc độ giọng đọc Android',
      features: [
        'Chuẩn hóa 1.00x là tốc độ bình thường trên Android và giữ nguyên cách hoạt động trên Web.',
      ],
      fixes: [
        'Quy đổi thang tốc độ Android đúng với flutter_tts; chuyển tùy chỉnh cũ sang thang mới một lần và giới hạn ở 2.00x.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.17',
      date: '09/12/2026',
      build: 'Build 17',
      summary: 'Tối ưu edge-to-edge và thanh hệ thống Android',
      features: [
        'Áp dụng edge-to-edge sau khi Flutter Activity khởi tạo để giữ cấu hình thanh hệ thống.',
      ],
      fixes: [
        'Cấu hình AppBar chỉ đặt độ sáng biểu tượng, không gửi màu status/navigation bar qua API Window đã deprecated.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.16',
      date: '09/12/2026',
      build: 'Build 16',
      summary: 'Tương thích Android mới và hỗ trợ edge-to-edge',
      features: [
        'Cập nhật Flutter/Android build tools và bật edge-to-edge bằng API AndroidX hiện hành.',
        'Đóng gói ứng dụng với native library alignment 16 KB cho thiết bị Android mới.',
      ],
      fixes: [
        'Cập nhật Google Fonts tương thích Dart đi kèm Flutter 3.50 cho cả Web và Android.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.15',
      date: '09/12/2026',
      build: 'Build 15',
      summary: 'Gỡ trang CV công khai',
      features: [],
      fixes: [
        'Gỡ trang /cv khỏi website công khai.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.14',
      date: '09/12/2026',
      build: 'Build 14',
      summary: 'Trang hồ sơ nghề nghiệp mới',
      features: [
        'Thêm CV HTML responsive tại /cv; không hiển thị thông tin liên hệ riêng tư và yêu cầu công cụ tìm kiếm không lập chỉ mục.',
      ],
      fixes: [],
    ),
    ReleaseNoteItem(
      version: 'v1.0.13',
      date: '08/12/2026',
      build: 'Build 13',
      summary: 'Cập nhật thư viện Android',
      features: [],
      fixes: [
        'Cập nhật thư viện AndroidX Fragment để xử lý cảnh báo phiên bản cũ trên Google Play.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.12',
      date: '07/12/2026',
      build: 'Build 12',
      summary: 'Tiếng Trung tự nhận diện & Tuỳ chỉnh tốc độ giọng đọc',
      features: [
        'Hỗ trợ thêm tiếng Trung (zh-CN): tự nhận diện chữ Hán và chọn giọng Trung, nâng tổng số ngôn ngữ đọc tự động lên 4 (Việt / Anh / Hàn / Trung).',
        'Thêm mục Cài đặt → Giọng đọc & Tốc độ: thanh trượt 0.50x–2.00x, 4 mức nhanh chọn, nút nghe thử từng ngôn ngữ.',
        'Tốc độ đọc được lưu lại trên thiết bị, áp dụng ngay cho mọi bài học.',
      ],
      fixes: [
        'Đổi tốc độ đọc mặc định từ 0.45x lên 1.00x (tốc độ bình thường) — trước đây đọc quá chậm và thiếu tự nhiên.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.11',
      date: '06/12/2026',
      build: 'Build 11',
      summary: 'Tự nhận diện ngôn ngữ khi đọc (Tiếng Hàn / Tiếng Việt / Tiếng Anh)',
      features: [
        'Tự động nhận diện ngôn ngữ theo nội dung: chữ Hàn (Hangul) dùng giọng ko-KR, tiếng Việt có dấu dùng giọng vi-VN, còn lại dùng en-US.',
        'Tự tìm và chọn đúng voice đã cài trên thiết bị cho từng ngôn ngữ (kể cả khi trình duyệt nạp danh sách voice chậm).',
        'Với thẻ tiếng Hàn, phần phiên âm trong ngoặc được lược bỏ khi đọc để giọng đọc tự nhiên hơn.',
      ],
      fixes: [
        'Khắc phục triệt để tình trạng đọc sai giọng do trước đây toàn bộ nội dung bị ép đọc bằng giọng en-US.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.10',
      date: '27/11/2026',
      build: 'Build 10',
      summary: 'Mở rộng môn học mới: Tiếng Hàn (Korea - Kanata Basic)',
      features: [
        'Tích hợp môn học mới Tiếng Hàn (Korea) với 5 tuần học đầy đủ, 34 thẻ Flashcard và 60 câu hỏi Blooket trắc nghiệm.',
        'Hỗ trợ truy cập linh hoạt: vừa có thẻ môn học trong Lớp 5, vừa có Tab Tiếng Hàn riêng trên thanh điều hướng đầu trang.',
        'Lộ trình bài học chuẩn Kanata: Chào hỏi & Lễ nghi, Giới thiệu bản thân, Số đếm & Mua sắm, Khen ngợi & Cảm xúc, và Đấu trường Blooket Tiếng Hàn 👑.',
        'Đồng bộ toàn bộ ngân hàng câu hỏi Tiếng Hàn vào gói dữ liệu offline và Backend API v1.2.0.',
      ],
      fixes: [],
    ),
    ReleaseNoteItem(
      version: 'v1.0.9',
      date: '27/11/2026',
      build: 'Build 9',
      summary: 'Cải thiện giao diện câu hỏi Blooket & Tối ưu hiển thị đáp án dài',
      features: [
        'Chuyển 4 đáp án Blooket từ lưới 2×2 cố định sang danh sách dọc 1 cột, hỗ trợ tự động xuống dòng khi nội dung dài.',
        'Tối ưu chiều cao động cho từng thẻ đáp án, đảm bảo hiển thị đầy đủ nội dung trên mọi kích thước màn hình thiết bị di động.',
      ],
      fixes: [
        'Khắc phục tình trạng 4 đáp án bị cắt chữ, tràn viền hoặc không đủ chỗ hiển thị trên màn hình nhỏ.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.8',
      date: '27/11/2026',
      build: 'Build 8',
      summary: 'Chuẩn hóa hiển thị phiên bản Backend & Đồng bộ học liệu Offline',
      features: [
        'Chuẩn hóa hiển thị Backend Version v1.1.0 chính xác ở mọi trạng thái mạng (online/offline).',
        'Đồng bộ toàn bộ 52 bài học và 2 môn học mới (Địa Lý và Khoa Học 5 HK1) vào gói dữ liệu offline của app.',
      ],
      fixes: [
        'Khắc phục hiển thị "vOffline" khi ứng dụng nạp dữ liệu từ bộ nhớ đệm cục bộ.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.7',
      date: '26/11/2026',
      build: 'Build 7',
      summary: 'Tối ưu giao diện AppBar Mobile & Tích hợp hiển thị Version Backend độc lập',
      features: [
        'Hiển thị thông tin phiên bản Backend (BE v...) độc lập song song với phiên bản App ở chân trang và màn hình Cài đặt (About).',
        'Tích hợp tính năng kéo xuống làm mới (Pull-to-Refresh) ngay trên danh sách môn học để cập nhật bài học mới từ Backend tức thì.',
      ],
      fixes: [
        'Khắc phục triệt để lỗi hiển thị đè chữ trên thanh tiêu đề AppBar của thiết bị di động: tự động co giãn kích thước, căn chỉnh khoảng cách và ẩn bớt huy hiệu thừa khi màn hình hẹp.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.6',
      date: '22/11/2026',
      build: 'Build 6',
      summary: 'Mở rộng Tab TOEIC & Bộ Game ETS 2026 từ kho thẻ Anki',
      features: [
        'Thêm Tab Khối Luyện Thi TOEIC mới song song với các Khối Lớp phổ thông.',
        'Tích hợp 86 thẻ Anki ETS 2026 chuẩn 750+ vào 3 môn học: ETS 2026 Listening (Part 1-4), ETS 2026 Reading (Part 5-6), và Đấu trường Blooket Master.',
        'Hỗ trợ thanh Tab cuộn ngang mượt mà trên mọi kích thước màn hình thiết bị di động.',
        'Người dùng Android đã cài app tự động cập nhật Tab TOEIC qua Server-Driven UI mà không cần tải lại app.',
      ],
      fixes: [
        'Tối ưu hóa endpoint API backend hỗ trợ mã định danh khối linh hoạt cho các kỳ thi chứng chỉ.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.5',
      date: '22/11/2026',
      build: 'Build 5',
      summary: 'Kiến trúc Server-Driven UI & Hiển thị phiên bản trực quan',
      features: [
        'Server-Driven UI 100%: Toàn bộ màu sắc, nhãn trạng thái, biểu tượng emoji của tuần học được quản lý động từ Backend qua API.',
        'Huy hiệu phiên bản trực quan trên thanh AppBar và chân trang Web, kèm cửa sổ tra cứu Release Notes.',
        'Màn hình Release Notes trực quan, tiện lợi kiểm tra lịch sử nâng cấp và bug fixes.',
      ],
      fixes: [
        'Sửa lỗi cú pháp dấu ngoặc nhọn trong weeks_screen.dart giúp quy trình CI/CD build Web hoàn tất 100%.',
        'Bộ lọc màu HEX an toàn tránh lỗi hiển thị khi Backend trả về mã màu mới.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.4',
      date: '21/11/2026',
      build: 'Build 4',
      summary: 'Đại cập nhật Ôn Thi Cuối Kì 1 (W10) & Google Play Closed Testing',
      features: [
        'Tuần 10: Review Final Test 1 siêu chi tiết với 28 thẻ Flashcard và 40 câu hỏi trắc nghiệm Anh Văn Blooket chuẩn hóa.',
        'Môn Khoa Học & Toán Học bổ sung ngân hàng câu hỏi ôn tập Cuối Kì 1.',
        'Hoàn thiện nội dung cho toàn bộ các tuần W3, W4, W5, W7 từ tài liệu thực tế.',
        'Đóng gói AAB và nộp thành công lên Google Play Store track Closed Testing.',
      ],
      fixes: [
        'Bổ sung chính sách quyền riêng tư đạt chuẩn yêu cầu chính sách trẻ em của Google Play.',
      ],
    ),
    ReleaseNoteItem(
      version: 'v1.0.3',
      date: '21/11/2026',
      build: 'Build 3',
      summary: 'Tự động hóa phát hành qua Firebase App Distribution',
      features: [
        'Tích hợp Fastlane tự động ký số bằng Keystore.',
        'Tự động gửi bản APK cho nhóm kiểm thử blooket-app-tester trên Firebase.',
      ],
      fixes: [],
    ),
    ReleaseNoteItem(
      version: 'v1.0.2',
      date: '20/11/2026',
      build: 'Build 2',
      summary: 'Dynamic In-Game Shuffling & Giao diện chuẩn Wireframe',
      features: [
        'Cơ chế chống học vẹt: Tự động đảo ngẫu nhiên vị trí đáp án đúng mỗi khi câu hỏi xuất hiện.',
        'Thêm màn hình Giới thiệu About & Cài đặt thông số Text-To-Speech bản xứ.',
      ],
      fixes: [],
    ),
    ReleaseNoteItem(
      version: 'v1.0.0',
      date: '20/11/2026',
      build: 'Build 1',
      summary: 'Khởi tạo nền tảng đa nền tảng Flutter & API Server',
      features: [
        'Hệ thống Flutter đa nền tảng cho Web, Android, iOS.',
        'Backend Node.js + TypeScript phục vụ API qua Cloudflare Tunnel Zero Trust.',
        'Web App hoạt động trên container Nginx tại blooket.huypham.io.vn.',
      ],
      fixes: [],
    ),
  ];

  static void showReleaseNotesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 680),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ListView(
              shrinkWrap: true,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.history_edu_rounded, color: AppColors.primary, size: 28),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Nhật Ký Phát Hành',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textMain,
                  ),
                ),
                const Text(
                  'Release Notes & Bug Fixes theo từng phiên bản',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const Divider(height: 24),

                // History List
                ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: history.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final item = history[index];
                      final isLatest = index == 0;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isLatest ? const Color(0xFFFAF5FF) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isLatest ? AppColors.purple : AppColors.border,
                            width: isLatest ? 1.8 : 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Version Tag & Date
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isLatest ? AppColors.purple : AppColors.textMain,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    item.version,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Text(
                                  '(${item.build} • ${item.date})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (isLatest)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDCFCE7),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Mới nhất',
                                      style: TextStyle(
                                        color: Color(0xFF15803D),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.summary,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textMain,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Features
                            if (item.features.isNotEmpty) ...[
                              const Text(
                                '✨ Tính năng & Cải tiến:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4338CA),
                                ),
                              ),
                              const SizedBox(height: 4),
                              ...item.features.map(
                                (f) => Padding(
                                  padding: const EdgeInsets.only(left: 6, bottom: 4),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('• ', style: TextStyle(color: AppColors.primary)),
                                      Expanded(
                                        child: Text(
                                          f,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textMain),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            // Fixes
                            if (item.fixes.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              const Text(
                                '🐛 Sửa lỗi (Bug Fixes):',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB91C1C),
                                ),
                              ),
                              const SizedBox(height: 4),
                              ...item.fixes.map(
                                (fx) => Padding(
                                  padding: const EdgeInsets.only(left: 6, bottom: 4),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('• ', style: TextStyle(color: AppColors.error)),
                                      Expanded(
                                        child: Text(
                                          fx,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textMain),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Đóng', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
