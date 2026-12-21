import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:project_lints/src/architecture/architecture_config.dart';
import 'package:project_lints/src/architecture/architecture_policy.dart';
import 'package:project_lints/src/rules/generated_file.dart';

class CrossFeatureImportRule extends AnalysisRule {
  CrossFeatureImportRule({ArchitecturePolicyResolver? policyResolver})
    : policyResolver = policyResolver ?? ArchitecturePolicyLoader().resolve,
      super(
        name: 'cross_feature_import',
        description:
            'Lets a feature import another feature of its module only along '
            'a declared dependency, through its layer files, from a matching '
            'layer.',
      );

  static const code = LintCode(
    'cross_feature_import',
    'Feature "{0}" cannot import "{1}": {2}',
    correctionMessage:
        "Declare the dependency under the module's features in "
        'architecture.yaml and import only its domain/<feature>_domain.dart '
        'or presentation/<feature>_presentation.dart, from a matching layer.',
    uniqueName: 'ProjectLints.crossFeatureImport',
  );

  final ArchitecturePolicyResolver policyResolver;

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final sourcePath = context.definingUnit.file.path;
    if (isGeneratedCodeFile(sourcePath)) return;
    final policy = policyResolver(sourcePath);
    if (policy == null || !policy.config.rules.importsEnabled) return;
    final module = policy.moduleForPath(sourcePath);
    if (module == null) return;
    final source = policy.featureLocationForPath(module, sourcePath);
    if (source == null) return;

    final visitor = _CrossFeatureImportVisitor(
      rule: this,
      policy: policy,
      module: module,
      sourcePath: sourcePath,
      source: source,
    );
    registry
      ..addImportDirective(this, visitor)
      ..addExportDirective(this, visitor);
  }
}

class _CrossFeatureImportVisitor extends SimpleAstVisitor<void> {
  const _CrossFeatureImportVisitor({
    required this.rule,
    required this.policy,
    required this.module,
    required this.sourcePath,
    required this.source,
  });

  final CrossFeatureImportRule rule;
  final ArchitecturePolicy policy;
  final ModuleConfig module;
  final String sourcePath;
  final FeatureLocation source;

  @override
  void visitExportDirective(ExportDirective node) {
    _check(node);
  }

  @override
  void visitImportDirective(ImportDirective node) {
    _check(node);
  }

  void _check(UriBasedDirective node) {
    final uri = node.uri.stringValue;
    if (uri == null) return;
    final target = policy.importedFeatureLocation(
      module: module,
      sourcePath: sourcePath,
      uri: uri,
    );
    if (target == null || target.feature == source.feature) return;

    final reason = _reason(target);
    if (reason == null) return;
    rule.reportAtNode(
      node.uri,
      arguments: [source.feature, target.path.join('/'), reason],
    );
  }

  String? _reason(FeatureLocation target) {
    final declared = module.features[source.feature] ?? const <String>[];
    if (!declared.contains(target.feature)) {
      return '"${target.feature}" is not a declared dependency.';
    }
    final layer = source.layer;
    final allowed = switch (layer) {
      'domain' => target.isLayerFile('domain'),
      'presentation' =>
        target.isLayerFile('domain') || target.isLayerFile('presentation'),
      _ => false,
    };
    if (allowed) return null;
    if (!target.isLayerFile('domain') && !target.isLayerFile('presentation')) {
      return 'only the layer files of "${target.feature}" may be imported.';
    }
    return 'the ${layer ?? 'feature root'} layer cannot import it.';
  }
}
