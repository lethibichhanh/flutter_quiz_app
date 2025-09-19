import 'package:flutter/material.dart';
import 'quiz_page.dart';
import 'exam_page.dart';

class TopicPage extends StatelessWidget {
  const TopicPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Danh sách chương
    final topics = [
      {'id': 1, 'title': 'Chương 1 (Câu 45–66)'},
      {'id': 2, 'title': 'Chương 2 (Câu 7–9)'},
      {'id': 3, 'title': 'Chương 3 (Câu 16–22)'},
      {'id': 4, 'title': 'Chương 4 (Câu 12–16)'},
      {'id': 5, 'title': 'Chương 5 (Câu 76–112)'},
      {'id': 6, 'title': 'Chương 6 (Câu còn lại)'}, // bạn có thể thêm tuỳ ý
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn Chương'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topic = topics[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(topic['title'] as String),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              QuizPage(topicId: topic['id'] as int),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),

          // 🔥 Nút Thi Thử toàn bộ (random 30 câu)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ExamPage()),
                );
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text(
                "Thi thử (30 câu / 20 phút)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
