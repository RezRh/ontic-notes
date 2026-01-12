import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../../models/note.dart';
import '../../models/template.dart';
import '../../state/providers.dart';

/// Template Picker Screen
/// Shows all available templates for creating new notes.
class TemplatePickerScreen extends ConsumerWidget {
  const TemplatePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.pureBlack,
        title: Text('Choose a Template', style: AppTheme.headingMedium()),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: NoteTemplate.defaults.length,
        itemBuilder: (context, index) {
          final template = NoteTemplate.defaults[index];
          return _buildTemplateCard(context, ref, template);
        },
      ),
    );
  }

  Widget _buildTemplateCard(
    BuildContext context,
    WidgetRef ref,
    NoteTemplate template,
  ) {
    return Card(
      color: AppTheme.darkSurface,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.vibrantOrange.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(template.icon, style: const TextStyle(fontSize: 24)),
          ),
        ),
        title: Text(template.name, style: AppTheme.headingSmall()),
        subtitle: template.defaultTags.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 6,
                  children: template.defaultTags
                      .map(
                        (tag) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.darkGreyPill,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('#$tag', style: AppTheme.caption()),
                        ),
                      )
                      .toList(),
                ),
              )
            : null,
        trailing: const Icon(Icons.chevron_right, color: AppTheme.greyText),
        onTap: () => _createNoteFromTemplate(context, ref, template),
      ),
    );
  }

  Future<void> _createNoteFromTemplate(
    BuildContext context,
    WidgetRef ref,
    NoteTemplate template,
  ) async {
    // Replace [Today's Date] with actual date
    final today = DateTime.now();
    final dateString = '${today.day}/${today.month}/${today.year}';
    final content = template.structure.replaceAll("[Today's Date]", dateString);

    final newNote = Note(
      title: template.name == 'Blank Note' ? '' : template.name,
      content: content,
      tags: template.defaultTags,
    );

    await ref.read(notesProvider.notifier).addNote(newNote);

    if (context.mounted) {
      context.go('/note/${newNote.id}');
    }
  }
}
