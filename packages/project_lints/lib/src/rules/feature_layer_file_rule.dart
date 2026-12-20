import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:path/path.dart' as p;
import 'package:project_lints/src/rules/generated_file.dart';

/// Checks the public files of a feature.
///
/// - `domain/<feature>_domain.dart` exports only from the feature's
///   `domain/{usecases,entities,enums,failures}`;
/// - `presentation/<feature>_presentation.dart` exports only from the
///   feature's `presentation/widgets`;
/// - each export lists its names with `show`, and the files hold nothing
///   but exports;
/// - there is no whole-feature barrel `<feature>/<feature>.dart`.
class FeatureLayerFileRule extends AnalysisRule {
  FeatureLayerFileRule()
    : super(
        name: 'feature_layer_file',
        description:
            'A feature is public through one file per layer, which exports '
            'use cases, entities, enums, failures or widgets with show.',
      );

  static const code = LintCode(
    'feature_layer_file',
    '{0}',
    correctionMessage:
        'Export use cases, entities, enums and failures from '
        'domain/<feature>_domain.dart and self-contained widgets from '
        'presentation/<feature>_presentation.dart, each with show.',
    uniqueName: 'ProjectLints.featureLayerFile',
  );

  static const _allowedFolders = {
    'domain': {'usecases', 'entities', 'enums', 'failures'},
    'presentation': {'widgets'},
  };

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final path = context.definingUnit.file.path;
    if (isGeneratedCodeFile(path)) return;
    final file = featureFile(path);
    if (file == null) return;
    if (file.isFeatureBarrel) {
      registry.addCompilationUnit(this, _FeatureBarrelVisitor(this));
    } else if (file.layer != null) {
      registry.addCompilationUnit(this, _LayerFileVisitor(this, file));
    }
  }

  /// Describes [filePath] when it is a feature barrel or a layer file.
  static FeatureFile? featureFile(String filePath) {
    final segments = p.split(p.normalize(filePath));
    for (var i = segments.length - 1; i >= 2; i--) {
      if (segments[i] != 'features' || segments[i - 1] != 'src') continue;
      final below = segments.sublist(i + 1);
      if (below.length == 2 && below[1] == '${below[0]}.dart') {
        return FeatureFile(
          feature: below[0],
          directory: p.joinAll(segments.sublist(0, i + 2)),
          isFeatureBarrel: true,
        );
      }
      if (below.length == 3 &&
          _allowedFolders.containsKey(below[1]) &&
          below[2] == '${below[0]}_${below[1]}.dart') {
        return FeatureFile(
          feature: below[0],
          directory: p.joinAll(segments.sublist(0, i + 2)),
          layer: below[1],
        );
      }
      return null;
    }
    return null;
  }

  /// Whether a layer file of [layer] may export from [pathBelowFeature].
  static bool isAllowedExport(String layer, List<String> pathBelowFeature) =>
      pathBelowFeature.length >= 3 &&
      pathBelowFeature[0] == layer &&
      (_allowedFolders[layer]?.contains(pathBelowFeature[1]) ?? false);
}

class FeatureFile {
  const FeatureFile({
    required this.feature,
    required this.directory,
    this.layer,
    this.isFeatureBarrel = false,
  });

  final String feature;

  /// The absolute path of the feature folder.
  final String directory;

  final String? layer;
  final bool isFeatureBarrel;
}

class _FeatureBarrelVisitor extends SimpleAstVisitor<void> {
  const _FeatureBarrelVisitor(this.rule);

  final FeatureLayerFileRule rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final first = node.directives.firstOrNull ?? node.declarations.firstOrNull;
    if (first == null) return;
    rule.reportAtNode(
      first,
      arguments: [
        'A feature has no whole-feature barrel; use one file per layer.',
      ],
    );
  }
}

class _LayerFileVisitor extends SimpleAstVisitor<void> {
  const _LayerFileVisitor(this.rule, this.file);

  final FeatureLayerFileRule rule;
  final FeatureFile file;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    for (final declaration in node.declarations) {
      rule.reportAtNode(
        declaration,
        arguments: ['A layer file holds only exports.'],
      );
    }
    for (final directive in node.directives) {
      if (directive is LibraryDirective) continue;
      if (directive is! ExportDirective) {
        rule.reportAtNode(
          directive,
          arguments: ['A layer file holds only exports.'],
        );
        continue;
      }
      if (!directive.combinators.any((c) => c is ShowCombinator)) {
        rule.reportAtNode(
          directive,
          arguments: ['List each export of a layer file with show.'],
        );
      }
      final target = _pathBelowFeature(directive);
      final layer = file.layer;
      if (layer == null ||
          target == null ||
          !FeatureLayerFileRule.isAllowedExport(layer, target)) {
        final allowed = layer == 'domain'
            ? 'use cases, entities, enums and failures'
            : 'widgets';
        final message =
            'The $layer file of "${file.feature}" may export only its own '
            '$allowed.';
        rule.reportAtNode(directive.uri, arguments: [message]);
      }
    }
  }

  List<String>? _pathBelowFeature(ExportDirective directive) {
    final uri = Uri.tryParse(directive.uri.stringValue ?? '');
    if (uri == null) return null;
    final featureSuffix = ['src', 'features', file.feature];
    if (uri.scheme == 'package') {
      final segments = uri.pathSegments.skip(1).toList();
      if (segments.length <= 3) return null;
      for (var i = 0; i < 3; i++) {
        if (segments[i] != featureSuffix[i]) return null;
      }
      return segments.sublist(3);
    }
    if (uri.hasScheme) return null;
    final layerDirectory = p.join(file.directory, file.layer);
    final target = p.normalize(p.join(layerDirectory, uri.path));
    if (!p.isWithin(file.directory, target)) return null;
    return p.split(p.relative(target, from: file.directory));
  }
}
