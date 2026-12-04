import 'package:dart_pipeline/src/pipable.dart';
import 'package:dart_pipeline/src/pipe/pipe_factory_interface.dart';
import 'package:dart_pipeline/src/pipe/pipe_strategy_interface.dart';
import 'package:dart_pipeline/src/pipe/strategy/use_callable_pipe_strategy.dart';
import 'package:dart_pipeline/src/pipe/strategy/use_object_pipe_strategy.dart';

/// Turns a [Pipable] into a [Pipe] using the first matching [PipeStrategyInterface].
class PipeFactory implements PipeFactoryInterface {
  List<PipeStrategyInterface> _strategies = [];

  @override
  PipeFactoryInterface setStrategies(List<PipeStrategyInterface> strategies) {
    _strategies = [...strategies];
    return this;
  }

  /// Uses the built-in strategies for functions ([UseCallablePipeStrategy]) and `PipeInterface`
  /// objects ([UseObjectPipeStrategy]).
  PipeFactoryInterface setDefaultStrategies() => setStrategies([UseCallablePipeStrategy(), UseObjectPipeStrategy()]);

  /// Creates a [Pipe] for [pipable].
  ///
  /// Throws an [ArgumentError] if none of the strategies supports [pipable].
  @override
  Pipe create(dynamic pipable) {
    for (var strategy in _strategies) {
      var pipe = strategy.create(pipable);
      if (pipe != null) {
        return pipe;
      }
    }
    throw ArgumentError.value(pipable, 'pipable', 'No pipe strategy supports this value');
  }
}
