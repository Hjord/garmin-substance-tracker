import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_substance_tracker/providers/substance_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(entriesProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: entriesAsync.when(
          data: (entries) => ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            itemCount: entries.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: 12.0),
                  child: Text(
                    'History',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }
              final entry = entries[index - 1];
              final date = DateTime.fromMillisecondsSinceEpoch(entry.timestamp * 1000);
              return Card(
                color: Colors.grey[900],
                child: ListTile(
                  dense: true,
                  title: Text(entry.name ?? 'Unknown'),
                  subtitle: Text(
                    '${DateFormat('HH:mm (dd/MM)').format(date)} - ${entry.amount.toStringAsFixed(1)}',
                  ),
                ),
              );
            },
          ),
          loading: () => const CircularProgressIndicator(),
          error: (err, stack) => Text('Error: $err'),
        ),
      ),
    );
  }
}
