# Kanban Board

## Файлы

- `lib/config.dart` - базовый URL API и bearer token.
- `lib/models/task_model.dart` - модель задачи: `indicator_to_mo_id`, `parent_id`, `name`, `order`.
- `lib/services/indicators_api.dart` - загрузка и сохранение задач через API.
- `lib/providers/kanban_provider.dart` - состояние доски, группировка, drag-and-drop, локальное обновление.
- `lib/pages/kanban_board_page.dart` - экран канбан-доски.
- `lib/pages/task_folder_widget.dart` - шапка папки.
- `lib/pages/task_card_widget.dart` - карточка задачи.

## Загрузка данных

`KanbanProvider.loadTasks()` вызывает `IndicatorsApi.getTasks()`.

API:

```text
POST /_api/indicators/get_mo_indicators
```

Ответ берется из:

```jsonpath
$.DATA.rows
```

Каждая строка превращается в `TaskModel`.

## Построение папок

Папки строятся по `parent_id`.

Название папки:

```text
Папка {parent_id}
```

Карточки внутри папки сортируются по `order`.

## Отрисовка

`KanbanBoardPage` передает `provider.groups` в пакет `kanban_board`.

- `groupHeaderBuilder` рисует `TaskFolderWidget`.
- `groupItemBuilder` рисует `TaskCardWidget`.

## Drag-and-drop

При переносе карточки вызывается `KanbanProvider.moveTask()`.

Локально:

- меняется `parentId`, если карточка перенесена в другую папку;
- пересчитывается `order` в целевой папке;
- если папка изменилась, пересчитывается `order` в старой папке;
- доска перестраивается из обновленных задач.

## Сохранение

После локального обновления отправляется API-запрос для каждой измененной задачи.

API:

```text
POST /_api/indicators/save_indicator_instance_field
```

В одном запросе отправляются сразу два поля:

```text
field_name: parent_id
field_value: {parentId}
field_name: order
field_value: {order}
```

`field_name` и `field_value` добавляются как повторяющиеся multipart-поля.

## Важно

Для Flutter Web CORS временно отключается через `.vscode/launch.json`.

`kanban_board` подключен локально из `packages/kanban_board`, потому что в оригинальном пакете при drag-and-drop реальные карточки временно получали высоту перетаскиваемой карточки.
