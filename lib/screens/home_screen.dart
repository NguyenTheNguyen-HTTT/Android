import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/api_service.dart';
import '../widgets/course_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();
  late List<Course> courses = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final data = await apiService.fetchCourses();
      setState(() {
        courses = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  void _showForm([Course? course]) {
    final name = TextEditingController(text: course?.name);
    final instructor = TextEditingController(text: course?.instructor);
    final price = TextEditingController(text: course?.price.toString());
    final desc = TextEditingController(text: course?.description);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            Text(course == null ? 'Thêm Sách Mới' : 'Sửa Thông Tin', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Tên Sách', border: UnderlineInputBorder())),
            TextField(controller: instructor, decoration: const InputDecoration(labelText: 'Tác Giả', border: UnderlineInputBorder())),
            TextField(controller: price, decoration: const InputDecoration(labelText: 'Giá', border: UnderlineInputBorder()), keyboardType: TextInputType.number),
            TextField(controller: desc, decoration: const InputDecoration(labelText: 'Mô Tả', border: UnderlineInputBorder()), maxLines: 2),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () async {
                final newCourse = Course(
                  id: course?.id ?? 0,
                  name: name.text,
                  instructor: instructor.text,
                  price: double.tryParse(price.text) ?? 0,
                  description: desc.text,
                  image: course?.image ?? 'https://picsum.photos/seed/newbook/300/450',
                );
                if (course == null) {
                  await apiService.addCourse(newCourse);
                  setState(() => courses.insert(0, newCourse));
                } else {
                  await apiService.updateCourse(newCourse);
                  int index = courses.indexWhere((c) => c.id == course.id);
                  setState(() => courses[index] = newCourse);
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black, minimumSize: const Size(double.infinity, 50)),
              child: const Text('XÁC NHẬN', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteCourse(int id) async {
    try {
      await apiService.deleteCourse(id);
      setState(() => courses.removeWhere((c) => c.id == id));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa'), behavior: SnackBarBehavior.floating));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('E-BOOK STORE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 16)),
            Text('TH3 - Nguyễn Văn A - 21000001', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey[200], height: 1.0),
        ),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        backgroundColor: Colors.black,
        elevation: 0,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) return const Center(child: CircularProgressIndicator(color: Colors.black));
    if (error != null) return Center(child: Text(error!));
    return RefreshIndicator(
      onRefresh: _loadCourses,
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.55,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: courses.length,
        itemBuilder: (context, index) {
          final course = courses[index];
          return CourseCard(
            course: course,
            onEdit: () => _showForm(course),
            onDelete: () => _deleteCourse(course.id),
          );
        },
      ),
    );
  }
}
