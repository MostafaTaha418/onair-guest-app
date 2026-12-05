import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/api/generated/export.dart';
import 'package:yaml/yaml.dart';

/// The generated client must read every answer the contract allows
/// (`contracts/node-api.openapi.yaml`). The backend repo has the matching
/// test that checks the Worker's answers against the same schemas, so the two
/// together catch an answer shape the app cannot parse before a device run
/// does (GA-04 found one that unit tests with hand-written mocks missed).
void main() {
  final contract =
      loadYaml(
            File('contracts/node-api.openapi.yaml').readAsStringSync(),
          )
          as YamlMap;

  Object? resolve(Object? node) {
    if (node is YamlMap && node.containsKey(r'$ref')) {
      var current = contract as Object?;
      for (final key in (node[r'$ref'] as String).substring(2).split('/')) {
        current = (current! as YamlMap)[key];
      }
      return current;
    }
    return node;
  }

  /// A value for [schema]. [full] fills the optional properties and uses a
  /// real value for nullable ones; otherwise only the required ones.
  Object? sample(Object? schemaOrRef, {required bool full}) {
    final schema = resolve(schemaOrRef)! as YamlMap;
    final enumValues = schema['enum'] as YamlList?;
    if (enumValues != null) return enumValues.first;
    switch (schema['type']) {
      case 'string':
        return switch (schema['format']) {
          'date-time' => '2026-12-05T10:00:00.000Z',
          'uuid' => '3f1c2b6e-7a49-4d3e-8f10-2b7c9d1e5a44',
          'uri' => 'https://example.com/a',
          _ => 'x',
        };
      case 'integer':
        return (schema['minimum'] as int?) ?? 1;
      case 'number':
        return 1.5;
      case 'boolean':
        return true;
      case 'array':
        return [sample(schema['items'], full: full)];
      default:
        final properties = (schema['properties'] as YamlMap?) ?? YamlMap();
        final required = ((schema['required'] as YamlList?) ?? YamlList())
            .cast<String>();
        return {
          for (final entry in properties.entries)
            if (full || required.contains(entry.key))
              entry.key as String: sample(entry.value, full: full),
        };
    }
  }

  Map<String, Object?> body(Object? schema, {required bool full}) =>
      Map<String, Object?>.from(sample(schema, full: full)! as Map);

  Object? response(String path, String method) {
    final operation =
        ((contract['paths'] as YamlMap)[path] as YamlMap)[method] as YamlMap;
    final ok = (operation['responses'] as YamlMap)['200'] as YamlMap;
    return ((ok['content'] as YamlMap)['application/json']
        as YamlMap)['schema'];
  }

  final parsers = <String, (Object?, Object Function(Map<String, Object?>))>{
    'OtpSent': (
      {r'$ref': '#/components/schemas/OtpSent'},
      OtpSent.fromJson,
    ),
    'PaymentSession': (
      {r'$ref': '#/components/schemas/PaymentSession'},
      PaymentSession.fromJson,
    ),
    'ErrorResponse': (
      {r'$ref': '#/components/schemas/ErrorResponse'},
      ErrorResponse.fromJson,
    ),
    'POST /v1/uploads/sign': (
      response('/v1/uploads/sign', 'post'),
      PostV1UploadsSignResponse.fromJson,
    ),
    'GET /v1/files/{attachmentId}/url': (
      response('/v1/files/{attachmentId}/url', 'get'),
      GetV1FilesAttachmentIdUrlResponse.fromJson,
    ),
  };

  for (final entry in parsers.entries) {
    final (schema, parse) = entry.value;
    for (final full in [false, true]) {
      test(
        '${entry.key} reads a ${full ? 'full' : 'minimal'} contract answer',
        () {
          final json = body(
            schema is Map ? YamlMap.wrap(schema) : schema,
            full: full,
          );
          expect(() => parse(json), returnsNormally, reason: '$json');
        },
      );
    }
  }
}
