import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'note_form_page.dart';
import 'note.dart';
import 'main.dart';

// Enum untuk Opsi Menu
enum NoteAction { edit, delete }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Note> _notes = [];
  String _filterCategory = 'Semua';
  final List<String> _categories = [
    'Semua',
    'Kuliah',
    'Organisasi',
    'Pribadi',
    'Lain-lain',
  ];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _saveNotesToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> notesJson = _notes
        .map((note) => jsonEncode(note.toMap()))
        .toList();
    await prefs.setStringList('saved_notes', notesJson);
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? notesJson = prefs.getStringList('saved_notes');
    if (notesJson != null) {
      setState(() {
        _notes = notesJson.map((str) => Note.fromMap(jsonDecode(str))).toList();
      });
    }
  }

  // Warna Kategori yang Elegan
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Kuliah':
        return const Color(0xFF3B82F6); // Blue
      case 'Organisasi':
        return const Color(0xFFF59E0B); // Amber
      case 'Pribadi':
        return const Color(0xFF10B981); // Emerald
      default:
        return const Color(0xFF8B5CF6); // Violet
    }
  }

  Future<void> _addNote() async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => const NoteFormPage()),
    );
    if (result != null) {
      setState(() => _notes.add(result));
      _saveNotesToPrefs();
    }
  }

  Future<void> _editNote(Note note) async {
    int index = _notes.indexOf(note);
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => NoteFormPage(existingNote: note)),
    );
    if (result != null) {
      setState(() => _notes[index] = result);
      _saveNotesToPrefs();
    }
  }

  void _deleteNote(Note note) {
    setState(() => _notes.remove(note));
    _saveNotesToPrefs();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Catatan "${note.title}" dihapus'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  List<Note> _getFilteredNotes() {
    if (_filterCategory == 'Semua') return _notes;
    return _notes.where((note) => note.category == _filterCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredNotes = _getFilteredNotes();
    final isDark = themeNotifier.value == ThemeMode.dark;

    return Scaffold(
      // Gradient Background Tipis agar tidak flat
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? null
              : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [const Color(0xFFF3F4F6), const Color(0xFFE0E7FF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER SECTION ---
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, Eka!', // Bisa diganti nama user
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Catatanmu',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                    // Tombol Tema Bulat
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          if (!isDark)
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(
                          isDark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                        ),
                        color: isDark ? Colors.amber : const Color(0xFF6A11CB),
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          themeNotifier.value = isDark
                              ? ThemeMode.light
                              : ThemeMode.dark;
                          await prefs.setBool('isDarkMode', !isDark);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // --- FILTER CHIPS ---
              SizedBox(
                height: 60,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = _filterCategory == category;
                    return GestureDetector(
                      onTap: () => setState(() => _filterCategory = category),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 10,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF6A11CB)
                              : (isDark ? Colors.grey[800] : Colors.white),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            if (!isDark && !isSelected)
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 5,
                                offset: const Offset(0, 3),
                              ),
                            if (isSelected)
                              BoxShadow(
                                color: const Color(0xFF6A11CB).withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600]),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // --- LIST NOTES ---
              Expanded(
                child: filteredNotes.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.drive_file_rename_outline_rounded,
                        size: 80,
                        color: Colors.grey.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada catatan',
                        style: TextStyle(
                          color: Colors.grey.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  itemCount: filteredNotes.length,
                  itemBuilder: (context, index) {
                    final note = filteredNotes[index];
                    // Format Tanggal
                    final dateStr = DateFormat(
                      'dd MMM yyyy',
                    ).format(note.createdAt);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GestureDetector(
                        onTap: () => _editNote(note), // Aksi default tetap edit
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E1E1E)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(
                                  isDark ? 0.3 : 0.05,
                                ),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              children: [
                                // Garis Warna di Kiri (Indikator Kategori)
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  bottom: 0,
                                  width: 6,
                                  child: Container(
                                    color: _getCategoryColor(
                                      note.category,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    20,
                                    20,
                                    20,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.start, // Penting agar sejajar di atas
                                        children: [
                                          Container(
                                            padding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getCategoryColor(
                                                note.category,
                                              ).withOpacity(0.1),
                                              borderRadius:
                                              BorderRadius.circular(
                                                8,
                                              ),
                                            ),
                                            child: Text(
                                              note.category,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight:
                                                FontWeight.bold,
                                                color: _getCategoryColor(
                                                  note.category,
                                                ),
                                              ),
                                            ),
                                          ),

                                          // AREA TOMBOL EDIT & HAPUS
                                          PopupMenuButton<NoteAction>(
                                            onSelected: (NoteAction result) {
                                              if (result == NoteAction.edit) {
                                                _editNote(note);
                                              } else if (result == NoteAction.delete) {
                                                _deleteNote(note);
                                              }
                                            },
                                            // Styling Menu Popup
                                            color: isDark ? const Color(0xFF1F2937) : Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                              side: isDark ? BorderSide(color: Colors.grey[800]!) : BorderSide.none,
                                            ),
                                            elevation: 8,
                                            itemBuilder: (BuildContext context) => <PopupMenuEntry<NoteAction>>[
                                              // Tombol Edit
                                              PopupMenuItem<NoteAction>(
                                                value: NoteAction.edit,
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.edit_note_rounded,
                                                      color: const Color(0xFF3B82F6), // Warna Biru/Edit
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      'Edit',
                                                      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              // Tombol Hapus
                                              PopupMenuItem<NoteAction>(
                                                value: NoteAction.delete,
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.delete_forever_rounded,
                                                      color: Colors.redAccent, // Warna Merah/Hapus
                                                    ),
                                                    const SizedBox(width: 8),
                                                    const Text(
                                                      'Hapus',
                                                      style: TextStyle(color: Colors.redAccent),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                            // Tombol Menu yang Muncul di Kartu
                                            child: Icon(
                                              Icons.more_vert_rounded,
                                              size: 20,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        note.title,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.white : Colors.black87,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        note.content,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isDark
                                              ? Colors.grey[400]
                                              : Colors.grey[600],
                                          height: 1.5,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      // Tanggal dipindah ke bawah konten
                                      Text(
                                        dateStr,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[500],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      // FAB Custom Gradient
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2575FC).withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _addNote,
          backgroundColor: Colors.transparent,
          elevation: 0,
          label: const Text(
            'Buat Baru',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          icon: const Icon(Icons.add),
        ),
      ),
    );
  }
}