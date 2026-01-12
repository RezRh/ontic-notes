import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../../models/note.dart';
import '../../state/providers.dart';
import '../widgets/glass_button.dart';

/// Search Screen with full-text search and filters
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all'; // all, favorites, archived, work, personal
  List<Note> _results = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadAllNotes();
  }

  Future<void> _loadAllNotes() async {
    final notes = ref.read(notesProvider).asData?.value ?? [];
    setState(() {
      _results = notes;
    });
  }

  Future<void> _performSearch(String query) async {
    setState(() => _isSearching = true);

    if (query.isEmpty) {
      await _loadAllNotes();
    } else {
      final storage = ref.read(storageServiceProvider);
      final searchResults = await storage.searchNotes(query);
      setState(() {
        _results = searchResults;
      });
    }

    // Apply filter
    _applyFilter();
    setState(() => _isSearching = false);
  }

  void _applyFilter() {
    List<Note> filtered = _results;

    switch (_selectedFilter) {
      case 'favorites':
        filtered = _results.where((n) => n.isFavorite).toList();
        break;
      case 'archived':
        filtered = _results.where((n) => n.isArchived).toList();
        break;
      case 'work':
        filtered = _results.where((n) => n.tags.contains('work')).toList();
        break;
      case 'personal':
        filtered = _results.where((n) => n.tags.contains('personal')).toList();
        break;
    }

    setState(() {
      _results = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 80,
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(color: Colors.transparent),
          ),
        ),
        title: Container(
          height: 50,
          decoration: AppTheme.liquidGlassDecoration(radius: 25),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.search, color: AppTheme.greyText),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: AppTheme.bodyLarge(color: AppTheme.white),
                  decoration: InputDecoration(
                    hintText: 'Search notes...',
                    hintStyle: AppTheme.bodyLarge(color: AppTheme.greyText),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  onChanged: (val) => _performSearch(val),
                ),
              ),
              if (_searchController.text.isNotEmpty)
                GlassIconButton(
                  icon: Icons.clear,
                  onPressed: () {
                    _searchController.clear();
                    _performSearch('');
                  },
                  radius: 12,
                  size: 16,
                ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                _buildFilterChip('⭐ Favorites', 'favorites'),
                _buildFilterChip('📦 Archived', 'archived'),
                _buildFilterChip('#work', 'work'),
                _buildFilterChip('#personal', 'personal'),
              ],
            ),
          ),

          const Divider(color: AppTheme.darkGreyPill, height: 1),

          // Results
          Expanded(
            child: _isSearching
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.vibrantOrange,
                    ),
                  )
                : _results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: AppTheme.greyText.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No notes found',
                          style: AppTheme.bodyLarge(color: AppTheme.greyText),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final note = _results[index];
                      return _buildSearchResultCard(note);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = isSelected ? 'all' : value;
        });
        _performSearch(_searchController.text);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: AppTheme.liquidGlassDecoration(
          radius: AppTheme.radiusPill,
          color: isSelected ? AppTheme.vibrantOrange.withOpacity(0.5) : null,
        ),
        child: Text(
          label,
          style: AppTheme.labelBold(
            color: isSelected ? AppTheme.white : AppTheme.greyText,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultCard(Note note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.liquidGlassDecoration(radius: 16),
      child: ListTile(
        onTap: () => context.push('/note/${note.id}'),
        title: Text(
          note.title.isEmpty ? 'Untitled' : note.title,
          style: AppTheme.headingSmall(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              note.content,
              style: AppTheme.bodyMedium(color: AppTheme.greyText),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: note.tags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: AppTheme.liquidGlassDecoration(
                        radius: 8,
                        color: AppTheme.white.withOpacity(0.05),
                      ),
                      child: Text('#$tag', style: AppTheme.caption()),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        trailing: note.isFavorite
            ? const Icon(Icons.star, color: AppTheme.vibrantOrange, size: 20)
            : null,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
