
class DownloadedFile {
  final String id;
  final String name;
  final String path;
  final int size;
  final DateTime downloadedAt;

  const DownloadedFile({
    required this.id,
    required this.name,
    required this.path,
    required this.size,
    required this.downloadedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'size': size,
      'downloadedAt': downloadedAt.toIso8601String(),
    };
  }

  factory DownloadedFile.fromJson(Map<String, dynamic> json) {
    return DownloadedFile(
      id: json['id'] as String,
      name: json['name'] as String,
      path: json['path'] as String,
      size: json['size'] as int,
      downloadedAt: DateTime.parse(
        json['downloadedAt'] as String,
      ),
    );
  }
}
