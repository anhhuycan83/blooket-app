import 'package:flutter/material.dart';
import '../../models/curriculum.dart';
import '../../services/data_service.dart';
import '../../services/release_notes_data.dart';
import '../widgets/grade_tab_bar.dart';
import 'settings_screen.dart';
import 'weeks_screen.dart';

const _mintSurface = Color(0xFFF6FBF2);
const _forest = Color(0xFF00652C);
const _ink = Color(0xFF181D17);
const _muted = Color(0xFF3F493F);
const _outline = Color(0xFFBECABC);

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  List<GradeItem> _grades = [];
  int _selectedGradeIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final grades = await DataService().getCurriculumTree();
      if (!mounted) return;
      setState(() {
        _grades = grades;
        if (_selectedGradeIndex >= grades.length) _selectedGradeIndex = 0;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'calculate':
        return Icons.calculate_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'public':
        return Icons.public_rounded;
      case 'headphones':
        return Icons.headphones_rounded;
      case 'computer':
        return Icons.computer_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  Color _subjectColor(String iconName) {
    switch (iconName) {
      case 'calculate':
        return const Color(0xFF047857);
      case 'science':
        return const Color(0xFFB45309);
      case 'public':
      case 'headphones':
      case 'computer':
        return const Color(0xFF0E7490);
      default:
        return const Color(0xFF3730A3);
    }
  }

  @override
  Widget build(BuildContext context) {
    final grade = _grades.isEmpty ? null : _grades[_selectedGradeIndex];
    return Scaffold(
      backgroundColor: _mintSurface,
      appBar: AppBar(
        backgroundColor: _mintSurface,
        foregroundColor: _ink,
        elevation: 0,
        titleSpacing: 16,
        title: const Row(children: [
          DecoratedBox(
            decoration: BoxDecoration(color: _forest, borderRadius: BorderRadius.all(Radius.circular(12))),
            child: Padding(padding: EdgeInsets.all(8), child: Icon(Icons.school_rounded, color: Colors.white, size: 20)),
          ),
          SizedBox(width: 8),
          Flexible(child: Text('Blooket Ôn Luyện', overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink))),
        ]),
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, color: _outline)),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: _outline)),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFC4EDC6),
            selectedIndex: 0,
            onDestinationSelected: (index) {
              if (index == 1) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              }
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded, color: _forest), label: 'Môn học'),
              NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Cài đặt'),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _forest))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: RefreshIndicator(
                  onRefresh: _loadData,
                  color: _forest,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        sliver: SliverToBoxAdapter(child: GradeTabBar(
                          grades: _grades,
                          selectedIndex: _selectedGradeIndex,
                          onTabSelected: (index) => setState(() => _selectedGradeIndex = index),
                        )),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                        sliver: SliverToBoxAdapter(child: Row(children: [
                          const Expanded(child: Text('Danh sách môn học', style: TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w800))),
                          Text('${grade?.subjects.length ?? 0} môn', style: const TextStyle(color: _muted, fontSize: 13)),
                        ])),
                      ),
                      if (grade == null || grade.subjects.isEmpty)
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverToBoxAdapter(child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(color: const Color(0xFFF0F5EC), borderRadius: BorderRadius.circular(16), border: Border.all(color: _outline)),
                            child: Text(grade == null ? 'Chưa có nội dung môn học.' : 'Nội dung ${grade.name} đang được biên soạn!', textAlign: TextAlign.center, style: const TextStyle(color: _muted)),
                          )),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate((context, index) {
                              final subject = grade.subjects[index];
                              final color = _subjectColor(subject.icon);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Material(
                                  color: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: _outline)),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () async {
                                      await Navigator.push(context, MaterialPageRoute(builder: (_) => WeeksScreen(
                                        grades: _grades,
                                        currentGradeIndex: _selectedGradeIndex,
                                        subject: subject,
                                      )));
                                      if (mounted) _loadData();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(children: [
                                        Container(
                                          width: 48, height: 48,
                                          decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
                                          child: Icon(_getIconData(subject.icon), color: color, size: 24),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                          Text(subject.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink)),
                                          if (subject.englishName.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(subject.englishName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
                                          ],
                                          if (subject.description.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(subject.description, style: const TextStyle(fontSize: 13, color: _muted)),
                                          ],
                                        ])),
                                        const SizedBox(width: 8),
                                        const Icon(Icons.chevron_right_rounded, color: _muted),
                                      ]),
                                    ),
                                  ),
                                ),
                              );
                            }, childCount: grade.subjects.length),
                          ),
                        ),
                      SliverToBoxAdapter(child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
                          const Text('App v${ReleaseNotesData.currentVersion} (${ReleaseNotesData.currentBuild})', style: TextStyle(fontSize: 12, color: _muted)),
                          Text('BE v${DataService().backendVersion}', style: const TextStyle(fontSize: 12, color: _muted)),
                          InkWell(
                            onTap: () => ReleaseNotesData.showReleaseNotesDialog(context),
                            child: const Text('Nhật ký cập nhật', style: TextStyle(fontSize: 12, color: _forest, fontWeight: FontWeight.w700, decoration: TextDecoration.underline)),
                          ),
                        ]),
                      )),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
