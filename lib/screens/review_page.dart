import 'package:flutter/material.dart';
import '../db_helper.dart';
import '../question.dart';

class ReviewPage extends StatelessWidget {
  final List<Question> questions;
  final Map<int, String> answers;

  const ReviewPage({
    super.key,
    required this.questions,
    required this.answers,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Xem lại đề thi"),
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final q = questions[index];
          final userAns = answers[q.qnum];
          final isCorrect = userAns == q.answer;

          return Card(
            margin: const EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Câu ${q.qnum}${q.mandatory ? " *" : ""}: ${q.title}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildOption("A", q.optionA, q.answer, userAns),
                  _buildOption("B", q.optionB, q.answer, userAns),
                  _buildOption("C", q.optionC, q.answer, userAns),
                  _buildOption("D", q.optionD, q.answer, userAns),
                  const SizedBox(height: 4),
                  Text(
                    isCorrect
                        ? "✅ Bạn đã trả lời đúng"
                        : "❌ Sai (Đáp án của bạn: ${userAns ?? "Không chọn"}, đúng: ${q.answer})",
                    style: TextStyle(
                      color: isCorrect ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOption(
      String label, String text, String correctAns, String? userAns) {
    final bool isCorrect = correctAns == label;
    final bool isUserChoice = userAns == label;

    Color? color;
    if (isCorrect) {
      color = Colors.green;
    } else if (isUserChoice && !isCorrect) {
      color = Colors.red;
    }

    return Row(
      children: [
        Text(
          "$label. ",
          style: TextStyle(
              fontWeight: FontWeight.bold, color: color ?? Colors.black),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color ?? Colors.black),
          ),
        ),
      ],
    );
  }
}
