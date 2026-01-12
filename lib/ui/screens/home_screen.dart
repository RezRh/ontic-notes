import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../state/providers.dart';
import '../theme.dart';
import '../widgets/note_card.dart';
import '../widgets/hero_card.dart';
import '../widgets/glass_button.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedTag = 'All Notes';

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      body: SafeArea(
        child: Column(
          children: [
            // ============================================
            // HEADER: Pinotes + Search
            // ============================================
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.pureBlack.withOpacity(0.3),
                    border: Border(
                      bottom: BorderSide(
                        color: AppTheme.white.withOpacity(0.05),
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ontic Notes', style: AppTheme.headingLarge()),
                      Row(
                        children: [
                          GlassIconButton(
                            icon: Icons.search,
                            onPressed: () => context.push('/search'),
                            radius: 12,
                          ),
                          const SizedBox(width: 8),
                          GlassIconButton(
                            icon: Icons.settings,
                            onPressed: () => context.push('/settings'),
                            radius: 12,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ============================================
            // FILTER PILLS
            // ============================================
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Consumer(
                builder: (context, ref, _) {
                  final tags = ref.watch(tagsProvider);
                  final allNotes = ref.watch(notesProvider).asData?.value ?? [];

                  // "All Notes" pill
                  final allCount = allNotes
                      .where((n) => !n.isDeleted && !n.isArchived)
                      .length;

                  return Row(
                    children: [
                      _buildFilterPill('All Notes', allCount, 'All Notes'),
                      ...tags.map((tag) {
                        final count = allNotes
                            .where(
                              (n) =>
                                  !n.isDeleted &&
                                  !n.isArchived &&
                                  n.tags.contains(tag),
                            )
                            .length;
                        return _buildFilterPill('#$tag', count, tag);
                      }),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // ============================================
            // MAIN CONTENT
            // ============================================
            Expanded(
              child: notesAsync.when(
                data: (notes) {
                  final filteredNotes = notes.where((n) {
                    if (n.isDeleted || n.isArchived) return false;
                    if (_selectedTag == 'All Notes') return true;
                    return n.tags.contains(_selectedTag);
                  }).toList();

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // Hero Orange Card
                        const HeroCard(),

                        const SizedBox(height: 16),

                        // Masonry Grid of Notes
                        if (filteredNotes.isNotEmpty)
                          MasonryGridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            itemCount: filteredNotes.length,
                            itemBuilder: (context, index) {
                              return NoteCard(
                                note: filteredNotes[index],
                                onTap: () => context.push(
                                  '/note/${filteredNotes[index].id}',
                                ),
                              );
                            },
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.note_add_outlined,
                                  size: 64,
                                  color: AppTheme.greyText.withOpacity(0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No notes found',
                                  style: AppTheme.bodyLarge(),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 100),
                      ],
                    ),
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.vibrantOrange,
                  ),
                ),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
          ],
        ),
      ),

      // ============================================
      // FAB: Orange Plus Button
      // ============================================
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: GlassButton(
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppTheme.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Create New',
                          style: AppTheme.headingLarge(),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        _buildGlassSheetItem(
                          context: context,
                          icon: Icons.edit,
                          label: 'Blank Note',
                          onTap: () => context.push('/note/new'),
                        ),
                        const SizedBox(height: 12),
                        _buildGlassSheetItem(
                          context: context,
                          icon: Icons.copy_all,
                          label: 'From Template',
                          onTap: () => context.push('/templates'),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
          radius: 30,
          color: AppTheme.vibrantOrange.withOpacity(0.5),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, color: AppTheme.white, size: 24),
              SizedBox(width: 12),
              Text('Create New'),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildFilterPill(String label, int count, String tagKey) {
    final isSelected = _selectedTag == tagKey;

    return GestureDetector(
      onTap: () => setState(() => _selectedTag = tagKey),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: AppTheme.liquidGlassDecoration(
          radius: AppTheme.radiusPill,
          color: isSelected ? AppTheme.vibrantOrange.withOpacity(0.3) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTheme.labelBold(
                color: isSelected ? AppTheme.white : AppTheme.greyText,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.white.withOpacity(isSelected ? 0.2 : 0.05),
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              ),
              child: Text(
                count.toString(),
                style: AppTheme.caption(
                  color: isSelected ? AppTheme.white : AppTheme.greyText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassSheetItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: AppTheme.liquidGlassDecoration(radius: 20),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.vibrantOrange, size: 24),
            const SizedBox(width: 16),
            Text(label, style: AppTheme.bodyLarge(color: AppTheme.white)),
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
