import 'package:flutter/material.dart';
import 'note.dart';

class NoteFormPage extends StatefulWidget {
  final Note? existingNote;
  const NoteFormPage({super.key, this.existingNote});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  String _selectedCategory = 'Kuliah';
  final List<String> _categories = [
    'Kuliah',
    'Organisasi',
    'Pribadi',
    'Lain-lain',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingNote?.title ?? '',
    );
    _contentController = TextEditingController(
      text: widget.existingNote?.content ?? '',
    );
    if (widget.existingNote != null) {
      _selectedCategory = widget.existingNote!.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNote() {
    if (!_formKey.currentState!.validate()) return;
    final newNote = Note(
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      category: _selectedCategory,
      createdAt: widget.existingNote != null
          ? widget.existingNote!.createdAt
          : DateTime.now(),
    );
    Navigator.pop(context, newNote);
  }

  @override
  Widget build(BuildContext context) {
    // Cek apakah sedang mode gelap
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: isDark
                ? Colors.white
                : Colors.black, // Icon back menyesuaikan
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.existingNote != null ? 'Edit Catatan' : 'Catatan Baru',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDark
                ? Colors.white
                : Colors.black, // Judul AppBar menyesuaikan
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _saveNote,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF6A11CB),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              child: const Text('Selesai'),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dropdown Kategori Modern
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                    ),
                    onChanged: (String? newValue) {
                      setState(() => _selectedCategory = newValue!);
                    },
                    items: _categories.map((String category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- INPUT JUDUL ---
              TextFormField(
                controller: _titleController,
                // Style untuk teks yang kita ketik
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  // Jika dark mode warna putih, jika light mode warna hitam
                  color: isDark ? Colors.white : Colors.black87,
                ),
                cursorColor: const Color(0xFF6A11CB),
                decoration: InputDecoration(
                  hintText: 'Judul',
                  // Style untuk Hint (teks bayangan sebelum mengetik)
                  hintStyle: TextStyle(
                    // Gunakan warna semi-transparan yang kontras
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                  border: InputBorder.none,
                ),
                validator: (v) => v!.trim().isEmpty ? 'Judul kosong' : null,
              ),

              // Garis Pemisah
              Divider(
                color: isDark ? Colors.grey[800] : Colors.grey.withOpacity(0.2),
              ),

              // --- INPUT ISI ---
              Expanded(
                child: TextFormField(
                  controller: _contentController,
                  // Style untuk teks isi
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    // Jika dark mode warna putih, jika light mode warna hitam
                    color: isDark
                        ? Colors.white.withOpacity(0.9)
                        : Colors.black87,
                  ),
                  cursorColor: const Color(0xFF6A11CB),
                  maxLines: null,
                  expands: true,
                  decoration: InputDecoration(
                    hintText: 'Tulis sesuatu di sini...',
                    // Style untuk Hint isi
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                    border: InputBorder.none,
                  ),
                  validator: (v) => v!.trim().isEmpty ? 'Isi kosong' : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
