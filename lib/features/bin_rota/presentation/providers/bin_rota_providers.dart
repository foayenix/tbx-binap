import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/bin_rota_repository.dart';
import '../../domain/entities/bin_rota_entity.dart';
import '../../domain/entities/bin_assignment_entity.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import 'dart:io';

// Bin Rota Repository Provider
final binRotaRepositoryProvider = Provider<BinRotaRepository>((ref) {
  return BinRotaRepository();
});

// Current Property Bin Rota Provider
final currentPropertyBinRotaProvider = StreamProvider<BinRotaEntity?>((ref) {
  final userProperties = ref.watch(userPropertiesProvider);

  return userProperties.when(
    data: (properties) {
      if (properties.isEmpty) return Stream.value(null);
      final propertyId = properties.first.id;
      final repository = ref.watch(binRotaRepositoryProvider);
      return repository.getBinRotaStream(propertyId);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

// Property Assignments Provider
final propertyAssignmentsProvider =
    StreamProvider.family<List<BinAssignmentEntity>, String>((ref, propertyId) {
  final repository = ref.watch(binRotaRepositoryProvider);
  return repository.getUpcomingAssignments(propertyId);
});

// User's Next Assignment Provider
final userNextAssignmentProvider =
    FutureProvider<BinAssignmentEntity?>((ref) async {
  final currentUser = ref.watch(currentUserProvider);
  final userProperties = ref.watch(userPropertiesProvider);

  return await currentUser.when(
    data: (user) async {
      if (user == null) return null;

      return await userProperties.when(
        data: (properties) async {
          if (properties.isEmpty) return null;
          final propertyId = properties.first.id;
          final repository = ref.watch(binRotaRepositoryProvider);
          return await repository.getNextAssignment(
            propertyId: propertyId,
            userId: user.id,
          );
        },
        loading: () => null,
        error: (_, __) => null,
      );
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// User's Assignments Stream Provider
final userAssignmentsProvider =
    StreamProvider<List<BinAssignmentEntity>>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  final userProperties = ref.watch(userPropertiesProvider);

  return currentUser.when(
    data: (user) {
      if (user == null) return Stream.value([]);

      return userProperties.when(
        data: (properties) {
          if (properties.isEmpty) return Stream.value([]);
          final propertyId = properties.first.id;
          final repository = ref.watch(binRotaRepositoryProvider);
          return repository.getUserAssignments(
            propertyId: propertyId,
            userId: user.id,
          );
        },
        loading: () => Stream.value([]),
        error: (_, __) => Stream.value([]),
      );
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// Bin Rota Controller Provider
final binRotaControllerProvider =
    StateNotifierProvider<BinRotaController, BinRotaState>((ref) {
  final repository = ref.watch(binRotaRepositoryProvider);
  return BinRotaController(repository);
});

// Bin Rota State
class BinRotaState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const BinRotaState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  BinRotaState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return BinRotaState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

// Bin Rota Controller
class BinRotaController extends StateNotifier<BinRotaState> {
  final BinRotaRepository _repository;

  BinRotaController(this._repository) : super(const BinRotaState());

  // Create bin rota
  Future<bool> createBinRota({
    required String propertyId,
    required List<String> participantIds,
    required int binDay,
    required DateTime startDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      await _repository.createBinRota(
        propertyId: propertyId,
        participantIds: participantIds,
        binDay: binDay,
        startDate: startDate,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Bin rota created successfully!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // Mark assignment complete
  Future<bool> markComplete({
    required String propertyId,
    required String assignmentId,
    File? photoFile,
    String? notes,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.markComplete(
        propertyId: propertyId,
        assignmentId: assignmentId,
        photoFile: photoFile,
        notes: notes,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Bin duty marked as complete!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // Update bin rota
  Future<bool> updateBinRota({
    required String propertyId,
    List<String>? participantIds,
    int? binDay,
    bool? isActive,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.updateBinRota(
        propertyId: propertyId,
        participantIds: participantIds,
        binDay: binDay,
        isActive: isActive,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Bin rota updated!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // Delete bin rota
  Future<bool> deleteBinRota(String propertyId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.deleteBinRota(propertyId);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Bin rota deleted!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // Clear messages
  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }
}
