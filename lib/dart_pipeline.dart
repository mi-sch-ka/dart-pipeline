/// Pass an object through a chain of pipes, each one transforming it and handing it to the next.
///
/// Create a pipeline with `PipelineFactory`, `send` a value, add pipes with `pipe` and run it with
/// `thenReturn`.
library;

export 'src/pipable.dart';
export 'src/pipe/pipe_factory.dart';
export 'src/pipe/pipe_factory_interface.dart';
export 'src/pipe/pipe_interface.dart';
export 'src/pipe/pipe_strategy_interface.dart';
export 'src/pipe/strategy/use_callable_pipe_strategy.dart';
export 'src/pipe/strategy/use_object_pipe_strategy.dart';
export 'src/pipeline.dart';
export 'src/pipeline_factory.dart';
export 'src/pipeline_factory_interface.dart';
export 'src/pipeline_interface.dart';
