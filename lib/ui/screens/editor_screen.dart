import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'dart:convert';
import '../../state/providers.dart';
import '../../models/note.dart';
import '../theme.dart';
import '../widgets/floating_toolbar.dart';
import '../widgets/glass_button.dart';
import '../../services/export_service.dart';

/// Note Editor Screen for Pinotes
/// Dark background with floating toolbar and collaboration features.
class EditorScreen extends ConsumerStatefulWidget {
  final String noteId;

  const EditorScreen({super.key, required this.noteId});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late TextEditingController _titleController;
  late QuillController _quillController;
  List<String> _tags = [];
  bool _showToolbar = true;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _quillController = QuillController.basic();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noteAsync = widget.noteId == 'new'
        ? const AsyncValue.data(null)
        : ref.watch(noteProvider(widget.noteId));

    return noteAsync.when(
      data: (note) => _buildEditor(note),
      loading: () => const Scaffold(
        backgroundColor: AppTheme.pureBlack,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.vibrantOrange),
        ),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppTheme.pureBlack,
        body: Center(child: Text('Error: $e', style: AppTheme.bodyLarge())),
      ),
    );
  }

  Widget _buildEditor(Note? note) {
    if (note != null && !_isLoaded) {
      _titleController.text = note.title;
      _tags = List.from(note.tags);

      Document doc;
      try {
        if (note.content.startsWith('[{"insert"')) {
          final json = jsonDecode(note.content);
          doc = Document.fromJson(json);
        } else {
          doc = Document()..insert(0, note.content);
        }
      } catch (_) {
        doc = Document()..insert(0, note.content);
      }
      _quillController = QuillController(
        document: doc,
        selection: const TextSelection.collapsed(offset: 0),
      );
      _isLoaded = true;
    }

    final isNewNote = widget.noteId == 'new';

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      body: Stack(
        children: [
          // Main Content
          SafeArea(
            child: Column(
              children: [
                // ============================================
                // HEADER
                // ============================================
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GlassIconButton(
                        onPressed: () => _saveAndPop(note, isNewNote),
                        icon: Icons.arrow_back,
                        radius: 12,
                      ),
                      GlassIconButton(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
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
                                  filter: ImageFilter.blur(
                                    sigmaX: 30,
                                    sigmaY: 30,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Center(
                                        child: Container(
                                          width: 40,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: AppTheme.white.withOpacity(
                                              0.2,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Text(
                                        'Note Options',
                                        style: AppTheme.headingLarge(),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 32),
                                      _buildGlassSheetItem(
                                        context,
                                        Icons.analytics_outlined,
                                        'Stats',
                                        () {
                                          Navigator.pop(context);
                                          // TODO: Show stats
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      if (note != null) ...[
                                        _buildGlassSheetItem(
                                          context,
                                          Icons.history,
                                          'Version History',
                                          () {
                                            Navigator.pop(context);
                                            context.push(
                                              '/versions/${note.id}',
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 12),
                                        _buildGlassSheetItem(
                                          context,
                                          Icons.delete_outline,
                                          'Delete Note',
                                          () async {
                                            Navigator.pop(context);
                                            await ref
                                                .read(notesProvider.notifier)
                                                .deleteNote(note.id);
                                            if (mounted) context.pop();
                                          },
                                          isDestructive: true,
                                        ),
                                      ],
                                      const SizedBox(height: 32),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        icon: Icons.more_horiz,
                        radius: 12,
                      ),
                    ],
                  ),
                ),

                // ============================================
                // CONTENT
                // ============================================
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        TextField(
                          controller: _titleController,
                          style: AppTheme.headingLarge(),
                          decoration: InputDecoration(
                            hintText: 'Note title...',
                            hintStyle: AppTheme.headingLarge(
                              color: AppTheme.greyText,
                            ),
                            border: InputBorder.none,
                          ),
                          maxLines: null,
                        ),

                        const SizedBox(height: 16),

                        // Meta row: Avatars + Share
                        // Tags Row
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ..._tags.map(
                              (tag) => InputChip(
                                label: Text('#$tag'),
                                onDeleted: () =>
                                    setState(() => _tags.remove(tag)),
                                backgroundColor: AppTheme.darkGreyPill,
                                labelStyle: AppTheme.caption(),
                                deleteIconColor: AppTheme.greyText,
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                final result = await showDialog<String>(
                                  context: context,
                                  builder: (context) {
                                    final controller = TextEditingController();
                                    return AlertDialog(
                                      title: const Text('Add Tag'),
                                      content: TextField(
                                        controller: controller,
                                        autofocus: true,
                                        decoration: const InputDecoration(
                                          hintText: 'Tag name (e.g. work)',
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            context,
                                            controller.text,
                                          ),
                                          child: const Text('Add'),
                                        ),
                                      ],
                                    );
                                  },
                                );
                                if (result != null &&
                                    result.isNotEmpty &&
                                    !_tags.contains(result)) {
                                  setState(() => _tags.add(result));
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: AppTheme.liquidGlassDecoration(
                                  radius: 12,
                                  color: AppTheme.vibrantOrange.withOpacity(
                                    0.2,
                                  ),
                                ),
                                child: Text(
                                  '+ Add Tag',
                                  style: AppTheme.caption(
                                    color: AppTheme.vibrantOrange,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GlassIconButton(
                              onPressed: () {
                                if (note != null) {
                                  _showShareMenu(context, note);
                                } else {
                                  // For unsaved new note, create a temporary one
                                  final tempNote = Note(
                                    title: _titleController.text,
                                    content: jsonEncode(
                                      _quillController.document
                                          .toDelta()
                                          .toJson(),
                                    ),
                                    tags: _tags,
                                  );
                                  _showShareMenu(context, tempNote);
                                }
                              },
                              icon: Icons.ios_share,
                              radius: 12,
                              size: 20,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Subheading
                        Text(
                          'What to discuss',
                          style: AppTheme.headingMedium(),
                        ),

                        const SizedBox(height: 8),

                        // Cursor indicator (decorative)
                        Container(
                          width: 3,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.pinkAccent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Content TextField
                        // Content QuillEditor
                        QuillEditor.basic(controller: _quillController),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ============================================
          // FLOATING TOOLBAR
          // ============================================
          if (_showToolbar)
            Positioned(
              left: 20,
              right: 20,
              bottom: 100,
              child: _buildFloatingToolbar(),
            ),

          // ============================================
          // BOTTOM TODO DOCK
          // ============================================
          Positioned(left: 0, right: 0, bottom: 0, child: _buildBottomDock()),
        ],
      ),
    );
  }

  Widget _buildFloatingToolbar() {
    return FloatingRichToolbar(
      controller: _quillController,
      onInsertTable: () => _showToast('Tables coming soon'),
      onInsertImage: () => _showToast('Image upload coming soon'),
      onDraw: () => _showToast('Canvas coming soon'),
      onSignature: () => _showToast('Signature coming soon'),
      onUpload: () => _showToast('Cloud upload coming soon'),
      onDownload: () => _showToast('Download coming soon'),
    );
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 1)),
    );
  }

  Future<void> _runAIAction() async {
    final text = _quillController.document.toPlainText();
    if (text.trim().isEmpty) {
      _showToast('Write something first!');
      return;
    }

    _showToast('AI is thinking...');
    try {
      final aiService = ref.read(aiServiceProvider);
      final summary = await aiService.summarize(text);

      if (mounted) {
        showModalBottomSheet(
          context: context,
          backgroundColor: AppTheme.darkSurface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Summary', style: AppTheme.headingMedium()),
                const SizedBox(height: 12),
                Text(summary, style: AppTheme.bodyMedium()),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.vibrantOrange,
                  ),
                  child: const Center(child: Text('Got it')),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      _showToast('AI Error: $e');
    }
  }

  void _showShareMenu(BuildContext context, Note note) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Share & Export', style: AppTheme.headingMedium()),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.share, color: AppTheme.vibrantOrange),
              title: const Text('Share to Apps (Social, Mail, etc.)'),
              onTap: () {
                Navigator.pop(context);
                ExportService.shareToApps(note);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.picture_as_pdf,
                color: AppTheme.vibrantOrange,
              ),
              title: const Text('Export as PDF'),
              onTap: () {
                Navigator.pop(context);
                ExportService.exportAsPDF(note);
              },
            ),
            ListTile(
              leading: const Icon(Icons.article, color: AppTheme.vibrantOrange),
              title: const Text('Export as Word (.doc)'),
              onTap: () {
                Navigator.pop(context);
                ExportService.exportAsDOC(note);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.description,
                color: AppTheme.vibrantOrange,
              ),
              title: const Text('Copy as Markdown'),
              onTap: () {
                Navigator.pop(context);
                final md = ExportService.formatAsMarkdown(note);
                Clipboard.setData(ClipboardData(text: md));
                _showToast('Markdown copied to clipboard');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomDock() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('To-Do List', style: AppTheme.headingSmall()),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.vibrantOrange,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 14,
                          color: AppTheme.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'First Meet',
                        style: AppTheme.bodyMedium(color: AppTheme.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // AI/Magic button
            GestureDetector(
              onTap: _runAIAction,
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppTheme.vibrantOrange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome, color: AppTheme.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveAndPop(Note? existingNote, bool isNew) async {
    final title = _titleController.text.trim();
    // Save as JSON encoded Delta for rich text
    final content = jsonEncode(_quillController.document.toDelta().toJson());

    if (title.isEmpty && content.isEmpty) {
      context.pop();
      return;
    }

    final note = Note(
      id: isNew
          ? DateTime.now().millisecondsSinceEpoch.toString()
          : existingNote!.id,
      title: title.isEmpty ? 'Untitled' : title,
      content: content,
      createdAt: existingNote?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      tags: _tags,
      isArchived: existingNote?.isArchived ?? false,
      isFavorite: existingNote?.isFavorite ?? false,
      isDeleted: existingNote?.isDeleted ?? false,
      isEncrypted: existingNote?.isEncrypted ?? false,
      type: existingNote?.type ?? NoteType.text,
    );

    await ref.read(notesProvider.notifier).saveNote(note);
    if (mounted) context.pop();
  }

  Widget _buildGlassSheetItem(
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
