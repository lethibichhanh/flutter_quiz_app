import 'package:flutter/material.dart';
import '../question.dart';
import 'exam_page.dart';
import 'review_page.dart';
import 'history_detail_page.dart';

class ResultPage extends StatelessWidget {
  final int totalQuestions;
  final int correctAnswers;
  final bool passed;
  final bool mandatoryWrong;
  final List<Question> questions;
  final Map<int, String> answers;
  final int historyId; // 🔹 thêm historyId để mở chi tiết lịch sử

  const ResultPage({
    super.key,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.passed,
    required this.mandatoryWrong,
    required this.questions,
    required this.answers,
    required this.historyId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("KẾT QUẢ THI Hạng B"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // 🔹 Thanh trạng thái đậu/rớt
          Container(
            width: double.infinity,
            color: Colors.blue,
            padding: const EdgeInsets.all(12),
            child: Center(
              child: Text(
                passed ? "Bạn đã thi đậu" : "Bạn đã thi rớt",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: passed ? Colors.green[100] : Colors.red[100],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 🔹 Bảng kết quả
          Table(
            border: TableBorder.all(color: Colors.grey),
            children: [
              _buildRow("Số câu hỏi:", "$totalQuestions"),
              _buildRow("Tổng điểm:", "$correctAnswers/$totalQuestions",
                  color: passed ? Colors.green : Colors.red),
              _buildRow("Đánh giá:", passed ? "Đạt" : "Chưa đạt",
                  color: passed ? Colors.green : Colors.red),
              if (mandatoryWrong)
                _buildRow("Lỗi:", "Sai câu điểm liệt",
                    color: Colors.red, isBold: true),
            ],
          ),
          const Spacer(),

          // 🔹 Các nút chức năng
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Quay lại",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 10),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const ExamPage()),
                    );
                  },
                  child: const Text(
                    "Làm lại đề thi",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 10),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReviewPage(
                          questions: questions,
                          answers: answers,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Xem lại toàn bộ đề thi",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 10),

                // 🔹 Nút mới: Xem chi tiết lịch sử
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            HistoryDetailPage(historyId: historyId),
                      ),
                    );
                  },
                  child: const Text(
                    "Xem chi tiết lịch sử",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  TableRow _buildRow(String label, String value,
      {Color? color, bool isBold = false}) {
    return TableRow(children: [
      Padding(
        padding: const EdgeInsets.all(8.0),
        child:
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          value,
          style: TextStyle(
            color: color ?? Colors.black,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    ]);
  }
}
