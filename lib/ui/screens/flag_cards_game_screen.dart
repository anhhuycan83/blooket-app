import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/lesson.dart';
import '../../services/tts_service.dart';
import '../../services/storage_service.dart';

class FlagCardsGameScreen extends StatefulWidget {
  final LessonData lesson;
  @visibleForTesting
  final Random? random;

  const FlagCardsGameScreen({super.key, required this.lesson, this.random});

  @override
  State<FlagCardsGameScreen> createState() => _FlagCardsGameScreenState();
}

class _FlagCardsGameScreenState extends State<FlagCardsGameScreen> {
  static const _background = Color(0xFFF6FBF2);
  static const _primary = Color(0xFF00652C);
  static const _mint = Color(0xFFC4EDC6);
  static const _soft = Color(0xFFF0F5EC);
  static const _outline = Color(0xFFBECABC);
  static const _ink = Color(0xFF181D17);
  static const _muted = Color(0xFF3F493F);
  static const _error = Color(0xFFBA1A1A);

  int _currentQuestionIndex = 0;
  int _correctCount = 0;
  int? _selectedOptionIndex;
  bool _hasAnswered = false;
  bool _isGameOver = false;
  List<String> _currentOptions = [];
  int _currentCorrectIndex = -1;
  bool? _shuffleAnswers;

  @override
  void initState() {
    super.initState();
    _loadShuffleAnswers();
  }

  Future<void> _loadShuffleAnswers() async {
    bool value;
    try {
      value = await StorageService().getShuffleAnswers();
    } catch (_) {
      value = true;
    }
    if (!mounted) return;
    setState(() {
      _shuffleAnswers = value;
      _setupCurrentQuestion();
    });
  }

  void _setupCurrentQuestion() {
    if (widget.lesson.exercises.isEmpty) return;
    final question = widget.lesson.exercises[_currentQuestionIndex];
    // Shuffle indices instead of values, preserving the correct answer even
    // when two answer choices happen to contain the same text.
    final indices = List<int>.generate(question.options.length, (i) => i);
    if (_shuffleAnswers == true) indices.shuffle(widget.random);
    _currentOptions = indices.map((i) => question.options[i]).toList();
    final correctIndex = question.correctIndex >= 0 &&
            question.correctIndex < question.options.length
        ? question.correctIndex
        : 0;
    _currentCorrectIndex = indices.indexOf(correctIndex);
  }

  void _handleOptionSelect(int index) {
    if (_hasAnswered) return;
    final isCorrect = index == _currentCorrectIndex;
    setState(() {
      _selectedOptionIndex = index;
      _hasAnswered = true;
      if (isCorrect) _correctCount++;
    });
    TtsService().speak(isCorrect ? 'Correct! Well done!' : 'Incorrect! Keep trying!');
  }

  void _nextQuestion() {
    setState(() {
      if (_currentQuestionIndex < widget.lesson.exercises.length - 1) {
        _currentQuestionIndex++;
        _selectedOptionIndex = null;
        _hasAnswered = false;
        _setupCurrentQuestion();
      } else {
        _isGameOver = true;
      }
    });
  }

