import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_quiz_app/main.dart';

void main() {
  testWidgets('QuizApp loads correctly', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Kiểm tra appBar hiển thị
    expect(find.textContaining('Câu hỏi'), findsOneWidget);

    // Kiểm tra timer hiển thị
    expect(find.textContaining('Thời gian còn lại'), findsOneWidget);
  });
}
