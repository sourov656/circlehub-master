import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/admin_moderation_provider.dart';

class ContentModerationPage extends ConsumerWidget {
  const ContentModerationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moderationAsync = ref.watch(adminModerationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Content Moderation'),
      ),
      body: moderationAsync.when(
        data: (items) => RefreshIndicator(
          onRefresh: () async => ref.read(adminModerationProvider.notifier).getItems(),
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    ListTile(
                      leading: item.images != null && item.images!.isNotEmpty
                          ? Image.network(item.images![0],
                              width: 50, height: 50, fit: BoxFit.cover)
                          : const Icon(Icons.image_not_supported),
                      title: Text(item.title),
                      subtitle: Text('Status: ${item.status} • Type: ${item.type}'),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ButtonBar(
                      children: [
                        TextButton(
                          onPressed: () => ref
                              .read(adminModerationProvider.notifier)
                              .moderateItem(item.id, 'hide'),
                          child: const Text('HIDE'),
                        ),
                        TextButton(
                          onPressed: () => ref
                              .read(adminModerationProvider.notifier)
                              .moderateItem(item.id, 'delete'),
                          child: const Text('DELETE',
                              style: TextStyle(color: Colors.red)),
                        ),
                        ElevatedButton(
                          onPressed: () => ref
                              .read(adminModerationProvider.notifier)
                              .moderateItem(item.id, 'approve'),
                          child: const Text('APPROVE'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
