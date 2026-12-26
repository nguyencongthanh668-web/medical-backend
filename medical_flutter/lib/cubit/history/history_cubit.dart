import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_device_tracking/cubit/history/history_state.dart';
import 'package:medical_device_tracking/features/workflow/workflow_api.dart';

/// Tải lịch sử thật của thiết bị cho Timeline (FR-05, UC-05).
class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit() : super(const HistoryState(status: HistoryStatus.initial));

  int? _currentId;

  /// Tải lại lịch sử đang mở mà không hiện vòng chờ.
  Future<void> refresh(int equipmentId) async {
    try {
      final history = await WorkflowApi.getHistory(equipmentId);
      if (isClosed || _currentId != equipmentId || state.status == HistoryStatus.loading) return;
      emit(HistoryState(status: HistoryStatus.success, history: history));
    } catch (_) {
      // Giữ lịch sử đang hiển thị, lần sau tải lại.
    }
  }

  Future<void> load(int equipmentId) async {
    _currentId = equipmentId;
    emit(const HistoryState(status: HistoryStatus.loading));
    try {
      final history = await WorkflowApi.getHistory(equipmentId);
      emit(HistoryState(status: HistoryStatus.success, history: history));
    } on ApiException catch (e) {
      emit(HistoryState(status: HistoryStatus.failure, message: e.message));
    }
  }
}
