/// A pipe implemented as an object.
///
/// Implement it to build reusable pipes that can be put into a pipeline next to plain functions.
abstract interface class PipeInterface {
  /// Processes [passable] and hands the result to [next].
  ///
  /// Return without calling [next] to stop the pipeline early.
  dynamic handle(dynamic passable, Function(dynamic nextPassable) next);
}
