import 'dart:async';
import 'package:flutter/material.dart';
import '../db_helper.dart';
import '../question.dart';
import 'result_page.dart';

class ExamPage extends StatefulWidget {
  const ExamPage({super.key});

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> with TickerProviderStateMixin {
  final dbHelper = DBHelper.instance;

  List<Question> _questions = [];
  int _currentIndex = 0;
  Map<int, String> _answers = {};
  Timer? _timer;
  int _remainingSeconds = 20 * 60; // 20 phút
  bool _showList = true;
  int? _historyId; // ID của lịch sử thi

  late AnimationController _slideController;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _loadExamQuestions();
    _startTimer();

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeInOut));
  }

  Future<void> _loadExamQuestions() async {
    final questions = await dbHelper.getRandomExamQuestions(
      limit: 30,
      includeMandatory: true,
    );

    final historyId = await dbHelper.insertExamHistory(
      totalQuestions: questions.length,
      correctAnswers: 0,
    );

    setState(() {
      _questions = questions;
      _historyId = historyId;
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0) {
        if (mounted) setState(() => _remainingSeconds--);
      } else {
        _finishExam();
      }
    });
  }

  void _finishExam() async {
    _timer?.cancel();
    int correct = 0;
    bool mandatoryWrong = false;

    if (_historyId == null) return;

    for (var q in _questions) {
      final userAnswer = _answers[q.qnum];
      final isCorrect = userAnswer != null &&
          userAnswer.toUpperCase() == q.answer.toUpperCase();

      if (isCorrect) correct++;
      if (q.mandatory && !isCorrect) mandatoryWrong = true;

      // Sửa lỗi: Gọi đúng tên phương thức và tham số
      await dbHelper.insertExamAnswers(
        examHistoryId: _historyId!,
        questionId: q.id!,
        userAnswer: userAnswer ?? '',
        isCorrect: isCorrect,
      );
    }

    await dbHelper.updateExamHistory(
      historyId: _historyId!,
      correctAnswers: correct,
    );

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(
            totalQuestions: _questions.length,
            correctAnswers: correct,
            passed: !mandatoryWrong && correct >= 28,
            mandatoryWrong: mandatoryWrong,
            questions: _questions,
            answers: _answers, historyId: _historyId!,
          ),
        ),
      );
    }
  }

  void _goToQuestion(int idx) {
    if (idx == _currentIndex) return;
    setState(() {
      _offsetAnimation = Tween<Offset>(
        begin: Offset(idx > _currentIndex ? 1 : -1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeInOut));
      _currentIndex = idx;
      _slideController.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final q = _questions[_currentIndex];
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue[700],
        centerTitle: true,
        title: Text("Thời gian còn lại: $minutes:$seconds"),
        actions: [
          IconButton(
            icon: Icon(_showList ? Icons.view_list : Icons.view_agenda),
            onPressed: () => setState(() => _showList = !_showList),
          )
        ],
      ),
      body: Column(
        children: [
          if (_showList)
            Container(
              color: Colors.blue[50],
              height: 140,
              padding: const EdgeInsets.all(8),
              child: GridView.builder(
                scrollDirection: Axis.horizontal,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: _questions.length,
                itemBuilder: (ctx, i) {
                  final question = _questions[i];
                  final isAnswered = _answers[question.qnum] != null;
                  final isCurrent = i == _currentIndex;

                  Color bgColor = Colors.white;
                  Color textColor = Colors.black;
                  Color borderColor = Colors.grey;
                  double borderWidth = 1.5;

                  if (isCurrent) {
                    bgColor = Colors.blue;
                    textColor = Colors.white;
                    borderColor = Colors.blue.shade900;
                    borderWidth = 3;
                  } else if (isAnswered) {
                    bgColor = Colors.blue;
                    textColor = Colors.white;
                  }

                  final String questionText =
                      "${i + 1}${question.mandatory ? '*' : ''}";

                  return GestureDetector(
                    onTap: () => _goToQuestion(i),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bgColor,
                        border: Border.all(
                          color: borderColor,
                          width: borderWidth,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        questionText,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SlideTransition(
                position: _offsetAnimation,
                child: ListView(
                  children: [
                    Text(
                      "Câu ${_currentIndex + 1}/${_questions.length}",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(q.title, style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 12),
                    if (q.imagePath != null && q.imagePath!.isNotEmpty)
                      AspectRatio(
                        aspectRatio: 1,
                        child: Image.asset(q.imagePath!, fit: BoxFit.contain),
                      ),
                    const SizedBox(height: 12),
                    ...["A", "B", "C", "D"].map((opt) {
                      final text = opt == "A"
                          ? q.optionA
                          : opt == "B"
                          ? q.optionB
                          : opt == "C"
                          ? q.optionC
                          : q.optionD;
                      return Card(
                        child: RadioListTile<String>(
                          value: opt,
                          groupValue: _answers[q.qnum],
                          title: Text(text),
                          onChanged: (val) =>
                              setState(() => _answers[q.qnum] = val!),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _currentIndex > 0
                      ? () => _goToQuestion(_currentIndex - 1)
                      : null,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue, foregroundColor: Colors.white),
                  child: const Text("Câu trước"),
                ),
                ElevatedButton(
                  onPressed: _currentIndex < _questions.length - 1
                      ? () => _goToQuestion(_currentIndex + 1)
                      : null,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue, foregroundColor: Colors.white),
                  child: const Text("Câu sau"),
                ),
                ElevatedButton.icon(
                  onPressed: _finishExam,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.flag),
                  label: const Text("Kết thúc"),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}