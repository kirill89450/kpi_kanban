import 'package:flutter/material.dart';
import 'package:kanban_board/kanban_board.dart';
import 'package:provider/provider.dart';

import '../providers/kanban_provider.dart';
import 'task_card_widget.dart';
import 'task_folder_widget.dart';

class KanbanBoardPage extends StatefulWidget {
  const KanbanBoardPage({super.key});

  @override
  State<KanbanBoardPage> createState() => _KanbanBoardPageState();
}

class _KanbanBoardPageState extends State<KanbanBoardPage> {
  final _controller = KanbanBoardController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<KanbanProvider>().loadTasks(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = context.watch<KanbanProvider>().groups;

    return Scaffold(
      body: SafeArea(
        child: context.watch<KanbanProvider>().isLoading
            ? const Center(child: CircularProgressIndicator())
            : context.watch<KanbanProvider>().error != null
            ? Center(
                child: Text(context.watch<KanbanProvider>().error!,style: const TextStyle(color: Color(0xFFBDBDBD)))
              )
            : KanbanBoard(
                controller: _controller,
                groups: groups,
                boardDecoration: const BoxDecoration(color: Color(0xFF080808)),
                groupDecoration: const BoxDecoration(color: Color(0xFF101010)),
                groupConstraints: const BoxConstraints(minWidth: 320,maxWidth: 320),
                groupHeaderBuilder: (context, groupId) {
                  final group = groups.firstWhere(
                    (group) => group.id == groupId,
                  );
                  return TaskFolderWidget(
                    title: group.name,
                    count: group.items.length,
                  );
                },
                groupItemBuilder: (context, groupId, itemIndex) {
                  final task = groups
                      .firstWhere((group) => group.id == groupId)
                      .items[itemIndex];
                  return TaskCardWidget(task: task);
                },
                itemGhost: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFF171717),border: Border.all(color: const Color(0xFFBDBDBD)),borderRadius: BorderRadius.circular(6))),
                onGroupItemMove:
                    (oldItemIndex, newItemIndex, oldGroupIndex, newGroupIndex) {
                      if (oldItemIndex == null ||
                          newItemIndex == null ||
                          oldGroupIndex == null ||
                          newGroupIndex == null) {
                        return;
                      }

                      context.read<KanbanProvider>().moveTask(
                        oldGroupIndex: oldGroupIndex,
                        oldItemIndex: oldItemIndex,
                        newGroupIndex: newGroupIndex,
                        newItemIndex: newItemIndex,
                      );
                    },
              ),
      ),
    );
  }
}