  void _restart() {
    setState(() {
      _currentQuestionIndex = 0;
      _correctCount = 0;
      _selectedOptionIndex = null;
      _hasAnswered = false;
      _isGameOver = false;
      _setupCurrentQuestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lesson.exercises.isEmpty) {
      return Scaffold(
        backgroundColor: _background,
        appBar: AppBar(backgroundColor: _background, title: const Text('Bài tập')),
        body: const Center(child: Text('Chưa có câu hỏi bài tập cho bài học này!')),
      );
    }
    if (_shuffleAnswers == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _isGameOver ? _buildResult() : _buildQuiz();
  }

  Widget _buildQuiz() {
    final question = widget.lesson.exercises[_currentQuestionIndex];
    final total = widget.lesson.exercises.length;
    final correct = _selectedOptionIndex == _currentCorrectIndex;
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(children: [
                    _closeButton(),
                    const SizedBox(width: 12),
                    Expanded(child: Column(children: [
                      Row(children: [
                        Expanded(child: Text(widget.lesson.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _muted, fontSize: 12, fontWeight: FontWeight.w600))),
                        const SizedBox(width: 8),
                        Text('Câu ${_currentQuestionIndex + 1}/$total',
                          style: const TextStyle(color: _primary, fontSize: 12, fontWeight: FontWeight.bold)),
                      ]),
                      const SizedBox(height: 8),
                      ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(
                        value: (_currentQuestionIndex + 1) / total,
                        minHeight: 10, backgroundColor: const Color(0xFFE4EAE1), color: _primary,
                      )),
                    ])),
                  ]),
                ),
                Expanded(child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: _cardDecoration(),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(99)),
                            child: const Text('Chọn đáp án đúng nhất', style: TextStyle(color: Color(0xFF3730A3), fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                          TextButton.icon(
                            onPressed: () => TtsService().speak(question.question),
                            icon: const Icon(Icons.volume_up_outlined, size: 18),
                            label: const Text('Nghe'),
                            style: TextButton.styleFrom(foregroundColor: _muted, backgroundColor: _soft, padding: const EdgeInsets.symmetric(horizontal: 12)),
                          ),
                        ]),
                        const SizedBox(height: 16),
                        Text(question.question, style: const TextStyle(color: _ink, fontSize: 22, height: 1.3, fontWeight: FontWeight.w800)),
                      ]),
                    ),
                    const SizedBox(height: 24),
                    if (_currentOptions.isEmpty)
                      const Text('Câu hỏi chưa có đáp án.', style: TextStyle(color: _muted))
                    else
                      for (var i = 0; i < _currentOptions.length; i++) ...[
                        _option(i),
                        const SizedBox(height: 12),
                      ],
                    if (_hasAnswered) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: correct ? _mint : const Color(0xFFFFDAD6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(correct ? Icons.check_circle_outline : Icons.info_outline, color: correct ? _primary : _error),
                          const SizedBox(width: 12),
                          Expanded(child: Text(
                            correct ? 'Chính xác!' : (question.explanation.isEmpty ? 'Chưa chính xác. Hãy xem đáp án đúng.' : 'Giải thích: ${question.explanation}'),
                            style: TextStyle(color: correct ? _primary : const Color(0xFF93000A), fontWeight: FontWeight.w600),
                          )),
                        ]),
                      ),
                    ],
                  ]),
                )),
                if (_hasAnswered || _currentOptions.isEmpty)
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: _outline))),
                    child: _actionButton(
                      _currentQuestionIndex < total - 1 ? 'Câu tiếp theo' : 'Xem kết quả',
                      _nextQuestion,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _option(int index) {
    final isCorrect = _hasAnswered && index == _currentCorrectIndex;
    final isWrong = _hasAnswered && index == _selectedOptionIndex && !isCorrect;
    final accent = isWrong ? _error : _primary;
    final selected = isCorrect || isWrong;
    final label = index < 26 ? String.fromCharCode(65 + index) : '${index + 1}';
    return Material(
      color: selected ? (isWrong ? const Color(0xFFFFDAD6) : _mint) : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: _hasAnswered ? null : () => _handleOptionSelect(index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? accent : _outline, width: selected ? 2 : 1)),
          child: Row(children: [
            CircleAvatar(radius: 18, backgroundColor: selected ? accent : const Color(0xFFEAEFE6),
              child: Text(label, style: TextStyle(color: selected ? Colors.white : _ink, fontWeight: FontWeight.bold))),
            const SizedBox(width: 12),
            Expanded(child: Text(_currentOptions[index], style: const TextStyle(color: _ink, fontSize: 15, height: 1.4))),
            if (selected) ...[const SizedBox(width: 8), Icon(isWrong ? Icons.cancel_outlined : Icons.check_circle_outline, color: accent)],
          ]),
        ),
      ),
    );
  }

  Widget _buildResult() {
    final total = widget.lesson.exercises.length;
    final wrong = total - _correctCount;
    final percent = (_correctCount * 100 / total).round();
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: Row(children: [
            Expanded(child: Text(widget.lesson.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: _muted, fontWeight: FontWeight.w600))),
            _closeButton(),
          ])),
          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(16)),
                child: Column(children: [
                  const CircleAvatar(radius: 32, backgroundColor: _primary, child: Icon(Icons.check_rounded, size: 34, color: Colors.white)),
                  const SizedBox(height: 16),
                  const Text('Đã hoàn thành bài luyện tập!', textAlign: TextAlign.center,
                    style: TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('Bạn đã hoàn thành $total câu hỏi.', textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF496D4D), fontSize: 15)),
                ]),
              ),
              const SizedBox(height: 24),
              LayoutBuilder(builder: (context, constraints) {
                final width = constraints.maxWidth < 300 ? constraints.maxWidth : (constraints.maxWidth - 24) / 3;
                return Wrap(spacing: 12, runSpacing: 12, children: [
                  _stat('Câu đúng', '$_correctCount/$total', _primary, width),
                  _stat('Câu sai', '$wrong', _error, width),
                  _stat('Độ chính xác', '$percent%', const Color(0xFF3730A3), width),
                ]);
              }),
              const SizedBox(height: 24),
              _actionButton('Làm lại bài này', _restart),
              const SizedBox(height: 12),
              _actionButton('Quay về danh sách bài', () => Navigator.pop(context), secondary: true),
            ]),
          )),
        ]),
      ))),
    );
  }

  Widget _stat(String label, String value, Color color, double width) {
    return Container(width: width, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      decoration: _cardDecoration(),
      child: Column(children: [
        Text(value, textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w600)),
      ]));
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: _outline),
  );

  Widget _closeButton() => Material(
    color: _soft, shape: const CircleBorder(side: BorderSide(color: _outline)),
    child: IconButton(onPressed: () => Navigator.pop(context), tooltip: 'Đóng', icon: const Icon(Icons.close, color: _ink)),
  );

  Widget _actionButton(String label, VoidCallback onPressed, {bool secondary = false}) {
    return SizedBox(width: double.infinity, child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: secondary ? _soft : _primary,
        foregroundColor: secondary ? _ink : Colors.white,
        elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: StadiumBorder(side: secondary ? const BorderSide(color: _outline) : BorderSide.none),
      ),
      child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
    ));
  }
}
