import 'package:flutter_test/flutter_test.dart';
import 'package:nyxo/models/task.dart';

void main() {
  group('Task', () {
    test('gets a unique id and maps priority strings', () {
      final high = Task(title: 'Ship release', priority: 'high');
      final unknown = Task(title: 'Something', priority: 'urgent!');
      expect(high.id, isNot(Task(title: 'x').id));
      expect(high.priorityLevel, TaskPriority.high);
      expect(unknown.priorityLevel, TaskPriority.medium);
      expect(high.getPriorityLabel(true), 'عالية');
      expect(Task(title: 'x', priority: 'low').getPriorityLabel(false), 'Low');
    });

    test('is overdue only when pending and past its due date', () {
      final past = DateTime.now().subtract(const Duration(hours: 2));
      expect(Task(title: 'late', dueDate: past).isOverdue, isTrue);
      expect(Task(title: 'done', dueDate: past, isDone: true).isOverdue, isFalse);
      expect(Task(title: 'no date').isOverdue, isFalse);
      expect(Task(title: 'future', dueDate: DateTime.now().add(const Duration(days: 2))).isOverdue, isFalse);
    });

    test('copyWith keeps identity and can clear nullable fields', () {
      final task = Task(title: 'Write report', notes: 'draft', dueDate: DateTime(2030, 1, 1));
      final cleared = task.copyWith(notes: null, dueDate: null, isDone: true);
      expect(cleared.id, task.id);
      expect(cleared.createdAt, task.createdAt);
      expect(cleared.notes, isNull);
      expect(cleared.dueDate, isNull);
      expect(cleared.isDone, isTrue);
      expect(task.copyWith(title: 'New').notes, 'draft');
    });
  });
}
