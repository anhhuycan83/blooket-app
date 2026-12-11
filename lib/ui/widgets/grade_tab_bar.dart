import 'package:flutter/material.dart';
import '../../models/curriculum.dart';

class GradeTabBar extends StatelessWidget {
  final List<GradeItem> grades;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const GradeTabBar({
    super.key,
    required this.grades,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(grades.length, (index) {
          final item = grades[index];
          final selected = index == selectedIndex;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Semantics(
              selected: selected,
              button: true,
              child: Material(
                color: selected ? const Color(0xFF00652C) : const Color(0xFFF0F5EC),
                shape: StadiumBorder(
                  side: BorderSide(color: selected ? const Color(0xFF00652C) : const Color(0xFFBECABC)),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () {
                    if (!item.enabled) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('${item.name} đang được biên soạn nội dung!'),
                        duration: const Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                      ));
                    } else {
                      onTabSelected(index);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(item.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: selected ? Colors.white : const Color(0xFF3F493F))),
                        if (item.badge != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: const Color(0xFFDFE4DB), borderRadius: BorderRadius.circular(99)),
                            child: Text(item.badge!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF3F493F))),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
