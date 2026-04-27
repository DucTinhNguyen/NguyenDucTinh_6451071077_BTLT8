// lib/models/image_item.dart
class ImageItem {
  final int? id;
  final String path;

  ImageItem({this.id, required this.path});

  Map<String, dynamic> toMap() => {if (id != null) 'id': id, 'path': path};

  factory ImageItem.fromMap(Map<String, dynamic> m) =>
      ImageItem(id: m['id'], path: m['path']);
}
