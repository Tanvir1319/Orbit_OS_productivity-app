import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../data/models/mosque_model.dart';

class PrayerState extends Equatable {
  const PrayerState({
    this.mosques = const [],
    this.selectedMosqueId,
  });

  final List<MosqueModel> mosques;
  final String? selectedMosqueId;

  MosqueModel? get selectedMosque {
    if (mosques.isEmpty) return null;
    for (final m in mosques) {
      if (m.id == selectedMosqueId) return m;
    }
    return mosques.first;
  }

  PrayerState copyWith({
    List<MosqueModel>? mosques,
    String? selectedMosqueId,
  }) {
    return PrayerState(
      mosques: mosques ?? this.mosques,
      selectedMosqueId: selectedMosqueId ?? this.selectedMosqueId,
    );
  }

  @override
  List<Object?> get props => [mosques, selectedMosqueId];
}

class PrayerCubit extends Cubit<PrayerState> {
  PrayerCubit() : super(const PrayerState());

  Box<MosqueModel> get _box => Hive.box<MosqueModel>(HiveBoxes.mosquesBox);

  void loadMosques() {
    final list = _box.values.toList();
    final nextSelected = state.selectedMosqueId != null &&
            list.any((m) => m.id == state.selectedMosqueId)
        ? state.selectedMosqueId
        : (list.isNotEmpty ? list.first.id : null);
    emit(PrayerState(mosques: list, selectedMosqueId: nextSelected));
  }

  void selectMosque(String id) {
    emit(state.copyWith(selectedMosqueId: id));
  }

  Future<void> saveMosque(MosqueModel mosque) async {
    await _box.put(mosque.id, mosque);
    final list = _box.values.toList();
    emit(PrayerState(mosques: list, selectedMosqueId: mosque.id));
  }

  Future<void> deleteMosque(String id) async {
    await _box.delete(id);
    loadMosques();
  }
}
