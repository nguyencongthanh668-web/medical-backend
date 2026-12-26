import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medical_device_tracking/model/notification.dart';
import 'package:medical_device_tracking/screen/nav/nav_router.dart';
import 'package:medical_device_tracking/utils/user_role.dart';

void main() {
  testWidgets('Thanh điều hướng có ba tab và báo đúng tab được bấm', (tester) async {
    int? tapped;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        bottomNavigationBar: CustomBottomNav(currentIndex: 0, onTap: (i) => tapped = i),
      ),
    ));

    expect(find.text('Trang chủ'), findsOneWidget);
    expect(find.text('Thông báo'), findsOneWidget);
    expect(find.text('Cá nhân'), findsOneWidget);

    await tester.tap(find.text('Thông báo'));
    expect(tapped, 1);
  });

  test('Đọc thông báo từ dữ liệu máy chủ', () {
    final item = NotificationModel.fromJson({
      'id': 'fault_1',
      'type': 'fault',
      'notifiable_id': 1,
      'notifiable_type': 'user',
      'data': {'id': 458, 'user_id': 384, 'content': 'Máy thở được báo hỏng'},
      'created_at': '2026-12-24T09:22:00.000Z',
      'updated_at': '2026-12-24T09:22:00.000Z',
    });

    expect(item.id, 'fault_1');
    expect(item.data.content, 'Máy thở được báo hỏng');
    expect(item.createdAt.toUtc(), DateTime.utc(2026, 12, 24, 9, 22));
  });

  test('Tên hiển thị của các vai trò', () {
    expect(UserRole.label(UserRole.department), 'Khoa/Phòng sử dụng');
    expect(UserRole.label(UserRole.technician), 'Kỹ thuật viên');
    expect(UserRole.label(UserRole.manager), 'Cán bộ Phòng Vật tư');
  });
}
