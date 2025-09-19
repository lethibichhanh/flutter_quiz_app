import 'package:flutter/material.dart';
import '../db_helper.dart';

class HistoryDetailPage extends StatelessWidget {
  final int historyId;
  const HistoryDetailPage({super.key, required this.historyId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chi tiết bài thi"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DBHelper.instance.getExamAnswers(historyId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final answers = snapshot.data!;
          if (answers.isEmpty) {
            return const Center(child: Text("Không có dữ liệu chi tiết."));
          }
          return ListView.builder(
            itemCount: answers.length,
            itemBuilder: (ctx, i) {
              final a = answers[i];
              final userAnswer = a["userAnswer"]?.toString() ?? '';
              final correctAnswer = a["answer"]?.toString() ?? '';
              final isCorrect = userAnswer.isNotEmpty &&
                  userAnswer.toUpperCase() == correctAnswer.toUpperCase();

              return Card(
                margin: const EdgeInsets.all(8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Câu ${i + 1}${a["mandatory"] == 1 ? '*' : ''}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Text(a["question"]?.toString() ?? ''),
                      if (a["imagePath"] != null &&
                          (a["imagePath"] as String).isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Image.asset(a["imagePath"], height: 150),
                        ),
                      const SizedBox(height: 6),
                      ...["A", "B", "C", "D"].map((opt) {
                        final text = a["option$opt"]?.toString() ?? '';
                        final isUser = userAnswer == opt;
                        final isAns = correctAnswer == opt;
                        return ListTile(
                          title: Text(text),
                          leading: Icon(
                            isAns
                                ? Icons.check_circle
                                : isUser
                                ? Icons.cancel
                                : Icons.circle_outlined,
                            color: isAns
                                ? Colors.green
                                : isUser
                                ? Colors.red
                                : Colors.grey,
                          ),
                        );
                      }).toList(),
                      const SizedBox(height: 6),
                      Text(
                        "Kết quả: ${isCorrect ? "Đúng" : "Sai"}",
                        style: TextStyle(
                          color: isCorrect ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
