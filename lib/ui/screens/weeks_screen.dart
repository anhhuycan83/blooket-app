import 'package:flutter/material.dart';
import '../../models/curriculum.dart';
import 'lesson_hub_screen.dart';

class WeeksScreen extends StatefulWidget {
  final List<GradeItem> grades;
  final int currentGradeIndex;
  final SubjectItem subject;

  const WeeksScreen({super.key, required this.grades, required this.currentGradeIndex, required this.subject});

  @override
  State<WeeksScreen> createState() => _WeeksScreenState();
}

class _WeeksScreenState extends State<WeeksScreen> {
  static const _green = Color(0xFF00652C);
  static const _ink = Color(0xFF181D17);
  static const _muted = Color(0xFF3F493F);
  static const _outline = Color(0xFFBECABC);
  late int _selectedGradeIndex;

  @override
  void initState() {
    super.initState();
    _selectedGradeIndex = widget.currentGradeIndex;
  }

  void _openWeek(GradeItem grade, SubjectItem subject, WeekItem week) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => LessonHubScreen(
      grade: grade.gradeNumber, subject: subject, week: week.weekNumber,
    )));
  }

  @override
  Widget build(BuildContext context) {
    final grade = widget.grades[_selectedGradeIndex];
    final matches = grade.subjects.where((s) => s.id == widget.subject.id);
    final SubjectItem? subject = _selectedGradeIndex == widget.currentGradeIndex
        ? widget.subject : (matches.isEmpty ? null : matches.first);
    final weeks = subject?.weeks ?? <WeekItem>[];
    final highlighted = weeks.where((w) => w.isHighlighted);
    final next = weeks.isEmpty ? null : (highlighted.isNotEmpty ? highlighted.first : weeks.last);

    return Scaffold(
      backgroundColor: const Color(0xFFF6FBF2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6FBF2),
        foregroundColor: _ink,
        title: Text('${subject?.name ?? widget.subject.name} • ${grade.name}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: widget.grades.asMap().entries.where(
                (entry) => entry.value.id != 'g6' && entry.value.id != 'g7',
              ).map((entry) {
                final index = entry.key;
                final item = entry.value;
                final selected = index == _selectedGradeIndex;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(item.name), selected: selected,
                    selectedColor: const Color(0xFFC4EDC6),
                    backgroundColor: const Color(0xFFF0F5EC),
                    labelStyle: TextStyle(color: selected ? _green : _muted, fontWeight: FontWeight.w600),
                    onSelected: (_) {
                      if (!item.enabled) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item.name} đang được biên soạn nội dung!')));
                        return;
                      }
                      setState(() => _selectedGradeIndex = index);
                    },
                  ),
                );
              }).toList()),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      Container(width: 48, height: 48, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.menu_book_rounded, color: Color(0xFF3730A3))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(subject?.englishName.isNotEmpty == true ? subject!.englishName : (subject?.name ?? widget.subject.name),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink)),
                        if (subject?.description.isNotEmpty == true) ...[
                          const SizedBox(height: 4), Text(subject!.description, style: const TextStyle(fontSize: 13, color: _muted)),
                        ],
                      ])),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  Row(children: [
                    const Expanded(child: Text('Danh sách bài học', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _ink))),
                    Text('${weeks.length} bài', style: const TextStyle(fontSize: 13, color: _muted)),
                  ]),
                  const SizedBox(height: 12),
                  if (weeks.isEmpty)
                    const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Text('Chưa có bài học cho môn này.', style: TextStyle(color: _muted)))
                  else
                    ...weeks.map((week) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: _outline)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openWeek(grade, subject!, week),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(children: [
                              Container(width: 40, height: 40, decoration: const BoxDecoration(color: Color(0xFFEAEFE6), shape: BoxShape.circle),
                                child: const Icon(Icons.menu_book_outlined, color: _green, size: 20)),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(week.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _ink)),
                                if (week.subTitle.isNotEmpty) ...[const SizedBox(height: 4), Text(week.subTitle, style: const TextStyle(fontSize: 13, color: _muted))],
                              ])),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right_rounded, color: _green),
                            ]),
                          ),
                        ),
                      ),
                    )),
                ],
              ),
            ),
          ]),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: _outline))),
          child: Wrap(alignment: WrapAlignment.spaceEvenly, children: [
            IconButton(tooltip: 'Quay lại', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
            IconButton(tooltip: 'Trang chủ', onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), icon: const Icon(Icons.home_outlined)),
            IconButton(tooltip: 'Tiếp', onPressed: next == null ? null : () => _openWeek(grade, subject!, next), icon: const Icon(Icons.arrow_forward)),
          ]),
        ),
      ),
    );
  }
}
