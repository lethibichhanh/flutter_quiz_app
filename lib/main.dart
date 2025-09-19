import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'screens/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Nếu muốn reset DB (xóa hết và tạo lại dữ liệu mẫu) => bật 2 dòng dưới:
  // await DBHelper.instance.deleteDB();
  // await DBHelper.instance.database;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quiz App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomePage(), // 👉 Trang chính là HomePage
    );
  }
}
