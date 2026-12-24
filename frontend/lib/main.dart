import 'package:flutter/material.dart';
import 'models/expense.dart';
import 'services/api_config.dart';
import 'services/expense_api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý chi tiêu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ExpenseHomePage(),
    );
  }
}

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({super.key});

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  final ExpenseApiService _apiService = ExpenseApiService();

  bool _isLoading = true;
  bool _isConnected = false;
  String _statusMessage = 'Đang kiểm tra kết nối...';
  List<Expense> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Kiểm tra kết nối Backend/SQL và tải danh sách chi tiêu.
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final status = await _apiService.checkConnection();
      final items = status.connected ? await _apiService.getExpenses() : <Expense>[];
      setState(() {
        _isConnected = status.connected;
        _statusMessage = status.message;
        _expenses = items;
      });
    } catch (e) {
      setState(() {
        _isConnected = false;
        _statusMessage = 'Không kết nối được Backend (${ApiConfig.baseUrl}): $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Hiển thị hộp thoại nhập khoản chi tiêu mới và lưu qua API.
  Future<void> _showAddExpenseDialog() async {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final categoryController = TextEditingController(text: 'Ăn uống');

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm chi tiêu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Nội dung (vd: Ăn trưa)'),
            ),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Số tiền'),
            ),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(labelText: 'Danh mục'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              final title = titleController.text.trim();
              final amount = double.tryParse(amountController.text.trim()) ?? 0;
              final category = categoryController.text.trim();
              if (title.isEmpty || amount <= 0) return;

              await _apiService.createExpense(
                Expense(
                  title: title,
                  amount: amount,
                  category: category.isEmpty ? 'Khác' : category,
                  date: DateTime.now(),
                ),
              );
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (created == true) {
      await _loadData();
    }
  }

  /// Xóa một khoản chi tiêu theo id và tải lại danh sách.
  Future<void> _deleteExpense(int id) async {
    await _apiService.deleteExpense(id);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý chi tiêu'),
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: _isConnected ? Colors.green.shade100 : Colors.red.shade100,
            child: Text(
              _statusMessage,
              style: TextStyle(
                color: _isConnected ? Colors.green.shade900 : Colors.red.shade900,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _expenses.isEmpty
                    ? const Center(child: Text('Chưa có khoản chi tiêu nào.'))
                    : ListView.builder(
                        itemCount: _expenses.length,
                        itemBuilder: (context, index) {
                          final item = _expenses[index];
                          return ListTile(
                            title: Text(item.title),
                            subtitle: Text('${item.category} • ${item.amount.toStringAsFixed(0)} đ'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => _deleteExpense(item.id),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isConnected ? _showAddExpenseDialog : null,
        child: const Icon(Icons.add),
      ),
    );
  }
}
