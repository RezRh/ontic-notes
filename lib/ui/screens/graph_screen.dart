import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphview/GraphView.dart';
import 'package:go_router/go_router.dart';
import '../../models/note.dart';
import '../../state/providers.dart';

class GraphScreen extends ConsumerStatefulWidget {
  const GraphScreen({super.key});

  @override
  ConsumerState<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends ConsumerState<GraphScreen> {
  final Set<String> _selectedTags = {};
  DateTimeRange? _selectedDateRange;

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Knowledge Graph'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() {
                  _selectedDateRange = picked;
                });
              }
            },
            tooltip: 'Filter by Date',
          ),
          if (_selectedDateRange != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                setState(() {
                  _selectedDateRange = null;
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(notesProvider);
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: notesAsync.when(
            data: (notes) {
              final allTags = notes
                  .expand((n) => n.tags)
                  .map((e) => e.toLowerCase())
                  .toSet()
                  .toList();
              if (allTags.isEmpty) return const SizedBox.shrink();
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: allTags.map((tag) {
                    final isSelected = _selectedTags.contains(tag);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text('#$tag'),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              _selectedTags.add(tag);
                            } else {
                              _selectedTags.remove(tag);
                            }
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              );
            },
            error: (_, __) => const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
          ),
        ),
      ),
      body: notesAsync.when(
        data: (notes) {
          // Apply Filters
          final filtered = notes.where((n) {
            // Tag Filter (OR logic: note matches if it has ANY selected tag)
            // If no tags selected, show all.
            final matchesTags =
                _selectedTags.isEmpty ||
                n.tags.any((t) => _selectedTags.contains(t.toLowerCase()));

            // Date Filter
            final matchesDate =
                _selectedDateRange == null ||
                (n.updatedAt.isAfter(_selectedDateRange!.start) &&
                    n.updatedAt.isBefore(
                      _selectedDateRange!.end.add(const Duration(days: 1)),
                    ));

            return matchesTags && matchesDate;
          }).toList();

          if (filtered.isEmpty) {
            return const Center(child: Text("No notes match current filters."));
          }
          return InteractiveGraphView(notes: filtered);
        },
        error: (err, st) => Center(child: Text('Error: $err')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class InteractiveGraphView extends StatefulWidget {
  final List<Note> notes;

  const InteractiveGraphView({super.key, required this.notes});

  @override
  State<InteractiveGraphView> createState() => _InteractiveGraphViewState();
}

class _InteractiveGraphViewState extends State<InteractiveGraphView> {
  late final Graph graph;
  late final Algorithm algorithm;
  final Map<Node, String> nodeLabels = {};
  final Map<Node, Color> nodeColors = {};
  final Map<Node, dynamic> nodeData = {}; // Stores Note object or Tag string

  @override
  void initState() {
    super.initState();
    graph = Graph();
    algorithm = SugiyamaAlgorithm(SugiyamaConfiguration());
    _buildGraph();
  }

  void _buildGraph() {
    // 1. Create Nodes for each Note
    final Map<String, Node> noteNodes = {};
    for (var note in widget.notes) {
      final node = Node.Id(note.id);
      graph.addNode(node);
      noteNodes[note.id] = node;
      nodeLabels[node] = note.title.isNotEmpty ? note.title : "Untitled";
      nodeColors[node] = Colors.deepPurpleAccent;
      nodeData[node] = note;
    }

    // 2. Create Nodes for each Tag and connect to Notes
    final Map<String, Node> tagNodes = {};
    for (var note in widget.notes) {
      for (var tag in note.tags) {
        final lowerTag = tag.toLowerCase();
        if (!tagNodes.containsKey(lowerTag)) {
          final tagNode = Node.Id('tag_$lowerTag');
          graph.addNode(tagNode);
          tagNodes[lowerTag] = tagNode;
          nodeLabels[tagNode] = "#$tag";
          nodeColors[tagNode] = Colors.teal;
          nodeData[tagNode] = tag;
        }

        // Connect Note -> Tag
        graph.addEdge(
          noteNodes[note.id]!,
          tagNodes[lowerTag]!,
          paint: Paint()
            ..color = Colors.grey.withValues(alpha: 0.5)
            ..strokeWidth = 1,
        );
      }
    }

    // 3. (Optional) Connect notes that link to each other via internal links [[id]]
    // Logic: Regex match [[id]] in content and add edge.
    // This is simple optional logic for now.
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      constrained: false,
      boundaryMargin: const EdgeInsets.all(500),
      minScale: 0.1,
      maxScale: 5.0,
      child: GraphView(
        graph: graph,
        algorithm: algorithm,
        paint: Paint()
          ..color = Colors.green
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke,
        builder: (Node node) {
          final label = nodeLabels[node] ?? '?';
          final color = nodeColors[node] ?? Colors.grey;
          final isTag = nodeData[node] is String;

          return InkWell(
            onTap: () {
              if (!isTag) {
                final note = nodeData[node] as Note;
                context.push('/note/${note.id}');
              }
            },
            child: Container(
              padding: EdgeInsets.all(isTag ? 8 : 16),
              decoration: BoxDecoration(
                color: context.isDarkMode ? Colors.grey[900] : Colors.white,
                borderRadius: BorderRadius.circular(isTag ? 12 : 4),
                border: Border.all(color: color, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.2),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: context.isDarkMode ? Colors.white : Colors.black,
                  fontSize: isTag ? 12 : 14,
                  fontWeight: isTag ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

extension DarkMode on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
