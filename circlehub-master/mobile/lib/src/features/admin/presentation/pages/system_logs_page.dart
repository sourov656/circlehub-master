import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/admin_logs_provider.dart';

class SystemLogsPage extends ConsumerWidget {
  const SystemLogsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(adminLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Logs'),
      ),
      body: logsAsync.when(
        data: (logs) => ListView.separated(
          itemCount: logs.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final log = logs[index];
            return ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.history),
              ),
              title: Text(log.action),
              subtitle: Text('By ${log.adminName} on ${log.target}'),
              trailing: Text(
                DateFormat('MMM d, HH:mm').format(log.timestamp),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
