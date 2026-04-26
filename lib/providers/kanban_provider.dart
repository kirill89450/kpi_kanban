import 'package:flutter/foundation.dart';
import 'package:kanban_board/kanban_board.dart';

import '../models/task_model.dart';
import '../services/indicators_api.dart';

class KanbanProvider extends ChangeNotifier {
  KanbanProvider(this._api);

  final IndicatorsApi _api;
  final List<TaskModel> _tasks = [];
  List<KanbanBoardGroup<String, TaskModel>> _groups = [];
  bool isLoading = false;
  String? error;

  List<KanbanBoardGroup<String, TaskModel>> get groups => _groups;

  List<KanbanBoardGroup<String, TaskModel>> _buildGroups() {
    final parentIds = _tasks.map((task) => task.parentId).toSet().toList()
      ..sort();

    return parentIds.map((parentId) {
      final items = _tasks.where((task) => task.parentId == parentId).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

      return KanbanBoardGroup<String, TaskModel>(
        id: parentId.toString(),
        name: 'Папка $parentId',
        customData: 'Папка $parentId',
        items: items,
      );
    }).toList();
  }

  Future<void> loadTasks() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _tasks
        ..clear()
        ..addAll(await _api.getTasks());
      _groups = _buildGroups();
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
 

  Future<void> moveTask({required int oldGroupIndex,required int oldItemIndex,required int newGroupIndex,required int newItemIndex}) async {
    final task = _groups[oldGroupIndex].items[oldItemIndex];
    final oldParentId = task.parentId;
    final oldOrders = {
      for (final task in _tasks) task.indicatorToMoId: task.order,
    };
    final targetParentId = int.parse(_groups[newGroupIndex].id);
    final targetTasks = _groups[newGroupIndex].items
        .where((item) => item.indicatorToMoId != task.indicatorToMoId)
        .toList();

    task.parentId = targetParentId;
    targetTasks.insert(newItemIndex.clamp(0, targetTasks.length), task);

    for (var index = 0; index < targetTasks.length; index++) {
      targetTasks[index].order = index + 1;
    }

    if (oldGroupIndex != newGroupIndex) {
      final oldTasks = _groups[oldGroupIndex].items
          .where((item) => item.indicatorToMoId != task.indicatorToMoId)
          .toList();
      for (var index = 0; index < oldTasks.length; index++) {
        oldTasks[index].order = index + 1;
      }
    }

    final tasksWithChangedOrder = {
      ..._tasks.where((task) => oldOrders[task.indicatorToMoId] != task.order),
      if (oldParentId != task.parentId) task,
    };

    _groups = _buildGroups();
    error = null;
    notifyListeners();

    try {
      for (final task in tasksWithChangedOrder) {
        await _api.saveTask(
          indicatorToMoId: task.indicatorToMoId,
          parentId: task.parentId,
          order: task.order,
        );
      }
    } catch (exception) {
      error = exception.toString();
      notifyListeners();
    }
  }
}
