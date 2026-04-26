import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/task_model.dart';

class IndicatorsApi {
  Future<List<TaskModel>> getTasks() async {
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse('${AppConfig.baseUrl}/_api/indicators/get_mo_indicators'),
          )
          ..fields.addAll({
            'period_start': '2026-04-01',
            'period_end': '2026-04-30',
            'period_key': 'month',
            'requested_mo_id': '42',
            'behaviour_key': 'task,kpi_task',
            'with_result': 'false',
            'response_fields': 'name,indicator_to_mo_id,parent_id,order',
            'auth_user_id': '40',
          });

    if (AppConfig.bearerToken.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer ${AppConfig.bearerToken}';
    }

    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Ошибка загрузки задач: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final rows = (json['DATA'] as Map<String, dynamic>)['rows'] as List;
    return rows
        .map((row) => TaskModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTask({
    required int indicatorToMoId,
    required int parentId,
    required int order,
  }) async {
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse(
              '${AppConfig.baseUrl}/_api/indicators/save_indicator_instance_field',
            ),
          )
          ..fields.addAll({
            'period_start': '2026-04-01',
            'period_end': '2026-04-30',
            'period_key': 'month',
            'indicator_to_mo_id': indicatorToMoId.toString(),
            'auth_user_id': '40',
          });

    request.files.addAll([
      http.MultipartFile.fromString('field_name', 'parent_id'),
      http.MultipartFile.fromString('field_value', parentId.toString()),
      http.MultipartFile.fromString('field_name', 'order'),
      http.MultipartFile.fromString('field_value', order.toString()),
    ]);

    if (AppConfig.bearerToken.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer ${AppConfig.bearerToken}';
    }
    print('123');
    final response = await http.Response.fromStream(await request.send());
    
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Ошибка сохранения задачи: ${response.statusCode}');
    }
  }
}
