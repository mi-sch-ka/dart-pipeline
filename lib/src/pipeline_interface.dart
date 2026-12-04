import 'package:dart_pipeline/src/pipable.dart';

/// Sends an object through a chain of pipes.
abstract class PipelineInterface {
  /// Sets the object that is sent through the pipeline.
  PipelineInterface send(dynamic passable);

  /// Replaces all pipes of the pipeline with [pipes].
  PipelineInterface through(List<Pipable> pipes);

  /// Appends [pipes] to the pipes of the pipeline.
  PipelineInterface pipe(List<Pipable> pipes);

  /// Runs the pipeline and passes the result of the last pipe to [destination].
  ///
  /// Returns whatever [destination] returns.
  dynamic then(Function(dynamic) destination);

  /// Runs the pipeline and returns the result of the last pipe.
  dynamic thenReturn();
}
