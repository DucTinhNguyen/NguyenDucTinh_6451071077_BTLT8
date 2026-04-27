// lib/controllers/image_controller.dart
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/image_item.dart';
import '../utils/database_helper.dart';

class ImageController {
  final _db = DatabaseHelper.instance;
  final _picker = ImagePicker();

  Future<List<ImageItem>> getAll() => _db.getAll();

  /// Chọn ảnh từ thư viện, copy vào thư mục app, lưu path vào DB
  Future<ImageItem?> pickAndSave() async {
    final xFile = await _picker.pickImage(source: ImageSource.gallery);
    if (xFile == null) return null;

    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/gallery');
    await imagesDir.create(recursive: true);

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}${p.extension(xFile.path)}';
    final dest = '${imagesDir.path}/$fileName';
    await File(xFile.path).copy(dest);

    final id = await _db.insertImage(dest);
    return ImageItem(id: id, path: dest);
  }

  /// Chụp ảnh mới
  Future<ImageItem?> captureAndSave() async {
    final xFile = await _picker.pickImage(source: ImageSource.camera);
    if (xFile == null) return null;

    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/gallery');
    await imagesDir.create(recursive: true);

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final dest = '${imagesDir.path}/$fileName';
    await File(xFile.path).copy(dest);

    final id = await _db.insertImage(dest);
    return ImageItem(id: id, path: dest);
  }

  Future<void> delete(int id, String path) async {
    await _db.delete(id);
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}
