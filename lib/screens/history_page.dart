import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../db_helper.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, dynamic>> _examHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExamHistory();
  }

  Future<void> _loadExamHistory() async {
    final history = await DBHelper.instance.getExamHistory();
    setState(() {
      _examHistory = history;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lịch sử bài thi"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _examHistory.isEmpty
          ? const Center(
        child: Text(
          "Bạn chưa có lịch sử làm bài thi nào.",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: _examHistory.length,
        itemBuilder: (context, index) {
          final item = _examHistory[index];

          final int correct = item['correctAnswers'];
          final int total = item['totalQuestions'];
          final DateTime date = DateTime.parse(item['date']);

          // Quy định: đạt khi >= 50% số câu đúng
          final bool passed = correct >= (total * 0.5);
          final Color color = passed ? Colors.green : Colors.red;
          final IconData icon =
          passed ? Icons.check_circle : Icons.cancel;

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: color,
              child: Text(
                "$correct",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text("Kết quả: $correct/$total câu"),
            subtitle: Text(
              "Ngày thi: ${DateFormat('dd/MM/yyyy - HH:mm').format(date)}",
            ),
            trailing: Icon(icon, color: color),
          );
        },
      ),
    );
  }
}
