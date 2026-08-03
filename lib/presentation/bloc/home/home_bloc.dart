import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entity/user_entity.dart';
import '../../../domain/usecase/get_home_users.dart';
import '../../../core/services/local_storage_service.dart';
import 'package:hive/hive.dart';
import '../../../injection/locator.dart';

enum HomeStatus { initial, loading, loaded, error, empty }

class HomeState {
  final HomeStatus status;
  final List<UserEntity> rawUsers; // Complete un-filtered API pool
  final List<UserEntity> users;    // Filtered pool displayed in swiping deck
  final int currentIndex;
  final List<int> swipeHistory;
  final Map<String, dynamic> activeFilters;
  final String? errorMessage;
  final bool isBoostActive;
  final String? boostRemaining;

  HomeState({
    required this.status,
    required this.rawUsers,
    required this.users,
    required this.currentIndex,
    required this.swipeHistory,
    required this.activeFilters,
    this.errorMessage,
    required this.isBoostActive,
    this.boostRemaining,
  });

  factory HomeState.initial() {
    final storage = locator<LocalStorageService>();
    return HomeState(
      status: HomeStatus.initial,
      rawUsers: const [],
      users: const [],
      currentIndex: 0,
      swipeHistory: const [],
      activeFilters: storage.getFilters(),
      isBoostActive: storage.isBoostActive(),
      boostRemaining: storage.getBoostRemaining(),
    );
  }

  HomeState copyWith({
    HomeStatus? status,
    List<UserEntity>? rawUsers,
    List<UserEntity>? users,
    int? currentIndex,
    List<int>? swipeHistory,
    Map<String, dynamic>? activeFilters,
    String? errorMessage,
    bool? isBoostActive,
    String? boostRemaining,
  }) {
    return HomeState(
      status: status ?? this.status,
      rawUsers: rawUsers ?? this.rawUsers,
      users: users ?? this.users,
      currentIndex: currentIndex ?? this.currentIndex,
      swipeHistory: swipeHistory ?? this.swipeHistory,
      activeFilters: activeFilters ?? this.activeFilters,
      errorMessage: errorMessage ?? this.errorMessage,
      isBoostActive: isBoostActive ?? this.isBoostActive,
      boostRemaining: boostRemaining ?? this.boostRemaining,
    );
  }
}

abstract class HomeEvent {}

class FetchHomeUsers extends HomeEvent {}

class RefreshHomeUsers extends HomeEvent {}

class ApplyFilters extends HomeEvent {
  final Map<String, dynamic> filters;
  ApplyFilters({required this.filters});
}

class SwipeCard extends HomeEvent {
  final bool isLike;
  final String userId;
  SwipeCard({required this.isLike, required this.userId});
}

class RewindCard extends HomeEvent {}

class ToggleBoost extends HomeEvent {}

