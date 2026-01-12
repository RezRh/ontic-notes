import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme.dart';
import '../../models/note.dart';
import '../../state/providers.dart';
import '../../services/export_service.dart';

/// Export Options Screen for Ontic Notes
/// Supports Markdown, JSON, and Plain Text export.
class ExportScreen extends ConsumerWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.pureBlack,
        title: Text('Export Notes', style: AppTheme.headingMedium()),
      ),
      body: notesAsync.when(
        data: (notes) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Export ${notes.length} notes',
                style: AppTheme.headingSmall(),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose an export format below. Content will be copied to your clipboard.',
                style: AppTheme.bodyMedium(color: AppTheme.greyText),
              ),
              const SizedBox(height: 32),

              _buildExportOption(
                context,
                icon: Icons.description,
                title: 'Markdown (.md)',
                subtitle: 'Best for Obsidian, Notion, or other note apps',
                onTap: () => _exportAsMarkdown(context, notes),
              ),

              _buildExportOption(
                context,
                icon: Icons.code,
                title: 'JSON',
                subtitle: 'Full data backup with all metadata',
                onTap: () => _exportAsJSON(context, notes),
              ),

              _buildExportOption(
                context,
                icon: Icons.text_fields,
                title: 'Plain Text',
                subtitle: 'Simple text format for universal compatibility',
                onTap: () {
                  final buffer = StringBuffer();
                  for (var n in notes)
                    buffer.writeln(
                      '== ${n.title} ==\n${ExportService.getPlainText(n.content)}\n',
                    );
                  _copyToClipboard(context, buffer.toString(), 'Plain Text');
                },
              ),

              _buildExportOption(
                context,
                icon: Icons.picture_as_pdf,
                title: 'PDF Document',
                subtitle: 'Professional document format for printing',
                onTap: () async {
                  for (var n in notes) await ExportService.exportAsPDF(n);
                },
              ),

              _buildExportOption(
                context,
                icon: Icons.article,
                title: 'Word Document (.doc)',
                subtitle: 'Editable document format for MS Word',
                onTap: () async {
                  for (var n in notes) await ExportService.exportAsDOC(n);
                },
              ),

              const Spacer(),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppTheme.greyText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Exports are copied to clipboard. Paste into a file to save.',
                        style: AppTheme.caption(color: AppTheme.greyText),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildExportOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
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
          child: Icon(icon, color: AppTheme.vibrantOrange),
        ),
        title: Text(title, style: AppTheme.headingSmall()),
        subtitle: Text(
          subtitle,
          style: AppTheme.caption(color: AppTheme.greyText),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.greyText),
        onTap: onTap,
      ),
    );
  }

  void _exportAsMarkdown(BuildContext context, List<Note> notes) {
    final buffer = StringBuffer();
    for (var note in notes) {
      buffer.writeln(ExportService.formatAsMarkdown(note));
      buffer.writeln('\n---\n');
    }
    _copyToClipboard(context, buffer.toString(), 'Markdown');
  }

  void _exportAsJSON(BuildContext context, List<Note> notes) {
    final jsonData = notes.map((n) => n.toMap()).toList();
    final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);
    _copyToClipboard(context, jsonString, 'JSON');
  }

  void _copyToClipboard(BuildContext context, String content, String format) {
    Clipboard.setData(ClipboardData(text: content));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$format export copied to clipboard!'),
        backgroundColor: AppTheme.vibrantOrange,
      ),
    );
  }
}
