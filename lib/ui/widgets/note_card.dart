import 'package:flutter/material.dart';
import 'dart:ui';
import 'glass_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/note.dart';
import '../../state/providers.dart';
import '../theme.dart';
import '../../services/export_service.dart';

/// Dark Note Card for Pinotes
/// Dark surface background with orange accents for completed items.
class NoteCard extends ConsumerWidget {
  final Note note;
  final VoidCallback onTap;

  const NoteCard({super.key, required this.note, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine if this is a to-do list card
    final isTodoList =
        note.content.contains('•') ||
        note.content.contains('☐') ||
        note.content.contains('☑') ||
        note.title.toLowerCase().contains('to-do');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppTheme.liquidGlassDecoration(
          radius: AppTheme.radiusMedium,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    style: AppTheme.headingSmall(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GlassIconButton(
                  icon: Icons.more_horiz,
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (context) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 32,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.pureBlack.withOpacity(0.7),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildGlassAction(
                                  context,
                                  note.isFavorite
                                      ? Icons.push_pin_outlined
                                      : Icons.push_pin,
                                  note.isFavorite ? 'Unpin Note' : 'Pin Note',
                                  () async {
                                    final updated = note.copyWith(
                                      isFavorite: !note.isFavorite,
                                    );
                                    await ref
                                        .read(notesProvider.notifier)
                                        .saveNote(updated);
                                    Navigator.pop(context);
                                  },
                                ),
                                const SizedBox(height: 12),
                                _buildGlassAction(
                                  context,
                                  Icons.share,
                                  'Share Note',
                                  () {
                                    Navigator.pop(context);
                                    ExportService.showShareSheet(context, note);
                                  },
                                ),
                                const SizedBox(height: 12),
                                _buildGlassAction(
                                  context,
                                  Icons.delete_outline,
                                  'Delete Note',
                                  () async {
                                    await ref
                                        .read(notesProvider.notifier)
                                        .deleteNote(note.id);
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Note deleted'),
                                      ),
                                    );
                                  },
                                  isDestructive: true,
                                ),
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  size: 20,
                  radius: 12,
                  color: Colors.transparent,
                  hasBorder: false,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Content
            if (isTodoList) _buildTodoList() else _buildTextPreview(),

            const SizedBox(height: 16),

            // Footer: Date + Pin
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDate(note.createdAt), style: AppTheme.caption()),
                if (note.isFavorite)
                  const Icon(
                    Icons.push_pin,
                    color: AppTheme.greyText,
                    size: 14,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodoList() {
    // Parse content for todo items
    final lines = note.content.split('\n').take(3).toList();

    return Column(
      children: lines.asMap().entries.map((entry) {
        final index = entry.key;
        final line = entry.value
            .replaceAll('•', '')
            .replaceAll('☐', '')
            .replaceAll('☑', '')
            .trim();
        final isChecked = index == 0; // First item checked for demo

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isChecked
                      ? AppTheme.vibrantOrange
                      : Colors.transparent,
                  border: Border.all(
                    color: isChecked
                        ? AppTheme.vibrantOrange
                        : AppTheme.greyText,
                    width: 2,
                  ),
                ),
                child: isChecked
                    ? const Icon(Icons.check, size: 12, color: AppTheme.white)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  line.isEmpty ? 'Task ${index + 1}' : line,
                  style: AppTheme.bodyMedium(
                    color: isChecked ? AppTheme.white : AppTheme.greyText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTextPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar if it's a team note
        if (note.tags.contains('work') || note.tags.contains('team'))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.vibrantOrange,
                  ),
                  child: ClipOval(
                    child: Image.network(
                      'https://i.pravatar.cc/48?img=20',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.person,
                        size: 14,
                        color: AppTheme.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Team Member',
                  style: AppTheme.caption(color: AppTheme.white),
                ),
              ],
            ),
          ),

        Text(
          note.content,
          style: AppTheme.bodyMedium(),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year.toString().substring(2)}';
  }

  Widget _buildGlassAction(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: AppTheme.liquidGlassDecoration(radius: 20),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? Colors.redAccent : AppTheme.vibrantOrange,
              size: 24,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: AppTheme.bodyLarge(
                color: isDestructive ? Colors.redAccent : AppTheme.white,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right,
              color: AppTheme.white.withOpacity(0.3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
