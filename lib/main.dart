import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

class Note {
  String id;
  String title;
  String content;
  DateTime dateTime;
  Color color;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.dateTime,
    this.color = const Color(0xFF161B22),
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'dateTime': dateTime.toIso8601String(),
        'color': color.value,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'],
        title: json['title'],
        content: json['content'],
        dateTime: DateTime.parse(json['dateTime']),
        color: Color(json['color'] ?? 0xFF161B22),
      );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Note',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0C10),
        fontFamily: 'monospace',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  List<Note> _allNotes = [];
  List<Note> _filteredNotes = [];
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _loadNotes();
    _searchController.addListener(_filterNotes);
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesJson = prefs.getString('notes');
    if (notesJson != null) {
      final List<dynamic> decoded = jsonDecode(notesJson);
      setState(() {
        _allNotes = decoded.map((item) => Note.fromJson(item)).toList();
        _allNotes.sort((a, b) => b.dateTime.compareTo(a.dateTime));
        _filteredNotes = _allNotes;
      });
    }
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_allNotes.map((n) => n.toJson()).toList());
    await prefs.setString('notes', encoded);
  }

  void _filterNotes() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredNotes = _allNotes
          .where((note) => note.title.toLowerCase().contains(query))
          .toList();
    });
  }

  void _deleteNote(int index) async {
    final noteToDelete = _filteredNotes[index];
    bool confirm = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF161B22),
            shape: RoundedRectangleBorder(side: BorderSide(color: Colors.redAccent.withOpacity(0.5))),
            title: const Text('Xác nhận xóa', style: TextStyle(color: Colors.redAccent)),
            content: const Text('Bạn có chắc chắn muốn xóa ghi chú này không?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('OK', style: TextStyle(color: Colors.redAccent))),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      setState(() {
        _allNotes.removeWhere((n) => n.id == noteToDelete.id);
        _filterNotes();
      });
      _saveNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Text(
              'Smart Note - [Tên Của Bạn] - [Mã SV]',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.cyanAccent,
                shadows: [
                  Shadow(color: Colors.cyanAccent.withOpacity(_glowController.value), blurRadius: 10 * _glowController.value),
                ],
              ),
            );
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _filteredNotes.isEmpty ? _buildEmptyState() : _buildNotesGrid(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToEdit(),
        backgroundColor: Colors.cyanAccent,
        foregroundColor: Colors.black,
        shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: const Icon(Icons.add_task),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: AnimatedBuilder(
        animation: _glowController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: Colors.cyanAccent.withOpacity(0.1 * _glowController.value), blurRadius: 8, spreadRadius: 1),
              ],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'SCANNING_DATABASE...',
                prefixIcon: const Icon(Icons.radar, color: Colors.cyanAccent),
                filled: true,
                fillColor: const Color(0xFF161B22),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: Colors.cyanAccent.withOpacity(0.2))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: Colors.cyanAccent.withOpacity(0.1))),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 2 * pi),
            duration: const Duration(seconds: 4),
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 15 * sin(value)),
                child: child,
              );
            },
            child: Opacity(
              opacity: 0.2,
              child: const Icon(Icons.biotech, size: 100, color: Colors.cyanAccent),
            ),
          ),
          const SizedBox(height: 20),
          const Text('NO_DATA_FOUND: CREATE_NEW_LOG', style: TextStyle(color: Colors.white24, letterSpacing: 1.5)),
        ],
      ),
    );
  }

  Widget _buildNotesGrid() {
    return AnimationLimiter(
      child: MasonryGridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        itemCount: _filteredNotes.length,
        itemBuilder: (context, index) {
          final note = _filteredNotes[index];
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 500),
            columnCount: 2,
            child: FlipAnimation(
              flipAxis: FlipAxis.y,
              child: FadeInAnimation(
                child: _buildNoteCard(note, index),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoteCard(Note note, int index) {
    return Hero(
      tag: 'note_${note.id}',
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: note.color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.cyanAccent.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 5, offset: const Offset(2, 2)),
            ],
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent, fontSize: 14),
              ),
              const SizedBox(height: 6),
              Text(
                note.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.code,
                      label: 'EDIT',
                      color: Colors.cyanAccent,
                      onTap: () => _navigateToEdit(note: note),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.delete_outline,
                      label: 'WIPE',
                      color: Colors.redAccent,
                      onTap: () => _deleteNote(index),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(note.dateTime),
                  style: const TextStyle(fontSize: 8, color: Colors.white30, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.4)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _navigateToEdit({Note? note}) async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) => EditNoteScreen(note: note),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
    _loadNotes();
  }
}

class EditNoteScreen extends StatefulWidget {
  final Note? note;
  const EditNoteScreen({super.key, this.note});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
  }

  Future<void> _autoSave() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final String? notesJson = prefs.getString('notes');
    List<Note> notes = [];
    if (notesJson != null) {
      final List<dynamic> decoded = jsonDecode(notesJson);
      notes = decoded.map((item) => Note.fromJson(item)).toList();
    }

    if (widget.note == null) {
      notes.add(Note(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.isEmpty ? 'UNTITLED_LOG' : title,
        content: content,
        dateTime: DateTime.now(),
      ));
    } else {
      int index = notes.indexWhere((n) => n.id == widget.note!.id);
      if (index != -1) {
        notes[index].title = title.isEmpty ? 'UNTITLED_LOG' : title;
        notes[index].content = content;
        notes[index].dateTime = DateTime.now();
      }
    }

    final String encoded = jsonEncode(notes.map((n) => n.toJson()).toList());
    await prefs.setString('notes', encoded);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _autoSave();
        return true;
      },
      child: Hero(
        tag: 'note_${widget.note?.id ?? ""}',
        child: Scaffold(
          backgroundColor: const Color(0xFF0A0C10),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.cyanAccent),
              onPressed: () async {
                await _autoSave();
                if (context.mounted) Navigator.pop(context);
              },
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(child: Text('AUTOSAVE_ACTIVE', style: TextStyle(fontSize: 10, color: Colors.greenAccent.withOpacity(0.5)))),
              )
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  autofocus: widget.note == null,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
                  decoration: const InputDecoration(hintText: 'NODE_TITLE', border: InputBorder.none, hintStyle: TextStyle(color: Colors.white12)),
                ),
                const Divider(color: Colors.cyanAccent, thickness: 0.5),
                Expanded(
                  child: TextField(
                    controller: _contentController,
                    maxLines: null,
                    style: const TextStyle(fontSize: 16, color: Colors.white70, height: 1.6),
                    decoration: const InputDecoration(hintText: '// Initialize data stream...', border: InputBorder.none, hintStyle: TextStyle(color: Colors.white12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
