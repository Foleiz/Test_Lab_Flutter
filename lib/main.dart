import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: Builder(
        builder: (context) {
          return OnboardingPage(
            onComplete: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => NoteListPage(
                    onThemeChanged: (isDark) {
                      setState(() {
                        isDarkMode = isDark;
                      });
                    },
                    isDarkMode: isDarkMode,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class Note {
  String id;
  String subject;
  String title;
  String content;

  Note(this.id, this.subject, this.title, this.content);
}

// ========== ONBOARDING PAGE ==========
class OnboardingPage extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingPage({super.key, required this.onComplete});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _startApp() {
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                children: [
                  _buildOnboardingPage(
                    title: 'ยินดีต้อนรับสู่ Study Notes',
                    description: 'แอปพลิเคชันสำหรับจดบันทึกหมายเหตุและเนื้อหาวิชาเรียน',
                    icon: Icons.note,
                  ),
                  _buildOnboardingPage(
                    title: 'จัดการหมายเหตุของคุณ',
                    description: 'เพิ่ม แก้ไข และค้นหาหมายเหตุได้อย่างง่ายดาย',
                    icon: Icons.list,
                  ),
                  _buildOnboardingPage(
                    title: 'เริ่มต้นใช้งาน',
                    description: 'กดปุ่ม "เริ่มต้น" เพื่อเข้าสู่ระบบจดบันทึก',
                    icon: Icons.play_circle,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_currentPage + 1}/3',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: _currentPage < 2 ? _goToNextPage : null,
                        child: const Text('ถัดไป'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: _startApp,
                        icon: const Icon(Icons.check),
                        label: const Text('เริ่มต้น'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingPage({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 100, color: Colors.blue),
          const SizedBox(height: 32),
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              description,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ========== NOTE LIST PAGE ==========
class NoteListPage extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const NoteListPage({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  @override
  State<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends State<NoteListPage> {
  final List<Note> _notes = [
    Note('1', 'คณิตศาสตร์', 'สูตรการแยกตัวประกอบ', 'a² - b² = (a-b)(a+b)'),
    Note('2', 'วิทยาศาสตร์', 'กฎการอนุรักษ์พลังงาน', 'พลังงานไม่สามารถสร้าง หรือทำลายได้'),
  ];

  late TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Note> get _filteredNotes {
    if (_searchQuery.isEmpty) {
      return _notes;
    }
    return _notes
        .where((note) =>
            note.subject.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            note.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void _addNote() async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => const AddNotePage()),
    );

    if (result != null) {
      setState(() {
        _notes.add(result);
      });
    }
  }

  void _editNote(Note note) async {
    final index = _notes.indexOf(note);
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => AddNotePage(note: _notes[index])),
    );

    if (result != null) {
      setState(() {
        _notes[index] = result;
      });
    }
  }

  void _deleteNote(Note note) {
    setState(() {
      _notes.removeWhere((n) => n.id == note.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ลบโน้ตแล้ว')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredNotes = _filteredNotes;
    final isSearching = _searchQuery.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Notes'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              widget.onThemeChanged(!widget.isDarkMode);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'ค้นหาโน้ต...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          Expanded(
            child: filteredNotes.isEmpty
                ? Center(
                    child: Text(
                      _searchQuery.isEmpty ? 'ยังไม่มีโน้ต' : 'ไม่พบโน้ตที่ค้นหา',
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : isSearching
                    ? ListView.builder(
                        itemCount: filteredNotes.length,
                        itemBuilder: (context, index) {
                          return _buildNoteItem(filteredNotes[index], index);
                        },
                      )
                    : ReorderableListView.builder(
                        buildDefaultDragHandles: false,
                        itemCount: filteredNotes.length,
                        onReorder: (oldIndex, newIndex) {
                          setState(() {
                            if (oldIndex < newIndex) {
                              newIndex -= 1;
                            }
                            final Note item = _notes.removeAt(oldIndex);
                            _notes.insert(newIndex, item);
                          });
                        },
                        itemBuilder: (context, index) {
                          return _buildNoteItem(filteredNotes[index], index, isReorderable: true);
                        },
                      ),
          ),
        ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildNoteItem(Note note, int index, {bool isReorderable = false}) {
    return Dismissible(
      key: ValueKey(note.id),
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          _editNote(note);
          return false;
        }
        return true;
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          _deleteNote(note);
        }
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListTile(
          title: Text(note.title),
          subtitle: Text(note.subject),
          trailing: isReorderable
              ? ReorderableDragStartListener(
                  index: index,
                  child: const Icon(Icons.drag_handle),
                )
              : null,
          onTap: () => _showNoteDetail(note),
        ),
      ),
    );
  }

  void _showNoteDetail(Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(note.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('วิชา: ${note.subject}'),
            const SizedBox(height: 12),
            Text('เนื้อหา:\n${note.content}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ปิด'),
          ),
        ],
      ),
    );
  }
}

// ========== ADD/EDIT NOTE PAGE ==========
class AddNotePage extends StatefulWidget {
  final Note? note;

  const AddNotePage({super.key, this.note});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController subject;
  late TextEditingController title;
  late TextEditingController content;

  @override
  void initState() {
    super.initState();
    subject = TextEditingController(text: widget.note?.subject ?? "");
    title = TextEditingController(text: widget.note?.title ?? "");
    content = TextEditingController(text: widget.note?.content ?? "");
  }

  @override
  void dispose() {
    subject.dispose();
    title.dispose();
    content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add / Edit Note")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: subject,
                decoration: const InputDecoration(labelText: "ชื่อวิชา"),
                validator: (v) => v!.isEmpty ? "กรุณากรอกชื่อวิชา" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: title,
                decoration: const InputDecoration(labelText: "หัวข้อ"),
                validator: (v) => v!.isEmpty ? "กรุณากรอกหัวข้อ" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: content,
                decoration: const InputDecoration(labelText: "เนื้อหา"),
                maxLines: 5,
                validator: (v) => v!.isEmpty ? "กรุณากรอกเนื้อหา" : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    if (widget.note == null) {
                      Navigator.pop(
                        context,
                        Note(
                          DateTime.now().toString(),
                          subject.text,
                          title.text,
                          content.text,
                        ),
                      );
                    } else {
                      widget.note!.subject = subject.text;
                      widget.note!.title = title.text;
                      widget.note!.content = content.text;
                      Navigator.pop(context, widget.note);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                ),
                child: const Text("Save"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}