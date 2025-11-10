

import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Kết nối Firestore Emulator
  FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);

  // Kết nối Firebase Storage Emulator
  FirebaseStorage.instance.useStorageEmulator('localhost', 9199);

  runApp(const FileUploadApp());
}

class FileUploadApp extends StatelessWidget {
  const FileUploadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Storage Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const UploadPage(),
    );
  }
}

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  double progress = 0.0;
  String status = "";
  String? downloadUrl;

  Future<void> uploadFile() async {
    try {
      // 🟩 Chọn file (hỗ trợ web, android, ios)
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        withData: true, // cần cho web để đọc bytes
      );
      if (result == null) return;

      final fileName = result.files.single.name;

      // 🟩 Tạo reference Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('uploads/${DateTime.now().millisecondsSinceEpoch}_$fileName');

      UploadTask uploadTask;

if (kIsWeb) {
  // Web: dùng bytes
  final fileBytes = result.files.single.bytes;
  if (fileBytes == null) throw Exception("Không thể đọc bytes từ file!");
  uploadTask = storageRef.putData(fileBytes);
} else {
  // Android/iOS: dùng File từ dart:io
  final filePath = result.files.single.path;
  if (filePath == null) throw Exception("Không thể đọc file path!");
  final file = File(filePath); // ✅ File chỉ dùng ở Android/iOS
  uploadTask = storageRef.putFile(file);
}

      // 🟩 Theo dõi tiến trình upload
      uploadTask.snapshotEvents.listen((taskSnapshot) {
        setState(() {
          progress =
              taskSnapshot.bytesTransferred / taskSnapshot.totalBytes.clamp(1, double.infinity);
          status = "Đang tải lên...";
        });
      });

      // 🟩 Khi hoàn tất, lấy link tải xuống
      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      final metadata = await snapshot.ref.getMetadata();

      setState(() {
        downloadUrl = url;
        status = "✅ Tải lên thành công!";
      });

      // 🟩 Lưu metadata vào Firestore
      await FirebaseFirestore.instance.collection('files').add({
        'name': metadata.name,
        'size': metadata.size,
        'contentType': metadata.contentType,
        'url': url,
        'path': snapshot.ref.fullPath,
        'created': DateTime.now(),
      });
    } catch (e) {
      setState(() {
        status = "❌ Lỗi: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload & Quản lý File")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: uploadFile,
              icon: const Icon(Icons.upload_file),
              label: const Text("Chọn & Upload File"),
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 10),
            Text(status, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            if (downloadUrl != null)
              Column(
                children: [
                  const Text("Link tải xuống:"),
                  SelectableText(downloadUrl!),
                ],
              ),
          ],
        ),
      ),
    );
  }
} 
