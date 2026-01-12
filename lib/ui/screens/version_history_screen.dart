import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme.dart';
import '../../models/note_version.dart';
import '../../state/providers.dart';
import 'package:intl/intl.dart';

class VersionHistoryScreen extends ConsumerStatefulWidget {
  final String noteId;

  const VersionHistoryScreen({super.key, required this.noteId});

  @override
  ConsumerState<VersionHistoryScreen> createState() =>
      _VersionHistoryScreenState();
}

class _VersionHistoryScreenState extends ConsumerState<VersionHistoryScreen> {
  List<NoteVersion> _versions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVersions();
  }

  Future<void> _loadVersions() async {
    final storage = ref.read(storageServiceProvider);
    final versions = await storage.getNoteVersions(widget.noteId);
    if (mounted) {
      setState(() {
        _versions = versions;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        title: Text('Version History', style: AppTheme.headingMedium()),
        backgroundColor: AppTheme.pureBlack,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.vibrantOrange),
            )
          : _versions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: AppTheme.greyText.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No previous versions',
                    style: AppTheme.bodyLarge(color: AppTheme.greyText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Edit the note to create history',
                    style: AppTheme.caption(color: AppTheme.greyText),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _versions.length,
              itemBuilder: (context, index) {
                final version = _versions[index];
                return Card(
                  color: AppTheme.darkSurface,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    title: Text(
                      'Version ${version.versionNumber}',
                      style: AppTheme.headingSmall(),
                    ),
                    subtitle: Text(
                      DateFormat.yMMMd().add_jm().format(version.timestamp),
                      style: AppTheme.caption(color: AppTheme.greyText),
                    ),
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: AppTheme.pureBlack.withOpacity(0.3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Title: ${version.title}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              version.content,
                              style: AppTheme.bodyMedium(
                                color: AppTheme.greyText,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Restore Button could go here
                            ElevatedButton.icon(
                              onPressed: () {
                                // TODO: Implement restore
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Restore not implemented yet',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.restore),
                              label: const Text('Restore this version'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.vibrantOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
