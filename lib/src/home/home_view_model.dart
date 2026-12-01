import 'package:compito15/src/home/home_remote_datasource.dart';
import 'package:compito15/src/home/home_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../base/cache/cache_local_data_source.dart';

class HomeState {
  const HomeState({
    this.items = const [],
    this.isLoading = false,
    this.isStale = false,
    this.fetchedAt,
    this.error,
  });

  final List<HomeItem> items;
  final bool isLoading;
  final bool isStale;
  final DateTime? fetchedAt;
  final String? error;
}

class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() {
    Future.microtask(load);
    return const HomeState(isLoading: true);
  }

  Future<void> load() async {
    final repo = ref.read(homeRepositoryProvider);
    state = HomeState(
      items: state.items,
      isLoading: true,
      isStale: state.isStale,
      fetchedAt: state.fetchedAt,
    );

    try {
      final cached = await repo.readCache();
      if (cached != null) {
        state = HomeState(
          items: cached.items,
          isStale: true,
          fetchedAt: cached.fetchedAt,
          isLoading: true,
        );
      }
    } catch (e, s) {
      // Cache failure should not prevent a network refresh.
      debugPrint('lettura cache home fallita: $e\n$s');
    }

    try {
      final fresh = await repo.refresh();
      state = HomeState(items: fresh.items, fetchedAt: fresh.fetchedAt);
    } catch (e, s) {
      debugPrint('refresh home fallito: $e\n$s');

      state = HomeState(
        items: state.items,
        isStale: state.items.isNotEmpty,
        fetchedAt: state.fetchedAt,
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

final databaseProvider = Provider<Database>((ref) {
  throw StateError('databaseProvider must be overridden with the app Database');
});

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>(
  (ref) => OfflineHomeRemoteDataSource(),
);

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepository(
    remote: ref.watch(homeRemoteDataSourceProvider),
    local: CacheLocalDataSource(ref.watch(databaseProvider)),
  ),
);

final homeViewModelProvider = NotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);
