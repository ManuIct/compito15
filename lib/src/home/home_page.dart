import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../base/widgets/stale_banner.dart';
import 'home_view_model.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final viewModel = ref.read(homeViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Column(
        children: [
          if (state.isStale)
            StaleBanner(
              fetchedAt: state.fetchedAt,
              onRetry: state.isLoading ? null : viewModel.load,
            ),
          Expanded(
            child: state.items.isEmpty
                ? _EmptyHome(
                    isLoading: state.isLoading,
                    error: state.error,
                    onRetry: viewModel.load,
                  )
                : RefreshIndicator(
                    onRefresh: viewModel.load,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: state.items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = state.items[index];
                        final text = item.data.entries
                            .map((entry) => '${entry.key}: ${entry.value}')
                            .join('\n');
                        return Card(
                          child: ListTile(
                            title: Text(
                              text.isEmpty ? 'Elemento ${index + 1}' : text,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
          if (state.error != null && state.items.isNotEmpty)
            MaterialBanner(
              content: Text('Aggiornamento non riuscito: ${state.error}'),
              actions: [
                TextButton(
                  onPressed: state.isLoading ? null : viewModel.load,
                  child: const Text('Riprova'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EmptyHome extends StatelessWidget {
  const _EmptyHome({
    required this.isLoading,
    required this.error,
    required this.onRetry,
  });

  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error == null
                  ? 'Nessun dato disponibile.'
                  : 'Caricamento non riuscito: $error',
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Riprova')),
          ],
        ),
      ),
    );
  }
}
