<img src="https://raw.githubusercontent.com/mi-sch-ka/dart-pipeline/dev/1.0/doc/banner.webp" alt="dart-pipeline banner"/>

[![Pub](https://img.shields.io/pub/v/dart_pipeline.svg)](https://pub.dev/packages/dart_pipeline)
[![CI](https://github.com/mi-sch-ka/dart-pipeline/actions/workflows/ci.yml/badge.svg?branch=dev/1.0)](https://github.com/mi-sch-ka/dart-pipeline/actions/workflows/ci.yml)
[![codecov](https://codecov.io/gh/mi-sch-ka/dart-pipeline/branch/dev%2F1.0/graph/badge.svg)](https://codecov.io/gh/mi-sch-ka/dart-pipeline)

Pass an object through a chain of pipes, each one transforming it and handing it to the next.
Once every pipe has done its job, you get the final result back.

## What is a pipeline?

A pipeline is an implementation of the [Chain of Responsibility](https://refactoring.guru/design-patterns/chain-of-responsibility)
pattern. Each pipe receives the current value and a `next` callback:

- call `next(value)` to hand the (possibly modified) value to the next pipe,
- or return without calling `next` to stop the pipeline early, for example after a failed validation.

This decouples the individual steps from each other, so they stay small, testable and easy to rearrange.

## Installation

```shell
dart pub add dart_pipeline
```

## Usage

### Pipes as functions

```dart
import 'package:dart_pipeline/dart_pipeline.dart';

final result = PipelineFactory().create().send('Hello').pipe([
  (passable, next) => next('$passable World'),
  (passable, next) => next('$passable!'),
]).thenReturn();

print(result); // Hello World!
```

### Pipes as objects

Implement `PipeInterface` to build reusable pipes:

```dart
import 'dart:convert';

import 'package:dart_pipeline/dart_pipeline.dart';

class Base64Decoder implements PipeInterface {
  @override
  dynamic handle(dynamic passable, Function(dynamic nextPassable) next) =>
      next(utf8.decode(base64.decode(passable as String)));
}

class JsonDecoder implements PipeInterface {
  @override
  dynamic handle(dynamic passable, Function(dynamic nextPassable) next) => next(jsonDecode(passable as String));
}

final config = PipelineFactory()
    .create()
    .send('eyJsYW5ndWFnZSI6ImRhcnQifQ==')
    .pipe([Base64Decoder(), JsonDecoder()])
    .thenReturn();

print(config); // {language: dart}
```

Functions and objects can be mixed freely in the same pipeline.

### Stopping early

```dart
final result = PipelineFactory().create().send('').pipe([
  (passable, next) => (passable as String).isEmpty ? 'rejected: empty input' : next(passable),
  (passable, next) => next('accepted: $passable'),
]).thenReturn();

print(result); // rejected: empty input
```

### Pipeline API

| Method | Description |
|---|---|
| `send(value)` | Sets the value that is sent through the pipeline. |
| `pipe([...])` | Appends pipes. |
| `through([...])` | Replaces all pipes. |
| `thenReturn()` | Runs the pipeline and returns the result. |
| `then(destination)` | Runs the pipeline and passes the result to `destination`. |

## Customization

- **Exception handling:** Extend `Pipeline` and override `handleException` to turn exceptions into results
  instead of rethrowing them.
- **Post-processing:** Override `handleCarry` to inspect or change the value returned by each pipe.
- **New kinds of pipes:** Implement `PipeStrategyInterface` and register it with
  `PipeFactory().setStrategies([...])` to support pipes beyond functions and `PipeInterface` objects.
