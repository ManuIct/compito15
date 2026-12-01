import 'package:flutter/material.dart';

class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.fetchedAt, this.onRetry});

  final DateTime? fetchedAt;
  final VoidCallback? onRetry;

  String get _label {
    final date = fetchedAt;
    if (date == null) return 'Dati non aggiornati';

    final time =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    final now = DateTime.now();
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;

    return isToday
        ? 'Dati salvati oggi alle $time'
        : 'Dati salvati il ${date.day}/${date.month} alle $time';
  }

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: Theme.of(context).colorScheme.secondaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.cloud_off, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(_label)),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Riprova')),
          ],
        ),
      );
}
