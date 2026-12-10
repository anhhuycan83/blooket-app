import 'package:flutter/material.dart';
import '../../models/curriculum.dart';
import '../../models/lesson.dart';
import '../../services/data_service.dart';
import 'theory_screen.dart';
import 'flag_cards_game_screen.dart';

class LessonHubScreen extends StatefulWidget {
  final int grade;
  final SubjectItem subject;
  final int week;

  const LessonHubScreen({super.key, required this.grade, required this.subject, required this.week});

  @override
  State<LessonHubScreen> createState() => _LessonHubScreenState();
}

class _LessonHubScreenState extends State<LessonHubScreen> {
  static const _green = Color(0xFF00652C);
  static const _ink = Color(0xFF181D17);
  static const _muted = Color(0xFF3F493F);
  static const _outline = Color(0xFFBECABC);
  LessonData? _lesson;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadLesson();
  }

  Future<void> _loadLesson() async {
    setState(() { _isLoading = true; _hasError = false; });
    try {
      final lesson = await DataService().getLesson(grade: widget.grade, subject: widget.subject.id, week: widget.week);
      if (mounted) setState(() { _lesson = lesson; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _hasError = true; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final matching = widget.subject.weeks.where((w) => w.weekNumber == widget.week);
    final title = matching.isNotEmpty && matching.first.subTitle.isNotEmpty
        ? matching.first.subTitle
        : 'Tuần ${widget.week}';
    final lesson = _lesson;
    return Scaffold(
      backgroundColor: const Color(0xFFF6FBF2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6FBF2), foregroundColor: _ink,
        title: Text('${widget.subject.name} • $title', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError || lesson == null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Không thể tải bài học.'),
                  TextButton(onPressed: _loadLesson, child: const Text('Thử lại')),
                ]))
              : Center(child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(padding: const EdgeInsets.all(16), children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(16)),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(width: 48, height: 48, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.menu_book_rounded, color: Color(0xFF3730A3))),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(lesson.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink)),
                          if (lesson.subTitle.isNotEmpty) ...[const SizedBox(height: 4), Text(lesson.subTitle, style: const TextStyle(fontSize: 13, color: _muted))],
                        ])),
                      ]),
                    ),
                    const SizedBox(height: 24),
                    const Text('Chọn phương thức ôn luyện', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _ink)),
                    const SizedBox(height: 12),
                    _studyCard(icon: Icons.style_outlined, title: 'Phần lý thuyết', subtitle: '${lesson.theoryCards.length} thẻ • Flashcard',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TheoryScreen(lesson: lesson)))),
                    const SizedBox(height: 12),
                    _studyCard(icon: Icons.quiz_outlined, title: 'Bài tập trắc nghiệm', subtitle: '${lesson.exercises.length} câu hỏi',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FlagCardsGameScreen(lesson: lesson)))),
                  ]),
                )),
    );
  }

  Widget _studyCard({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: _outline)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12), onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
          Container(width: 40, height: 40, decoration: const BoxDecoration(color: Color(0xFFC4EDC6), shape: BoxShape.circle),
            child: Icon(icon, color: _green, size: 21)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _ink)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 13, color: _muted)),
          ])),
          const SizedBox(width: 8), const Icon(Icons.chevron_right_rounded, color: _green),
        ])),
      ),
    );
  }
}
