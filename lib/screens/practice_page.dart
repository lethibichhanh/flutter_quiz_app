import 'package:flutter/material.dart';
import '../db_helper.dart';

import '../question.dart';

class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  List<Question> _questions = [];
  int _currentIndex = 0;
  Map<int, String> _answers = {}; // lưu đáp án chọn

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final list = await DBHelper.instance.getRandomExamQuestions(
      limit: 20,
      includeMandatory: true, // ✅ học thì luôn có câu điểm liệt
    );
    setState(() => _questions = list);
  }

  void _goToQuestion(int index) {
    if (index >= 0 && index < _questions.length) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final q = _questions[_currentIndex];
    final userAns = _answers[q.qnum];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Chế độ Học"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔹 Thanh số câu
          Container(
            color: Colors.green[50],
            height: 70,
            padding: const EdgeInsets.all(8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _questions.length,
              itemBuilder: (ctx, i) {
                final isAnswered = _answers[_questions[i].qnum] != null;
                final isCurrent = i == _currentIndex;
                return GestureDetector(
                  onTap: () => _goToQuestion(i),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isAnswered ? Colors.green : Colors.white,
                      border: Border.all(
                        color: isCurrent ? Colors.green.shade900 : Colors.grey,
                        width: isCurrent ? 3 : 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${i + 1}",
                      style: TextStyle(
                        color: isAnswered ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 🔹 Nội dung câu hỏi
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  Text(
                    "Câu ${_currentIndex + 1}${q.mandatory ? " (Điểm Liệt)" : ""}:",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: q.mandatory ? Colors.red : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Text(q.title, style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 12),

                  if (q.imagePath != null && q.imagePath!.isNotEmpty)
                    AspectRatio(
                      aspectRatio: 1,
                      child: Image.asset(q.imagePath!, fit: BoxFit.contain),
                    ),

                  const SizedBox(height: 12),

                  ...['A', 'B', 'C', 'D'].map((opt) {
                    final text = opt == 'A'
                        ? q.optionA
                        : opt == 'B'
                        ? q.optionB
                        : opt == 'C'
                        ? q.optionC
                        : q.optionD;

                    final isCorrect = q.answer == opt;
                    final isChosen = userAns == opt;

                    Color? color;
                    if (isChosen) {
                      color = isCorrect ? Colors.green : Colors.red;
                    } else if (userAns != null && isCorrect) {
                      color = Colors.green; // highlight đáp án đúng sau khi chọn
                    }

                    return Card(
                      color: color != null ? color.withOpacity(0.2) : null,
                      child: RadioListTile<String>(
                        value: opt,
                        groupValue: userAns,
                        title: Text(
                          "$opt. $text",
                          style: TextStyle(
                            fontSize: 16,
                            color: color ?? Colors.black,
                            fontWeight:
                            isCorrect && userAns != null ? FontWeight.bold : null,
                          ),
                        ),
                        onChanged: (val) {
                          setState(() => _answers[q.qnum] = val!);
                        },
                      ),
                    );
                  }).toList(),

                  if (userAns != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      userAns == q.answer
                          ? "✅ Chính xác!"
                          : "❌ Sai rồi. Đáp án đúng là: ${q.answer}",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: userAns == q.answer ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 🔹 Navigation & Hoàn thành
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed:
                  _currentIndex > 0 ? () => _goToQuestion(_currentIndex - 1) : null,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green, foregroundColor: Colors.white),
                  child: const Text("Câu trước"),
                ),
                ElevatedButton(
                  onPressed: _currentIndex < _questions.length - 1
                      ? () => _goToQuestion(_currentIndex + 1)
                      : null,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green, foregroundColor: Colors.white),
                  child: const Text("Câu sau"),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.check),
                  label: const Text("Hoàn thành"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
