import 'package:go_router/go_router.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/providers.dart';
import '../../services/local_llm_service.dart';
import '../theme.dart';
import '../widgets/glass_button.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final Map<String, double> _downloadProgress = {}; // ModelName -> 0.0 to 1.0
  List<String> _downloadedModels = []; // List of filenames on disk

  @override
  void initState() {
    super.initState();
    _checkDownloadedModels();
  }

  Future<void> _checkDownloadedModels() async {
    final service = LocalLLMService();
    final downloaded = <String>[];

    // Check embedded models
    for (var key in LocalLLMService.downloadableModels.keys) {
      final url = LocalLLMService.downloadableModels[key]!;
      final filename = url.split('/').last;
      if (await service.isModelDownloaded(filename)) {
        downloaded.add(key);
      }
    }
    if (mounted) {
      setState(() => _downloadedModels = downloaded);
    }
  }

  Future<void> _downloadModel(String key) async {
    final service = LocalLLMService();
    // Get filename from URL
    final url = LocalLLMService.downloadableModels[key]!;
    final filename = url.split('/').last;

    setState(() {
      _downloadProgress[key] = 0.0;
    });

    try {
      await for (final progress in service.downloadModel(key, filename)) {
        if (mounted) {
          setState(() {
            _downloadProgress[key] = progress;
          });
        }
      }
      if (mounted) {
        setState(() {
          _downloadProgress.remove(key);
          if (!_downloadedModels.contains(key)) _downloadedModels.add(key);

          // Auto-select this model
          ref.read(aiSettingsProvider.notifier).setEmbeddedModel(filename);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Successfully installed $key')),
          );
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _downloadProgress.remove(key));
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to download $key: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(aiSettingsProvider);
    final notifier = ref.read(aiSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(color: Colors.transparent),
          ),
        ),
        title: Text('Settings', style: AppTheme.headingLarge()),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GlassIconButton(
            icon: Icons.arrow_back,
            onPressed: () => context.pop(),
            radius: 12,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 0. General Settings
          _buildSettingsGroup('General', [
            _buildSwitchSetting(
              'Dark Mode',
              ref.watch(appSettingsProvider).isDarkMode,
              (val) => ref.read(appSettingsProvider.notifier).toggleTheme(),
            ),
            _buildSliderSetting(
              'Font Size',
              ref.watch(appSettingsProvider).fontSize,
              12.0,
              24.0,
              (val) => ref.read(appSettingsProvider.notifier).setFontSize(val),
            ),
          ]),
          const SizedBox(height: 24),

          // Data Management
          _buildSettingsGroup('Data & Storage', [
            _buildNavigationSetting(
              Icons.archive_outlined,
              'Archived Notes',
              () => context.push('/archive'),
            ),
            _buildNavigationSetting(
              Icons.file_upload_outlined,
              'Export Notes',
              () => context.push('/export'),
              subtitle: 'Markdown, JSON, Plain Text',
            ),
          ]),
          const SizedBox(height: 24),

          // 1. Backend Selection
          _buildSettingsGroup('AI Backend', [
            _buildBackendSelector(settings, notifier),
          ]),
          const SizedBox(height: 24),

          // 2. Configuration Areas
          if (settings.backend == AIBackend.ollama)
            _buildSettingsGroup('Ollama Config', [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  "Connects to localhost:11434. Ensure Ollama is running.",
                  textAlign: TextAlign.center,
                ),
              ),
            ])
          else if (settings.backend == AIBackend.embedded)
            _buildEmbeddedSection(settings, notifier),

          const SizedBox(height: 40),
          _buildSettingsGroup('Danger Zone', [
            const SizedBox(height: 8),
            GlassButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: AppTheme.darkSurface,
                    title: Text(
                      'Clear All Data?',
                      style: AppTheme.headingSmall(),
                    ),
                    content: Text(
                      'This will permanently delete all local notes. This action cannot be undone.',
                      style: AppTheme.bodyMedium(),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Delete All',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  final notes = ref.read(notesProvider).asData?.value ?? [];
                  for (var note in notes) {
                    await ref.read(notesProvider.notifier).deleteNote(note.id);
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All data cleared')),
                    );
                  }
                }
              },
              color: Colors.red.withOpacity(0.3),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.delete_forever, color: AppTheme.white, size: 20),
                  SizedBox(width: 8),
                  const Text('Clear All Notes'),
                ],
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildEmbeddedSection(
    AISettings settings,
    AISettingsNotifier notifier,
  ) {
    return _buildSettingsGroup('Available Models', [
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          "Privacy Focused: Models run entirely on your device.",
          style: TextStyle(color: Colors.greenAccent, fontSize: 12),
        ),
      ),
      const SizedBox(height: 8),
      ...LocalLLMService.downloadableModels.keys.map((key) {
        final url = LocalLLMService.downloadableModels[key]!;
        final filename = url.split('/').last;
        final isInstalled = _downloadedModels.contains(key);
        final isActive = settings.embeddedModelFilename == filename;

        return _buildDownloadCard(
          key,
          isInstalled,
          isActive,
          (k) => _downloadModel(k),
          filename,
        );
      }),
    ]);
  }

  Widget _buildDownloadCard(
    String key,
    bool isInstalled,
    bool isActive,
    Function(String) onDownload,
    String filename,
  ) {
    final isDownloading = _downloadProgress.containsKey(key);
    final progress = _downloadProgress[key] ?? 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.liquidGlassDecoration(
        radius: 16,
        color: isActive ? AppTheme.vibrantOrange.withOpacity(0.1) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        key,
                        style: AppTheme.bodyLarge(
                          color: AppTheme.white,
                        ).copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (isActive)
                        const Text(
                          "Active",
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 12,
                          ),
                        )
                      else if (isInstalled)
                        Text(
                          "Ready to use",
                          style: AppTheme.caption(color: AppTheme.greyText),
                        ),
                    ],
                  ),
                ),
                if (isDownloading)
                  Text(
                    "${(progress * 100).toStringAsFixed(0)}%",
                    style: AppTheme.labelBold(color: AppTheme.vibrantOrange),
                  )
                else if (isInstalled)
                  isActive
                      ? const Icon(
                          Icons.check_circle,
                          color: Colors.greenAccent,
                        )
                      : GlassButton(
                          onPressed: () {
                            ref
                                .read(aiSettingsProvider.notifier)
                                .setEmbeddedModel(filename);
                          },
                          radius: 12,
                          height: 36,
                          child: const Text("Select"),
                        )
                else
                  GlassButton(
                    onPressed: () => onDownload(key),
                    radius: 12,
                    height: 36,
                    color: AppTheme.vibrantOrange.withOpacity(0.2),
                    child: const Text("Download"),
                  ),
              ],
            ),
            if (isDownloading) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppTheme.white.withOpacity(0.1),
                  color: AppTheme.vibrantOrange,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Downloading models... Keep app open.",
                style: AppTheme.caption(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --- Premium Helper Widgets ---

  Widget _buildSettingsGroup(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: AppTheme.caption(
              color: AppTheme.greyText,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Container(
          width: double.infinity,
          decoration: AppTheme.liquidGlassDecoration(radius: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(children: children),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchSetting(
    String label,
    bool value,
    Function(bool) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.bodyLarge()),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.vibrantOrange,
          ),
        ],
      ),
    );
  }

  Widget _buildSliderSetting(
    String label,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTheme.bodyLarge()),
              Text(value.toStringAsFixed(0), style: AppTheme.labelBold()),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            activeColor: AppTheme.vibrantOrange,
            inactiveColor: AppTheme.white.withOpacity(0.1),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationSetting(
    IconData icon,
    String label,
    VoidCallback onTap, {
    String? subtitle,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.vibrantOrange, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTheme.bodyLarge()),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: AppTheme.caption(color: AppTheme.greyText),
                    ),
                ],
              ),
            ),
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

  Widget _buildBackendSelector(
    AISettings settings,
    AISettingsNotifier notifier,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          _buildBackendButton(
            'On-Device',
            settings.backend == AIBackend.embedded,
            () => notifier.setBackend(AIBackend.embedded),
          ),
          const SizedBox(width: 12),
          _buildBackendButton(
            'Local LLM',
            settings.backend == AIBackend.ollama,
            () => notifier.setBackend(AIBackend.ollama),
          ),
        ],
      ),
    );
  }

  Widget _buildBackendButton(
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: AppTheme.liquidGlassDecoration(
            radius: 12,
            color: isSelected ? AppTheme.vibrantOrange.withOpacity(0.2) : null,
          ),
          child: Center(
            child: Text(
              label,
              style: AppTheme.labelBold(
                color: isSelected ? AppTheme.white : AppTheme.greyText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
