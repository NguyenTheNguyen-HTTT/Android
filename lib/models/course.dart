class Course {
  final int id;
  final String name;
  final String image;
  final String description;
  final double price;
  final String instructor;

  Course({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    required this.price,
    required this.instructor,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    int id = json['id'] ?? 0;
    // Tạo URL ảnh sách giả lập dựa trên ID để mỗi cuốn một khác và trông như sách thật
    String bookImage = 'https://picsum.photos/seed/book_$id/300/450';

    return Course(
      id: id,
      name: json['title'] ?? 'Tên sách',
      image: bookImage,
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      instructor: json['brand'] ?? 'Tác giả ẩn danh',
    );
  }
}
