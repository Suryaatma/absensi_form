import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart'; // Tambahkan ini jika ingin menyalin cURL
import 'package:form_absensi/widgets/form_widgets.dart'; 

class AttendanceFormScreen extends StatefulWidget {
  const AttendanceFormScreen({super.key});

  @override
  State<AttendanceFormScreen> createState() => _AttendanceFormScreenState();
}

class _AttendanceFormScreenState extends State<AttendanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _classController = TextEditingController();
  final TextEditingController _deviceController = TextEditingController();

  String? _selectedGender;
  final List<String> _genderOptions = ['Laki-Laki', 'Perempuan'];

  final String _endpoint =
      'https://absensi-mobile.primakarauniversity.ac.id/api/absensi';

  // Fungsi untuk melakukan POST Request (Logika utama tetap di sini)
  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && _selectedGender != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mengirim data...')),
      );

      final Map<String, dynamic> data = {
        'nama': _nameController.text,
        'nim': _nimController.text,
        'kelas': _classController.text,
        'jenis_kelamin': _selectedGender,
        'device': _deviceController.text,
      };

      try {
        final response = await http.post(
          Uri.parse(_endpoint),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(data),
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          // Sukses
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Absensi berhasil!'),
                backgroundColor: Colors.green),
          );
          _formKey.currentState!.reset();
          setState(() {
            _selectedGender = null;
          });
          _nameController.clear();
          _nimController.clear();
          _classController.clear();
          _deviceController.clear();
        } else {
          // Gagal - LOGIKA PERBAIKAN DI SINI
          final responseBody = jsonDecode(response.body);
          
          dynamic message = responseBody['message'];
          String errorMessage = 'Gagal mengirim data. Status: ${response.statusCode}';

          // Cek apakah 'message' berupa String atau Map (error validasi)
          if (message is String) {
              errorMessage = message;
          } else if (message is Map) {
              // Jika Map, kita ambil pesan error pertama
              if (message.values.isNotEmpty) {
                  final firstErrorArray = message.values.first;
                  // Pastikan itu adalah List dan ambil pesan pertama di dalamnya
                  if (firstErrorArray is List && firstErrorArray.isNotEmpty) {
                      errorMessage = firstErrorArray.first.toString();
                  } else {
                      errorMessage = 'Gagal Validasi: Detail error tidak terdefinisi.';
                  }
              }
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Terjadi error koneksi: $e'), backgroundColor: Colors.red),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua data')),
      );
    }
  }

  // ... (Sisa kode Widget build tetap)
  @override
 Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Form Absensi',
          // Agar teks tetap terbaca, ubah warna teks menjadi putih
          style: TextStyle(color: Colors.white), 
        ),
        // === MODIFIKASI: Mengatur warna latar belakang AppBar menjadi hijau ===
        backgroundColor: const Color.fromARGB(255, 125, 21, 209), 
        // Mengubah warna ikon dan teks di status bar menjadi cerah (opsional)
        systemOverlayStyle: SystemUiOverlayStyle.light, 
        // ==================================================================
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Menggunakan Helper Widget yang diimpor
              CustomTextFormField(
                controller: _nameController,
                label: 'Nama',
                hint: 'Masukkan nama lengkap',
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: _nimController,
                label: 'NIM',
                hint: 'Masukkan NIM',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: _classController,
                label: 'Kelas',
                hint: 'Contoh: TI-6A',
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 16),
              CustomGenderDropdown(
                selectedGender: _selectedGender,
                genderOptions: _genderOptions,
                onChanged: (newValue) {
                  setState(() {
                    _selectedGender = newValue;
                  });
                },
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: _deviceController,
                label: 'Device',
                hint: 'Contoh: Samsung Galaxy A52',
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 24),
              // Tombol Submit
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                
                child: const Text(
                  'Submit Absensi',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}