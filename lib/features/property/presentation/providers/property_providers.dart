import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/property_repository.dart';
import '../../domain/entities/property_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

// Property Repository Provider
final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return PropertyRepository();
});

// User Properties Stream Provider
final userPropertiesProvider = StreamProvider<List<PropertyEntity>>((ref) {
  final authState = ref.watch(authStateProvider);

  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      final propertyRepository = ref.watch(propertyRepositoryProvider);
      return propertyRepository.getUserProperties(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// Single Property Stream Provider
final propertyProvider =
    StreamProvider.family<PropertyEntity?, String>((ref, propertyId) {
  final propertyRepository = ref.watch(propertyRepositoryProvider);
  return propertyRepository.getPropertyStream(propertyId);
});

// Property Controller Provider
final propertyControllerProvider =
    StateNotifierProvider<PropertyController, PropertyState>((ref) {
  final propertyRepository = ref.watch(propertyRepositoryProvider);
  return PropertyController(propertyRepository);
});

// Property State
class PropertyState {
  final bool isLoading;
  final String? error;
  final String? successMessage;
  final PropertyEntity? createdProperty;

  const PropertyState({
    this.isLoading = false,
    this.error,
    this.successMessage,
    this.createdProperty,
  });

  PropertyState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
    PropertyEntity? createdProperty,
  }) {
    return PropertyState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
      createdProperty: createdProperty,
    );
  }
}

// Property Controller
class PropertyController extends StateNotifier<PropertyState> {
  final PropertyRepository _propertyRepository;

  PropertyController(this._propertyRepository) : super(const PropertyState());

  // Create property
  Future<PropertyEntity?> createProperty({
    required String name,
    required String address,
    required String postcode,
    required int bedrooms,
    required String landlordId,
    required String landlordName,
    String? houseRules,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final property = await _propertyRepository.createProperty(
        name: name,
        address: address,
        postcode: postcode,
        bedrooms: bedrooms,
        landlordId: landlordId,
        landlordName: landlordName,
        houseRules: houseRules,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Property created successfully!',
        createdProperty: property,
      );

      return property;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  // Join property
  Future<PropertyEntity?> joinProperty({
    required String inviteCode,
    required String userId,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final property = await _propertyRepository.joinProperty(
        inviteCode: inviteCode,
        userId: userId,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Successfully joined ${property.name}!',
        createdProperty: property,
      );

      return property;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  // Update property
  Future<bool> updateProperty({
    required String propertyId,
    String? name,
    String? address,
    String? postcode,
    int? bedrooms,
    String? houseRules,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _propertyRepository.updateProperty(
        propertyId: propertyId,
        name: name,
        address: address,
        postcode: postcode,
        bedrooms: bedrooms,
        houseRules: houseRules,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Property updated successfully!',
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

  // Remove tenant
  Future<bool> removeTenant({
    required String propertyId,
    required String tenantId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _propertyRepository.removeTenant(
        propertyId: propertyId,
        tenantId: tenantId,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Tenant removed successfully!',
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

  // Delete property
  Future<bool> deleteProperty(String propertyId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _propertyRepository.deleteProperty(propertyId);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Property deleted successfully!',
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

  // Regenerate invite code
  Future<String?> regenerateInviteCode(String propertyId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final newCode =
          await _propertyRepository.regenerateInviteCode(propertyId);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Invite code regenerated!',
      );
      return newCode;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return null;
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
