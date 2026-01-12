/// Smart Templates for Ontic Notes
/// Predefined note structures for common use cases.

class NoteTemplate {
  final String id;
  final String name;
  final String icon;
  final String structure;
  final List<String> defaultTags;

  const NoteTemplate({
    required this.id,
    required this.name,
    required this.icon,
    required this.structure,
    this.defaultTags = const [],
  });

  static const List<NoteTemplate> defaults = [
    NoteTemplate(
      id: 'blank',
      name: 'Blank Note',
      icon: '📝',
      structure: '',
      defaultTags: [],
    ),
    NoteTemplate(
      id: 'meeting',
      name: 'Meeting Notes',
      icon: '📅',
      structure: '''# Meeting Notes
**Date:** [Today's Date]
**Attendees:** 

## Agenda
1. 

## Discussion Points
- 

## Action Items
- [ ] 

## Next Steps
''',
      defaultTags: ['meeting', 'work'],
    ),
    NoteTemplate(
      id: 'journal',
      name: 'Daily Journal',
      icon: '📔',
      structure: '''# Journal Entry
**Date:** [Today's Date]

## How I'm Feeling
- 

## Today's Highlights
1. 
2. 
3. 

## Gratitude
- I'm grateful for...

## Tomorrow's Focus
- 
''',
      defaultTags: ['journal', 'personal'],
    ),
    NoteTemplate(
      id: 'research',
      name: 'Research Notes',
      icon: '🔬',
      structure: '''# Research: [Topic]

## Overview
Brief summary of the research topic.

## Key Findings
1. 
2. 
3. 

## Sources
- [Source 1](url)
- [Source 2](url)

## Questions to Explore
- 

## Conclusions
''',
      defaultTags: ['research'],
    ),
    NoteTemplate(
      id: 'project',
      name: 'Project Log',
      icon: '🚀',
      structure: '''# Project: [Name]

## Goal
What we're trying to achieve.

## Milestones
- [ ] Milestone 1
- [ ] Milestone 2
- [ ] Milestone 3

## Progress Log
### [Date]
- 

## Blockers
- 

## Resources
- 
''',
      defaultTags: ['project', 'work'],
    ),
    NoteTemplate(
      id: 'idea',
      name: 'Idea Capture',
      icon: '💡',
      structure: '''# Idea: [Title]

## The Idea
Describe your idea here.

## Problem it Solves


## Potential Benefits
1. 
2. 

## Next Steps to Explore
- 

## Related Ideas
- 
''',
      defaultTags: ['idea'],
    ),
  ];
}
