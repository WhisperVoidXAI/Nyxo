import 'package:flutter_test/flutter_test.dart';
import 'package:nyxo/models/note.dart';

void main() {
  group('Note', () {
    test('word count ignores Markdown symbols and one-letter tokens', () {
      final note = Note(title: 'T', content: '# Title\n\n- **bold** item and `code` a');
      expect(note.wordCount, 5);
      expect(Note(title: '', content: '   ').wordCount, 0);
      expect(Note(title: '', content: '   ').isEmpty, isTrue);
    });

    test('preview strips Markdown and is capped at 130 characters', () {
      final note = Note(title: 'T', content: '**${'word ' * 60}**');
      expect(note.preview.startsWith('word word'), isTrue);
      expect(note.preview.length, 133);
      expect(note.preview.endsWith('...'), isTrue);
    });

    test('reading time is at least one minute', () {
      expect(Note(title: 'T', content: 'short').readingMinutes, 1);
      expect(Note(title: 'T', content: 'word ' * 450).readingMinutes, 3);
    });

    test('copyWith marks a modification but can keep the original time', () {
      final created = DateTime(2025, 1, 1);
      final note = Note(title: 'A', content: 'B', createdAt: created, updatedAt: created);
      expect(note.copyWith(title: 'C').updatedAt.isAfter(created), isTrue);
      final kept = note.copyWith(content: 'decrypted', updatedAt: note.updatedAt);
      expect(kept.updatedAt, created);
      expect(kept.id, note.id);
      expect(kept.createdAt, created);
    });

    test('copyWith copies the tag list instead of sharing it', () {
      final note = Note(title: 'A', content: 'B', tags: ['x']);
      final copy = note.copyWith();
      copy.tags.add('y');
      expect(note.tags, ['x']);
    });
  });
}
