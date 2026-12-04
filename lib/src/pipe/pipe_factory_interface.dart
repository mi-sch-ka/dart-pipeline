import 'package:dart_pipeline/src/pipable.dart';
import 'package:dart_pipeline/src/pipe/pipe_strategy_interface.dart';

/// Turns a [Pipable] into an executable [Pipe].
abstract class PipeFactoryInterface {
  /// Replaces the strategies used to create pipes.
  PipeFactoryInterface setStrategies(List<PipeStrategyInterface> strategies);

  /// Creates a [Pipe] for [pipable].
  Pipe create(dynamic pipable);
}
