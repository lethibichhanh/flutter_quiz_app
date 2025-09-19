import 'dart:convert';
import 'package:http/http.dart' as http;

class QuizService {
  final String baseUrl = "http://10.0.2.2:3000"; // Android Emulator → localhost

  Future<List<dynamic>> getQuestions() async {
    final response = await http.get(Uri.parse("$baseUrl/api/quiz/start"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Lỗi tải câu hỏi");
    }
  }

  Future<Map<String, dynamic>> submitQuiz(int userId, List<Map<String, dynamic>> answers) async {
    final response = await http.post(
      Uri.parse("$baseUrl/api/quiz/submit"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"userId": userId, "answers": answers}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Lỗi nộp bài");
    }
  }
}
