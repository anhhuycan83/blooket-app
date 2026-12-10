import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/lesson.dart';
import '../../services/tts_service.dart';
import '../widgets/tts_button.dart';

const _mint = Color(0xFF236B57);
const _ink = Color(0xFF173C32);
const _paper = Color(0xFFF3F8F2);

class TheoryScreen extends StatefulWidget {
  final LessonData lesson;
  const TheoryScreen({super.key, required this.lesson});

  @override
  State<TheoryScreen> createState() => _TheoryScreenState();
}

class _TheoryScreenState extends State<TheoryScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pages;
  late final AnimationController _flip;
  int _index = 0;
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    _pages = PageController();
    _flip = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    if (widget.lesson.theoryCards.isNotEmpty) {
      TtsService().speak(widget.lesson.theoryCards.first.term);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    _flip.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_flipped) {
      _flip.reverse();
    } else {
      _flip.forward();
    }
    setState(() => _flipped = !_flipped);
  }

  void _changePage(int index) {
    setState(() {
      _index = index;
      _flipped = false;
      _flip.reset();
    });
    TtsService().speak(widget.lesson.theoryCards[index].term);
  }

  void _next() {
    if (_index < widget.lesson.theoryCards.length - 1) {
      _pages.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _finish();
    }
  }

  void _finish() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hoàn thành lượt ôn tập'),
        content: const Text('Bạn có thể trở về bài học và tiếp tục luyện tập.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Ở lại')),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text('Về bài học'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.lesson.theoryCards;
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _ink,
        title: Text('Lý thuyết · Tuần ${widget.lesson.week}'),
      ),
      body: cards.isEmpty
          ? const Center(child: Text('Chưa có thẻ lý thuyết cho tuần này!'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: LayoutBuilder(builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: max(0.0, constraints.maxHeight - 36)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('THẺ ${_index + 1} / ${cards.length}', style: const TextStyle(color: _mint, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(value: (_index + 1) / cards.length, minHeight: 6, backgroundColor: const Color(0xFFDDECE1), color: _mint),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: (constraints.maxHeight * .55).clamp(300.0, 500.0),
                            child: PageView.builder(
                              controller: _pages,
                              itemCount: cards.length,
                              onPageChanged: _changePage,
                              itemBuilder: (context, index) => GestureDetector(
                                onTap: _flipCard,
                                child: AnimatedBuilder(
                                  animation: _flip,
                                  builder: (context, child) {
                                    final angle = Curves.easeInOut.transform(_flip.value) * pi;
                                    final back = angle > pi / 2;
                                    return Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.identity()..setEntry(3, 2, .001)..rotateY(angle),
                                      child: back
                                          ? Transform(alignment: Alignment.center, transform: Matrix4.identity()..rotateY(pi), child: _card(cards[index], true))
                                          : _card(cards[index], false),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Chạm vào thẻ để lật', textAlign: TextAlign.center, style: TextStyle(color: _mint)),
                          const SizedBox(height: 16),
                          Row(children: [
                              IconButton(
                                tooltip: 'Thẻ trước',
                                onPressed: _index == 0 ? null : () => _pages.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                              Expanded(child: FilledButton.icon(onPressed: _flipCard, icon: const Icon(Icons.flip), label: Text(_flipped ? 'Xem mặt trước' : 'Xem giải nghĩa'))),
                              IconButton(tooltip: _index == cards.length - 1 ? 'Hoàn thành' : 'Thẻ tiếp', onPressed: _next, icon: const Icon(Icons.arrow_forward_rounded)),
                            ]),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
    );
  }

  Widget _card(TheoryCard card, bool back) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: back ? const Color(0xFFE9F5EC) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFD4E8D9)),
        boxShadow: const [BoxShadow(color: Color(0x14236B57), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: SingleChildScrollView(
        child: back
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text(card.term, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: _ink))), TtsButton(text: card.term, size: 24)]),
                const Divider(height: 28),
                _detail('NGHĨA TIẾNG VIỆT', card.vietnamese),
                _detail('ĐỊNH NGHĨA', card.definition),
                const Text('VÍ DỤ', style: TextStyle(color: _mint, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: .7)),
                const SizedBox(height: 8),
                Row(children: [Expanded(child: Text(card.example, style: const TextStyle(color: _ink, fontSize: 16))), TtsButton(text: card.example, size: 22)]),
              ])
            : Column(children: [
                Chip(label: Text(card.category), backgroundColor: const Color(0xFFE5F3E9), side: BorderSide.none),
                const SizedBox(height: 28),
                Text(card.imageHint, style: const TextStyle(fontSize: 58)),
                const SizedBox(height: 16),
                Text(card.term, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: _ink)),
                const SizedBox(height: 8),
                Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [Text(card.phonetic, textAlign: TextAlign.center, style: const TextStyle(color: _mint, fontStyle: FontStyle.italic)), TtsButton(text: card.term, size: 28)]),
                const SizedBox(height: 24),
                const Text('MẶT TRƯỚC  ·  CHẠM ĐỂ LẬT', style: TextStyle(color: _mint, fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: .8)),
              ]),
      ),
    );
  }

  Widget _detail(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: _mint, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: .7)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: _ink, fontSize: 16, height: 1.4)),
        ]),
      );
}
