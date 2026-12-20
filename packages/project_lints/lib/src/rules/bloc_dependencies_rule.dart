import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:project_lints/src/rules/generated_file.dart';

/// Reports a Bloc that depends on a repository, a data source or anything
/// in `data/`, or that tracks analytics: a Bloc depends on use cases only,
/// and use cases track business operations.
class BlocDependenciesRule extends AnalysisRule {
  BlocDependenciesRule()
    : super(
        name: 'bloc_dependencies',
        description:
            'A Bloc depends on use cases only and does not track analytics.',
      );

  static const code = LintCode(
    'bloc_dependencies',
    'A Bloc cannot {0}.',
    correctionMessage:
        'Call a use case instead; the use case talks to repositories and '
        'tracks the operation.',
    uniqueName: 'ProjectLints.blocDependencies',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (isGeneratedCodeFile(context.definingUnit.file.path)) return;
    registry.addClassDeclaration(this, _BlocVisitor(this));
  }

  /// Whether a library at [uri] holds repositories, data sources or other
  /// data-layer code.
  static bool isDataOrRepositoryLibrary(Uri uri) {
    final segments = uri.pathSegments;
    for (var i = 0; i < segments.length - 1; i++) {
      final segment = segments[i];
      if (segment == 'data' || segment == 'datasources') return true;
      if (segment == 'domain' && segments[i + 1] == 'repositories') {
        return true;
      }
    }
    return false;
  }
}

class _BlocVisitor extends SimpleAstVisitor<void> {
  const _BlocVisitor(this.rule);

  final BlocDependenciesRule rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final element = node.declaredFragment?.element;
    final isBloc =
        node.extendsClause?.superclass.name.lexeme == 'Bloc' ||
        (element?.allSupertypes.any((type) => type.element.name == 'Bloc') ??
            false);
    if (!isBloc) return;
    node.accept(_BlocBodyVisitor(rule));
  }
}

class _BlocBodyVisitor extends RecursiveAstVisitor<void> {
  _BlocBodyVisitor(this.rule);

  final BlocDependenciesRule rule;

  @override
  void visitFormalParameterList(FormalParameterList node) {
    if (node.parent is ConstructorDeclaration) {
      for (final parameter in node.parameters) {
        final type = parameter.declaredFragment?.element.type;
        final library = type?.element?.library;
        if (library != null &&
            BlocDependenciesRule.isDataOrRepositoryLibrary(library.uri)) {
          rule.reportAtNode(
            parameter,
            arguments: ['depend on a repository or a data-layer type'],
          );
        }
      }
    }
    super.visitFormalParameterList(node);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    final type = node.fields.type?.type;
    final library = type?.element?.library;
    if (library != null &&
        BlocDependenciesRule.isDataOrRepositoryLibrary(library.uri)) {
      rule.reportAtNode(
        node,
        arguments: ['depend on a repository or a data-layer type'],
      );
    }
    super.visitFieldDeclaration(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    if (node.methodName.name == 'track' &&
        target is Identifier &&
        _isAnalytics(target)) {
      rule.reportAtNode(node, arguments: ['track analytics']);
    }
    super.visitMethodInvocation(node);
  }

  bool _isAnalytics(Identifier target) {
    if (target.name == 'Analytics') return true;
    final element = target.element;
    final type = element is VariableElement ? element.type : null;
    return type?.element?.name == 'Analytics';
  }
}
