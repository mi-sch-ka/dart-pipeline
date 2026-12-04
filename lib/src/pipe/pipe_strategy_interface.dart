import 'package:dart_pipeline/src/pipable.dart';

/// Converts a specific kind of [Pipable] into a [Pipe].
abstract interface class PipeStrategyInterface {
  /// Returns a [Pipe] for [pipable], or `null` if this strategy does not support it.
  Pipe? create(Pipable pipable);
}
