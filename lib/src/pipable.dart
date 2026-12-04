/// Anything that can be put into a pipeline: a [Function] with the signature
/// `(passable, next)` or an object implementing `PipeInterface`.
typedef Pipable = dynamic;

/// A single, normalized step of a pipeline.
///
/// It receives the current `passable` and the `next` step. Calling `next` hands the (possibly
/// modified) passable on; returning without calling it stops the pipeline early.
typedef Pipe = Function(dynamic passable, Function(dynamic nextPassable) next, [dynamic parameter]);
