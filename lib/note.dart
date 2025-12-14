class Note {
  String title;
  String content;
  String category; // Ketentuan 1: Simpan Kategori
  DateTime createdAt; // Ketentuan 1: Simpan Tanggal

  Note({
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
  });

  // Konversi object ke Map (JSON) untuk disimpan ke SharedPreferences
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Konversi Map (JSON) kembali ke object Note
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      category: map['category'] ?? 'Lain-lain',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}
