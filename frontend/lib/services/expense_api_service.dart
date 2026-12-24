import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/expense.dart';
import 'api_config.dart';

/// Lớp gọi HTTP API giao tiếp giữa Flutter và Backend ASP.NET Core.
class ExpenseApiService {
  /// Kiểm tra kết nối từ Frontend -> Backend -> SQL Server.
  /// Trả về thông báo kết quả từ endpoint GET /api/expenses/check-connection.
  Future<({bool connected, String message})> checkConnection() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses/check-connection');
    final response = await http.get(uri).timeout(const Duration(seconds: 5));

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (
      connected: data['connected'] == true,
      message: (data['message'] ?? 'Không rõ trạng thái').toString(),
    );
  }

  /// Lấy toàn bộ danh sách chi tiêu từ Backend (GET /api/expenses).
  Future<List<Expense>> getExpenses() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Lỗi tải dữ liệu (${response.statusCode})');
    }

    final List<dynamic> jsonList = jsonDecode(response.body);
    return jsonList
        .map((item) => Expense.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Gửi yêu cầu thêm mới một khoản chi tiêu (POST /api/expenses).
  Future<Expense> createExpense(Expense expense) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses');
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(expense.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Lỗi thêm chi tiêu (${response.statusCode})');
    }

    return Expense.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  /// Xóa một khoản chi tiêu theo id (DELETE /api/expenses/{id}).
  Future<void> deleteExpense(int id) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses/$id');
    final response = await http.delete(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Lỗi xóa chi tiêu (${response.statusCode})');
    }
  }
}
