import 'dart:convert';
import '../base/cache/cache_local_data_source.dart';
import 'home_remote_datasource.dart';

class HomeItem {
  const HomeItem(this.data);

  final Map<String, dynamic> data;

  factory HomeItem.fromJson(Map<String, dynamic> json) =>
      HomeItem(Map<String, dynamic>.unmodifiable(json));
}

class HomeSnapshot {
  const HomeSnapshot({
    required this.items,
    required this.fetchedAt,
    required this.isStale,
  });

  final List<HomeItem> items;
  final DateTime fetchedAt;
  final bool isStale;
}

class HomeRepository {
  HomeRepository({required this.remote, required this.local});

  final HomeRemoteDataSource remote;
  final CacheLocalDataSource local;

  static const _scope = 'home';

  Future<HomeSnapshot?> readCache() async {
    final cached = await local.readList(_scope);
    if (cached == null) return null;
    return HomeSnapshot(
      items: cached.payloads
          .map((payload) => HomeItem.fromJson(
                jsonDecode(payload) as Map<String, dynamic>,
              ))
          .toList(),
      fetchedAt: cached.fetchedAt,
      isStale: true,
    );
  }

  Future<HomeSnapshot> refresh() async {
    final raw = await remote.fetchHome();
    final items = raw
        .map((payload) => HomeItem.fromJson(
              jsonDecode(payload) as Map<String, dynamic>,
            ))
        .toList();
    await local.replaceList(_scope, raw);
    return HomeSnapshot(
      items: items,
      fetchedAt: DateTime.now(),
      isStale: false,
    );
  }
}
