import 'package:kanban_board/kanban_board.dart';

class TaskModel extends KanbanBoardGroupItem {
  TaskModel({
    required this.indicatorToMoId,
    required this.parentId,
    required this.name,
    required this.order,
  });

  final int indicatorToMoId;
  int parentId;
  final String name;
  int order;

  @override
  String get id => indicatorToMoId.toString();

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      indicatorToMoId: json['indicator_to_mo_id'] as int,
      parentId: json['parent_id'] as int,
      name: json['name'] as String,
      order: json['order'] as int,
    );
  }
}