class UpdateBoostTimer extends HomeEvent {}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetHomeUsers getHomeUsers;
  final LocalStorageService _storage = locator<LocalStorageService>();

  HomeBloc({required this.getHomeUsers}) : super(HomeState.initial()) {
    on<FetchHomeUsers>(_onFetchHomeUsers);
    on<RefreshHomeUsers>(_onRefreshHomeUsers);
    on<ApplyFilters>(_onApplyFilters);
    on<SwipeCard>(_onSwipeCard);
    on<RewindCard>(_onRewindCard);
    on<ToggleBoost>(_onToggleBoost);
    on<UpdateBoostTimer>(_onUpdateBoostTimer);
  }

  Future<void> _onFetchHomeUsers(FetchHomeUsers event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final users = await getHomeUsers(count: 20);
      _processUsersAndEmit(users, emit);
    } catch (e) {
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onRefreshHomeUsers(RefreshHomeUsers event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      await _storage.clearSwipes(); // Clear swiped memory on pull-to-refresh
      final users = await getHomeUsers(count: 20);
      _processUsersAndEmit(users, emit);
    } catch (e) {
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onApplyFilters(ApplyFilters event, Emitter<HomeState> emit) {
    _storage.saveFilters(event.filters);
    emit(state.copyWith(activeFilters: event.filters));
    // Re-filter currently loaded raw users
    _processUsersAndEmit(state.rawUsers, emit);
  }

  void _onSwipeCard(SwipeCard event, Emitter<HomeState> emit) {
    _storage.saveSwipedId(event.userId);

    final nextIndex = state.currentIndex + 1;
    final updatedHistory = List<int>.from(state.swipeHistory)..add(state.currentIndex);

    if (nextIndex >= state.users.length) {
      emit(state.copyWith(
        status: HomeStatus.empty,
        currentIndex: nextIndex,
        swipeHistory: updatedHistory,
      ));
    } else {
      emit(state.copyWith(
        currentIndex: nextIndex,
        swipeHistory: updatedHistory,
      ));
    }
  }

  void _onRewindCard(RewindCard event, Emitter<HomeState> emit) {
    if (state.swipeHistory.isEmpty) return;

    final updatedHistory = List<int>.from(state.swipeHistory);
    final previousIndex = updatedHistory.removeLast();

    // Remove the swiped history from DB for this user
    final swipedIds = _storage.getSwipedIds();
    if (swipedIds.isNotEmpty) {
      final lastSwipedId = state.users[previousIndex].id;
      swipedIds.remove(lastSwipedId);
      // Wait, we can rewrite the list inside DB
      Hive.box('swipes').put('swiped_ids', swipedIds);
    }

    emit(state.copyWith(
      status: HomeStatus.loaded,
      currentIndex: previousIndex,
      swipeHistory: updatedHistory,
    ));
  }

  void _onToggleBoost(ToggleBoost event, Emitter<HomeState> emit) {
    final currentlyActive = _storage.isBoostActive();
    _storage.setBoostActive(!currentlyActive);

    emit(state.copyWith(
      isBoostActive: !currentlyActive,
      boostRemaining: !currentlyActive ? "30:00" : null,
    ));
  }

  void _onUpdateBoostTimer(UpdateBoostTimer event, Emitter<HomeState> emit) {
    emit(state.copyWith(
      isBoostActive: _storage.isBoostActive(),
      boostRemaining: _storage.getBoostRemaining(),
    ));
  }

  // Core filter logic executing matching checks
  void _processUsersAndEmit(List<UserEntity> rawList, Emitter<HomeState> emit) {
    final swipedIds = _storage.getSwipedIds();
    final filters = state.activeFilters;

    final genderFilter = filters['gender'] as String? ?? 'All';
    final minAge = (filters['minAge'] as num? ?? 18).toDouble();
    final maxAge = (filters['maxAge'] as num? ?? 50).toDouble();
    final maxDistance = (filters['maxDistance'] as num? ?? 15).toDouble();

    // 1. Filter out swiped users
    var filtered = rawList.where((user) => !swipedIds.contains(user.id)).toList();

    // 2. Filter by Gender
    if (genderFilter != 'All') {
      filtered = filtered.where((user) {
        return user.gender.toLowerCase() == genderFilter.toLowerCase();
      }).toList();
    }

    // 3. Filter by Age
    filtered = filtered.where((user) {
      return user.age >= minAge && user.age <= maxAge;
    }).toList();

    // 4. Filter by Distance
    filtered = filtered.where((user) {
      return user.distanceKm <= maxDistance;
    }).toList();

    if (filtered.isEmpty) {
      emit(state.copyWith(
        status: HomeStatus.empty,
        rawUsers: rawList,
        users: filtered,
        currentIndex: 0,
        swipeHistory: [],
      ));
    } else {
      emit(state.copyWith(
        status: HomeStatus.loaded,
        rawUsers: rawList,
        users: filtered,
        currentIndex: 0,
        swipeHistory: [],
      ));
    }
  }
}
