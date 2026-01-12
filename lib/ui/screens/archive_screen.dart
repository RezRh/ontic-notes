import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme.dart';
import '../../models/note.dart';
import '../../state/providers.dart';

/// Archive Screen - Shows archived notes
class ArchiveScreen extends ConsumerWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.pureBlack,
        title: Text('Archived Notes', style: AppTheme.headingMedium()),
      ),
      body: notesAsync.when(
        data: (notes) {
          final archivedNotes = notes.where((n) => n.isArchived).toList();

          if (archivedNotes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.archive_outlined,
                    size: 64,
                    color: AppTheme.greyText.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No archived notes',
                    style: AppTheme.bodyLarge(color: AppTheme.greyText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Swipe left on a note to archive it',
                    style: AppTheme.caption(color: AppTheme.greyText),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: archivedNotes.length,
            itemBuilder: (context, index) {
              final note = archivedNotes[index];
              return _buildArchivedNoteCard(context, ref, note);
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.vibrantOrange),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildArchivedNoteCard(
    BuildContext context,
    WidgetRef ref,
    Note note,
  ) {
    return Dismissible(
      key: Key(note.id),
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.unarchive, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_forever, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Unarchive
          final updated = note.copyWith(isArchived: false);
          await ref.read(notesProvider.notifier).saveNote(updated);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Note restored')));
          return false;
        } else {
          // Delete permanently
          return await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Delete Permanently?'),
              content: const Text('This cannot be undone.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text(
                    'Delete',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          );
        }
      },
      onDismissed: (direction) async {
        if (direction == DismissDirection.endToStart) {
          await ref.read(notesProvider.notifier).deleteNote(note.id);
        }
      },
      child: Card(
        color: AppTheme.darkSurface,
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          title: Text(
            note.title.isEmpty ? 'Untitled' : note.title,
            style: AppTheme.headingSmall(),
          ),
          subtitle: Text(
            note.content,
            style: AppTheme.caption(color: AppTheme.greyText),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(
            Icons.archive,
            color: AppTheme.greyText,
            size: 20,
          ),
        ),
      ),
    );
  }
}
