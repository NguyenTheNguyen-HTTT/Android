import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';

class ApiService {
  final String apiUrl = "https://dummyjson.com/products";

  Future<List<Course>> fetchCourses() async {
    try {
      final response = await http.get(Uri.parse(apiUrl)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);
        List<dynamic> products = data['products'];
        return products.map((dynamic item) => Course.fromJson(item)).toList();
      } else {
        throw Exception("Lỗi: Không tìm thấy dữ liệu (404)");
      }
    } catch (e) {
      throw Exception("Lỗi kết nối mạng: $e");
    }
  }

  // Thêm mới (Giả lập)
  Future<Course> addCourse(Course course) async {
    final response = await http.post(
      Uri.parse('$apiUrl/add'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        'title': course.name,
        'description': course.description,
        'price': course.price,
        'thumbnail': course.image,
        'brand': course.instructor,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Course.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Không thể thêm khóa học");
    }
  }

  // Cập nhật (Giả lập)
  Future<Course> updateCourse(Course course) async {
    final response = await http.put(
      Uri.parse('$apiUrl/${course.id}'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        'title': course.name,
        'description': course.description,
        'price': course.price,
        'thumbnail': course.image,
        'brand': course.instructor,
      }),
    );
    if (response.statusCode == 200) {
      return Course.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Không thể cập nhật khóa học");
    }
  }

  // Xóa (Giả lập)
  Future<void> deleteCourse(int id) async {
    final response = await http.delete(Uri.parse('$apiUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception("Không thể xóa khóa học");
    }
  }
}
