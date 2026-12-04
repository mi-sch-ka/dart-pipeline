import 'dart:convert';

import 'package:dart_pipeline/dart_pipeline.dart';

void main() {
  final pipelineFactory = PipelineFactory();

  // Pipes as functions.
  final greeting = pipelineFactory.create().send('Hello').pipe([
    (passable, next) => next('$passable World'),
    (passable, next) => next('$passable!'),
  ]).thenReturn();
  print(greeting); // Hello World!

  // Pipes as reusable objects.
  final config = pipelineFactory.create().send('eyJsYW5ndWFnZSI6ImRhcnQifQ==').pipe([
    Base64Decoder(),
    JsonDecoder(),
  ]).thenReturn();
  print(config); // {language: dart}

  // A pipe can stop the pipeline by not calling next.
  final validated = pipelineFactory.create().send('').pipe([
    (passable, next) => (passable as String).isEmpty ? 'rejected: empty input' : next(passable),
    (passable, next) => next('accepted: $passable'),
  ]).thenReturn();
  print(validated); // rejected: empty input
}

/// Decodes a Base64 string.
class Base64Decoder implements PipeInterface {
  @override
  dynamic handle(dynamic passable, Function(dynamic nextPassable) next) =>
      next(utf8.decode(base64.decode(passable as String)));
}

/// Parses a JSON string.
class JsonDecoder implements PipeInterface {
  @override
  dynamic handle(dynamic passable, Function(dynamic nextPassable) next) => next(jsonDecode(passable as String));
}
