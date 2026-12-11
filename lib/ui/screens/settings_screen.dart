import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/data_service.dart';
import '../../services/release_notes_data.dart';
import '../../services/storage_service.dart';
import '../../services/tts_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _speechRate = TtsService.defaultRate;
  bool? _shuffleAnswers;

  Future<void> _loadShuffleAnswers() async {
    try {
      final value = await StorageService().getShuffleAnswers();
      if (mounted) setState(() => _shuffleAnswers = value);
    } catch (_) {
      if (!mounted) return;
      setState(() => _shuffleAnswers = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể đọc cài đặt xáo trộn đáp án.')),
      );
    }
  }

  Future<void> _setShuffleAnswers(bool value) async {
    setState(() => _shuffleAnswers = null);
    try {
      await StorageService().setShuffleAnswers(value);
      if (mounted) setState(() => _shuffleAnswers = value);
    } catch (error) {
      if (!mounted) return;
      final restored = error is ShufflePreferenceSaveException
          ? error.restoredValue
          : !value;
      setState(() => _shuffleAnswers = restored);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(restored == null
            ? 'Không thể lưu hoặc đọc lại cài đặt. Hãy mở lại Cài đặt để thử lại.'
            : 'Không thể lưu cài đặt xáo trộn đáp án.')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSpeechRate();
    _loadShuffleAnswers();
  }

  Future<void> _loadSpeechRate() async {
    final rate = await StorageService().getSpeechRate();
    if (!mounted) return;
    setState(() => _speechRate = rate);
  }

  Future<void> _openPrivacyPolicy() async {
    const url = 'https://blooket.huypham.io.vn/privacy.html';
    try {
      if (await launchUrl(Uri.parse(url))) return;
    } catch (_) {
      // Show the same actionable message for platform errors and failure.
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Không thể mở chính sách riêng tư'),
        content: const SelectableText(
          'Không thể mở trình duyệt. Vui lòng truy cập địa chỉ sau:\n$url',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.school_rounded, color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text(
              'Về Ứng Dụng',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            )),
          ],
        ),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'Học Vui',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
            ),
            const Center(
              child: Text(
                'Nền tảng ôn tập với thẻ học và câu hỏi trắc nghiệm',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            ),
            const Divider(height: 28),
            _buildInfoRow(Icons.person_rounded, 'Tác giả', 'Huy Pham'),
            const SizedBox(height: 10),
            _buildInfoRow(
              Icons.verified_rounded,
              'App (Frontend)',
              'v${ReleaseNotesData.currentVersion} (Build ${ReleaseNotesData.currentBuild})',
            ),
            const SizedBox(height: 10),
            _buildInfoRow(
              Icons.cloud_done_rounded,
              'Data (Backend)',
              'v${DataService().backendVersion}',
            ),
            const SizedBox(height: 10),
            _buildInfoRow(Icons.devices_rounded, 'Nền tảng', 'Web, Android'),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Ứng dụng hỗ trợ học sinh ôn tập các môn Tiếng Anh, Toán và Khoa học thông qua cơ chế thẻ bài và câu hỏi trắc nghiệm tương tác sinh động.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.4),
              ),
            ),
          ],
        )),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  static Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textMain),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Future<void> _showVoiceSpeedDialog() async {
    double temp = _speechRate;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          Future<void> apply(double value) async {
            setDialogState(() => temp = value);
            await TtsService().setSpeechRate(value);
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.speed_rounded, color: AppColors.primary),
                SizedBox(width: 8),
                Expanded(child: Text('Tốc độ giọng đọc', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
            content: SingleChildScrollView(
              child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${TtsService.describeRate(temp)} — ${temp.toStringAsFixed(2)}x',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      fontSize: 15,
                    ),
                  ),
                  Slider(
                    value: temp,
                    min: TtsService.minRate,
                    max: TtsService.maxRate,
                    divisions: 30,
                    label: '${temp.toStringAsFixed(2)}x',
                    activeColor: AppColors.primary,
                    onChanged: (v) => apply(v),
                  ),
                  const Text(
                    '1.00x = tốc độ bình thường',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [0.75, 1.0, 1.25, 1.5].map((r) {
                      final selected = (temp - r).abs() < 0.01;
                      return ChoiceChip(
                        label: Text('${r.toStringAsFixed(2)}x'),
                        selected: selected,
                        onSelected: (_) => apply(r),
                      );
                    }).toList(),
                  ),
                  const Divider(height: 24),
                  const Text(
                    'NGHE THỬ',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => TtsService().speakSample('vi-VN'),
                        child: const Text('🇻🇳 Việt'),
                      ),
                      OutlinedButton(
                        onPressed: () => TtsService().speakSample('en-US'),
                        child: const Text('🇬🇧 Anh'),
                      ),
                      OutlinedButton(
                        onPressed: () => TtsService().speakSample('ko-KR'),
                        child: const Text('🇰🇷 Hàn'),
                      ),
                      OutlinedButton(
                        onPressed: () => TtsService().speakSample('zh-CN'),
                        child: const Text('🇨🇳 Trung'),
                      ),
                    ],
                  ),
                ],
              ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => apply(TtsService.defaultRate),
                child: const Text('Mặc định (1.00x)'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Xong', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );

    if (!mounted) return;
    setState(() => _speechRate = TtsService().speechRate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F8F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F8F2),
        foregroundColor: const Color(0xFF173C32),
        title: const Text('Cài đặt'),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDEFE2),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 27,
                      backgroundColor: Color(0xFF236B57),
                      child: Icon(Icons.spa_outlined, color: Colors.white),
                    ),
                    SizedBox(width: 16),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Không gian học tập', style: TextStyle(color: Color(0xFF173C32), fontSize: 20, fontWeight: FontWeight.w800)),
                        SizedBox(height: 4),
                        Text('Điều chỉnh trải nghiệm theo cách của bạn.', style: TextStyle(color: Color(0xFF426C5B), height: 1.4)),
                      ],
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Section 1: Thông tin & Giới thiệu
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: Text(
                  'THÔNG TIN CHUNG',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                      ),
                      title: const Text(
                        'About (Về ứng dụng)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: Text(
                        'App v${ReleaseNotesData.currentVersion} • BE v${DataService().backendVersion}',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      onTap: () => _showAboutDialog(context),
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.purple.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.history_edu_rounded, color: AppColors.purple),
                      ),
                      title: const Text(
                        'Nhật ký cập nhật (Release Notes)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: const Text('Xem lịch sử tính năng mới & các lỗi đã fix'),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      onTap: () => ReleaseNotesData.showReleaseNotesDialog(context),
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.security_rounded, color: AppColors.success),
                      ),
                      title: const Text(
                        'Chính sách quyền riêng tư',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: const Text('Bảo mật dữ liệu học tập của học sinh'),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      onTap: _openPrivacyPolicy,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Section 2: Trải nghiệm & Âm thanh
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: Text(
                  'TRẢI NGHIỆM HỌC TẬP',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    ListTile(
                      key: const ValueKey('tts_speed_tile'),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.record_voice_over_rounded, color: AppColors.accentDark),
                      ),
                      title: const Text(
                        'Giọng đọc & Tốc độ',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: Text(
                        '${TtsService.describeRate(_speechRate)} • ${_speechRate.toStringAsFixed(2)}x\n'
                        'Việt / Anh / Hàn / Trung — tự nhận diện theo nội dung',
                        style: const TextStyle(fontSize: 12, height: 1.35),
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.tune_rounded, color: AppColors.primary),
                      onTap: _showVoiceSpeedDialog,
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.purple.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.shuffle_rounded, color: AppColors.purple),
                      ),
                      title: const Text(
                        'Xáo trộn đáp án ngẫu nhiên',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: const Text('Tự động đổi vị trí A, B, C, D mỗi lượt chơi'),
                      trailing: Switch(
                        key: const ValueKey('shuffle_answers_switch'),
                        value: _shuffleAnswers ?? true,
                        onChanged: _shuffleAnswers == null ? null : _setShuffleAnswers,
                      ),
                      onTap: _shuffleAnswers == null
                          ? null
                          : () => _setShuffleAnswers(!_shuffleAnswers!),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
