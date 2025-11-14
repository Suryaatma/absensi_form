import 'package:flutter/material.dart';
import 'package:form_absensi/screens/attendance_form_screen.dart'; // Import file screen yang baru

void main() {
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form Absensi',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
    debugShowCheckedModeBanner: false,
      // Menggunakan screen yang sudah dipisah
      home: const AttendanceFormScreen(),
    );
  }
}