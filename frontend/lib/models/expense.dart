/// Model đại diện cho một khoản chi tiêu, khớp với JSON từ Backend ASP.NET Core.
class Expense {
  final int id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final String? note;

  Expense({
    this.id = 0,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  /// Chuyển đổi dữ liệu JSON nhận từ API thành đối tượng Expense.
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      note: json['note'],
    );
  }

  /// Chuyển đổi đối tượng Expense thành Map để gửi JSON lên API khi tạo mới.
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toUtc().toIso8601String(),
      'note': note,
    };
  }
}
