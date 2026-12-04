import 'dart:convert';

import 'package:dart_pipeline/dart_pipeline.dart';
import 'package:test/test.dart';

void main() {
  late PipelineInterface pipeline;

  setUp(() => pipeline = PipelineFactory().create());

  group('running a pipeline', () {
    test('passes the value through function pipes', () {
      final result = pipeline.send('Hello').pipe([
        (passable, next) => next('$passable World'),
      ]).thenReturn();

      expect(result, 'Hello World');
    });

    test('passes the value through object pipes', () {
      final result = pipeline.send('ewogICJsYW5ndWFnZSI6ImRhcnQiCn0=').pipe([
        Base64Decoder(),
        JsonDecoder(),
      ]).thenReturn();

      expect(result, {'language': 'dart'});
    });

    test('mixes function and object pipes and keeps their order', () {
      final result = pipeline.send(<String>[]).pipe([
        (passable, next) => next([...passable, 'a']),
        Append('b'),
        (passable, next) => next([...passable, 'c']),
      ]).thenReturn();

      expect(result, ['a', 'b', 'c']);
    });

    test('returns the passable unchanged without pipes', () {
      expect(pipeline.send(42).thenReturn(), 42);
    });

    test('sends null when nothing was sent', () {
      expect(pipeline.thenReturn(), isNull);
    });

    test('then() passes the result to the destination and returns its result', () {
      final result =
          pipeline.send(2).pipe([(passable, next) => next(passable * 3)]).then((passable) => 'result: $passable');

      expect(result, 'result: 6');
    });

    test('a pipe can stop the pipeline by not calling next', () {
      var reachedLastPipe = false;

      final result = pipeline.send('input').pipe([
        (passable, next) => 'stopped',
        (passable, next) {
          reachedLastPipe = true;
          return next(passable);
        },
      ]).thenReturn();

      expect(result, 'stopped');
      expect(reachedLastPipe, isFalse);
    });
  });

  group('configuring pipes', () {
    test('pipe() appends to the existing pipes', () {
      final result = pipeline.send('').pipe([Append('a')]).pipe([Append('b')]).thenReturn();

      expect(result, 'ab');
    });

    test('through() replaces the existing pipes', () {
      final result = pipeline.send('').pipe([Append('a')]).through([Append('b')]).thenReturn();

      expect(result, 'b');
    });

    test('through() does not modify the given list when pipes are appended later', () {
      final pipes = <Pipable>[Append('a')];

      pipeline.send('').through(pipes).pipe([Append('b')]).thenReturn();

      expect(pipes, hasLength(1));
    });

    test('throws an ArgumentError for an unsupported pipe', () {
      expect(() => pipeline.send('x').pipe(['not a pipe']).thenReturn(), throwsArgumentError);
    });
  });

  group('exceptions', () {
    test('an exception thrown by a pipe is rethrown', () {
      expect(
        () => pipeline.send('x').pipe([(passable, next) => throw const FormatException('broken')]).thenReturn(),
        throwsFormatException,
      );
    });

    test('an exception thrown by the destination is rethrown', () {
      expect(() => pipeline.send('x').then((passable) => throw const FormatException('broken')), throwsFormatException);
    });

    test('handleException can turn an exception into a result', () {
      final recovering = RecoveringPipeline()..setPipeFactory(PipeFactory().setDefaultStrategies());

      final result =
          recovering.send('x').pipe([(passable, next) => throw const FormatException('broken')]).thenReturn();

      expect(result, 'recovered from x');
    });
  });

  group('extension points', () {
    test('handleCarry post-processes the result of every pipe', () {
      final counting = CountingPipeline()..setPipeFactory(PipeFactory().setDefaultStrategies());

      counting.send('').pipe([Append('a'), Append('b')]).thenReturn();

      expect(counting.carries, 2);
    });

    test('custom strategies can support new kinds of pipes', () {
      final custom = Pipeline()
        ..setPipeFactory(PipeFactory().setStrategies([UseStringPipeStrategy(), UseCallablePipeStrategy()]));

      final result = custom.send('a').pipe(['b', (passable, next) => next('${passable}c')]).thenReturn();

      expect(result, 'abc');
    });

    test('setStrategies() replaces the default strategies', () {
      final objectsOnly = Pipeline()..setPipeFactory(PipeFactory().setStrategies([UseObjectPipeStrategy()]));

      expect(() => objectsOnly.send('').pipe([(passable, next) => next(passable)]).thenReturn(), throwsArgumentError);
    });
  });
}

class Base64Decoder implements PipeInterface {
  @override
  dynamic handle(dynamic passable, Function(dynamic nextPassable) next) =>
      next(utf8.decode(base64.decode(passable as String)));
}

class JsonDecoder implements PipeInterface {
  @override
  dynamic handle(dynamic passable, Function(dynamic nextPassable) next) => next(jsonDecode(passable as String));
}

class Append implements PipeInterface {
  Append(this.value);

  final String value;

  @override
  dynamic handle(dynamic passable, Function(dynamic nextPassable) next) =>
      next(passable is List ? [...passable, value] : '$passable$value');
}

class RecoveringPipeline extends Pipeline {
  @override
  dynamic handleException(dynamic passable, Exception exception) => 'recovered from $passable';
}

class CountingPipeline extends Pipeline {
  int carries = 0;

  @override
  dynamic handleCarry(dynamic carry) {
    carries++;
    return super.handleCarry(carry);
  }
}

/// Treats a plain string as a pipe that appends itself.
class UseStringPipeStrategy implements PipeStrategyInterface {
  @override
  Pipe? create(Pipable pipable) {
    if (pipable is! String) {
      return null;
    }
    return (dynamic passable, Function(dynamic nextPassable) next, [dynamic parameters]) => next('$passable$pipable');
  }
}
