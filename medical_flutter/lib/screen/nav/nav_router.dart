import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_device_tracking/cubit/all_device/all_device_cubit.dart';
import 'package:medical_device_tracking/cubit/notification/notification_cubit.dart';
import 'package:medical_device_tracking/extension/extension_on_buildcontext.dart';
import 'package:medical_device_tracking/features/user_info_storage/user_info_storage.dart';
import 'package:medical_device_tracking/provider/count_active_device_provider.dart';
import 'package:medical_device_tracking/provider/count_corrected_device_provider.dart';
import 'package:medical_device_tracking/provider/count_device_provider.dart';
import 'package:medical_device_tracking/screen/home/home_screen.dart';
import 'package:medical_device_tracking/screen/notification/notification_screen.dart';
import 'package:medical_device_tracking/screen/profile/profile_screen.dart';
import 'package:medical_device_tracking/utils/user_role.dart';
import 'package:medical_device_tracking/widget/snack_bar/custom_snackbar.dart';

class NavRouter extends StatefulWidget {
  const NavRouter({super.key});

  @override
  State<NavRouter> createState() => _NavRouterState();
}

class _NavRouterState extends State<NavRouter> {
  int currentPage = 0;

  Timer? _timer;
  bool _refreshing = false;
  Set<String>? _knownFaults;
  int? _knownTotal;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Lấy số liệu mới từ máy chủ để các tài khoản thấy thay đổi của nhau mà không phải tải lại trang.
  Future<void> _refresh() async {
    if (_refreshing || !mounted) return;
    _refreshing = true;
    try {
      final total = context.read<CountDeviceProvider>();
      final active = context.read<CountActiveDeviceProvider>();
      final corrected = context.read<CountCorrectedDeviceProvider>();
      final devices = context.read<AllDeviceCubit>();
      final notifications = context.read<NotificationCubit>();

      await Future.wait([
        total.getCountDevice(),
        active.getCountActiveDevice(),
        corrected.getCountCorrectedDevice(),
        devices.refresh(),
      ]);
      final list = await notifications.refresh();
      if (!mounted) return;

      final isDepartment = UserInfoStorage.getRole() == UserRole.department;

      if (list != null) {
        final faults = list.where((n) => n.id.startsWith('fault_')).toList();
        final known = _knownFaults;
        _knownFaults = faults.map((n) => n.id).toSet();
        final fresh = known == null ? faults.take(0) : faults.where((n) => !known.contains(n.id));
        if (!isDepartment && fresh.isNotEmpty) {
          showCustomSnackBar(context, message: fresh.first.data.content);
        }
      }

      final knownTotal = _knownTotal;
      _knownTotal = total.countDevice;
      if (isDepartment && knownTotal != null && total.countDevice > knownTotal) {
        showCustomSnackBar(context, message: 'Khoa có ${total.countDevice - knownTotal} thiết bị mới');
      }
    } finally {
      _refreshing = false;
    }
  }

  final pages = [
    const HomeScreen(),
    const NotificationScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentPage],
      bottomNavigationBar: CustomBottomNav(
        currentIndex: currentPage,
        onTap: (index) {
          setState(() {
            currentPage = index;
          });
        },
      ),
    );
  }
}

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.base * 0.18,
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(context, 0, Icons.home_rounded, "Trang chủ"),
          _navItem(context, 1, Icons.notifications, 'Thông báo'),
          _navItem(context, 2, Icons.person_rounded, "Cá nhân"),
        ],
      ),
    );
  }

  Widget _navItem(
      BuildContext context,
      int index,
      IconData icon,
      String label,
      ) {
    final isActive = currentIndex == index;
    final color =
    isActive ? Color(0xFF2D82B7) : Colors.grey.shade400;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: Padding(
        padding: context.pxy(0.04, 0.01),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: context.base * 0.068,
            ),
            SizedBox(height: context.base * 0.02 / 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: context.base * 0.034,
                fontWeight:
                isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}