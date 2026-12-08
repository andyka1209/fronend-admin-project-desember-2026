import 'package:material_ui/material_ui.dart';

import 'config/app_theme.dart';
import 'models/customer_models.dart';
import 'screens/customer_detail_screen.dart';
import 'services/admin_service.dart';

/// Harness sementara QA — hapus setelah selesai.
void main() {
  // Data contoh agar layar detail bisa dirender tanpa backend.
  AdminService.customerDetailOverride = (id) async => CustomerDetail(
    customer: const Customer(
      id: 'c1',
      name: 'Budi Santoso',
      email: 'budi@example.com',
      phone: '+62 812 3456 7890',
      role: 'customer',
      status: 'active',
    ),
    address: 'Jl. Melati No. 12, Bandung',
    createdAt: '2025-01-01T08:30:00Z',
    totalOrders: 14,
    totalSpent: '2400000',
    recentOrders: const [
      OrderBrief(
        orderCode: 'ORD-2026-000123',
        status: 'paid',
        totalAmount: '150000',
        itemName: 'Tiket Dewasa x2',
        createdAt: '2026-12-01T10:24:00Z',
      ),
      OrderBrief(
        orderCode: 'ORD-2026-000099',
        status: 'pending_payment',
        totalAmount: '90000',
        itemName: 'Tiket Anak x2',
        createdAt: '2026-11-30T16:10:00Z',
      ),
      OrderBrief(
        orderCode: 'ORD-2026-000077',
        status: 'cancelled',
        totalAmount: '45000',
        itemName: 'Tiket Anak',
        createdAt: '2026-11-28T09:00:00Z',
      ),
    ],
  );

  runApp(const _QaApp());
}

class _QaApp extends StatelessWidget {
  const _QaApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const CustomerDetailScreen(customerId: 'c1'),
    );
  }
}
