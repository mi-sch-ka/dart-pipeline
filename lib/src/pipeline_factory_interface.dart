import 'package:dart_pipeline/src/pipeline_interface.dart';

/// Creates new, ready to use pipelines.
abstract interface class PipelineFactoryInterface {
  /// Creates a new, empty pipeline.
  PipelineInterface create();
}
