// lib/views/summary_screen.dart
import 'package:flutter/material.dart';
import '../controllers/expense_controller.dart';
import '../utils/formatter.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});
  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _ctrl = ExpenseController();
  List<Map<String, dynamic>> _totals = [];
  double _grandTotal = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final totals = await _ctrl.getTotals();
    final grand =
        totals.fold<double>(0, (s, m) => s + (m['total'] as num).toDouble());
    setState(() {
      _totals = totals;
      _grandTotal = grand;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📊 Thống kê chi tiêu'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _totals.isEmpty
              ? const Center(child: Text('Chưa có dữ liệu'))
              : Column(
                  children: [
                    Card(
                      margin: const EdgeInsets.all(12),
                      color: Colors.purple.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tổng cộng:',
                                style: TextStyle(fontSize: 16)),
                            Text(
                              Formatter.currency(_grandTotal),
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.purple.shade700),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _totals.length,
                        itemBuilder: (_, i) {
                          final item = _totals[i];
                          final total =
                              (item['total'] as num).toDouble();
                          final percent = _grandTotal > 0
                              ? total / _grandTotal
                              : 0.0;
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(item['name'],
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      Text(Formatter.currency(total)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  LinearProgressIndicator(
                                    value: percent,
                                    backgroundColor:
                                        Colors.grey.shade200,
                                    color: Colors.purple,
                                  ),
                                  Text(
                                    '${(percent * 100).toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
