import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

/// Fake que siempre falla al cargar.
class FailingTaskRepository extends FakeTaskRepository {
  FailingTaskRepository(this.error) : super([]);

  final Object error;

  @override
  Future<List<Task>> getTasks() async => throw error;
}

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('carga las tareas del repositorio', () async {
    final model = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Estudiar',
          description: '',
          priority: 'Media',
          isCompleted: false,
          userId: 1,
        ),
      ]),
    );

    await model.loadTasks();

    expect(model.tasks.length, 1);
    expect(model.isEmpty, isFalse);
    expect(model.isLoading, isFalse);
  });

  test('muestra el mensaje de TaskFailure', () async {
    final model = TasksViewModel(
      FailingTaskRepository(
        const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );

    await model.loadTasks();

    expect(model.errorMessage, 'Revisa tu conexión a internet.');
    expect(model.tasks, isEmpty);
    expect(model.isLoading, isFalse);
  });

  test('usa mensaje genérico ante un error inesperado', () async {
    final model = TasksViewModel(FailingTaskRepository(StateError('boom')));

    await model.loadTasks();

    expect(model.errorMessage, 'Ocurrió un problema inesperado.');
  });
}
