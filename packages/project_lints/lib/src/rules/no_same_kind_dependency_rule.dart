import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:path/path.dart' as p;
import 'package:project_lints/src/rules/generated_file.dart';

/// The components that never depend on another of their own kind.
enum ComponentKind {
  bloc('Bloc'),
  useCase('use case'),
  repository('repository'),
  dataSource('data source');

  const ComponentKind(this.label);

  final String label;
}

/// Reports a Bloc, use case, repository or data source that takes or holds
/// another component of its own kind: logic that two of them share moves into
/// the layer below.
///
/// The kind of a class comes from the folder of its file
/// (`domain/usecases`, `domain/repositories`, `data/repositories`,
/// `data/datasources`) or, for a Bloc, from its supertype.
class NoSameKindDependencyRule extends AnalysisRule {
  NoSameKindDependencyRule()
    : super(
        name: 'no_same_kind_dependency',
        description:
            'No Bloc, use case, repository or data source depends on another '
            'of its own kind.',
      );

  static const code = LintCode(
    'no_same_kind_dependency',
    'A {0} cannot depend on another {0}.',
    correctionMessage:
        'Move the logic the two share into the layer below: a use case calls '
        'repositories, a repository calls data sources.',
    uniqueName: 'ProjectLints.noSameKindDependency',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final path = context.definingUnit.file.path;
    if (isGeneratedCodeFile(path)) return;
    registry.addClassDeclaration(this, _ClassVisitor(this, path));
  }

  /// The kind of the component whose file is at [uri], or null.
  static ComponentKind? kindOfLibrary(Uri uri) {
    final segments = uri.pathSegments;
    for (var i = 0; i < segments.length - 2; i++) {
      final pair = '${segments[i]}/${segments[i + 1]}';
      switch (pair) {
        case 'domain/usecases':
          return ComponentKind.useCase;
        case 'domain/repositories' || 'data/repositories':
          return ComponentKind.repository;
        case 'data/datasources':
          return ComponentKind.dataSource;
      }
    }
    return null;
  }

  /// The kind of the component whose file is at [filePath], or null.
  static ComponentKind? kindOfPath(String filePath) =>
      kindOfLibrary(Uri.file(p.normalize(filePath)));

  /// The kind of [element]: a Bloc by its supertype, any other by its file.
  static ComponentKind? kindOfElement(Element? element) {
    if (element is! InterfaceElement) return null;
    if (element.allSupertypes.any((type) => type.element.name == 'Bloc')) {
      return ComponentKind.bloc;
    }
    final library = element.library;
    return kindOfLibrary(library.uri);
  }
}

class _ClassVisitor extends SimpleAstVisitor<void> {
  const _ClassVisitor(this.rule, this.filePath);

  final NoSameKindDependencyRule rule;
  final String filePath;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final element = node.declaredFragment?.element;
    if (element == null) return;
    final kind =
        NoSameKindDependencyRule.kindOfElement(element) ??
        NoSameKindDependencyRule.kindOfPath(filePath);
    if (kind == null) return;
    node.accept(_BodyVisitor(rule, kind, element));
  }
}

class _BodyVisitor extends RecursiveAstVisitor<void> {
  _BodyVisitor(this.rule, this.kind, this.owner);

  final NoSameKindDependencyRule rule;
  final ComponentKind kind;
  final InterfaceElement owner;

  @override
  void visitFormalParameterList(FormalParameterList node) {
    if (node.parent is ConstructorDeclaration) {
      for (final parameter in node.parameters) {
        if (_sameKind(parameter.declaredFragment?.element.type)) {
          rule.reportAtNode(parameter, arguments: [kind.label]);
        }
      }
    }
    super.visitFormalParameterList(node);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    if (_sameKind(node.fields.type?.type)) {
      rule.reportAtNode(node, arguments: [kind.label]);
    }
    super.visitFieldDeclaration(node);
  }

  bool _sameKind(DartType? type) {
    if (type == null) return false;
    final element = type.element;
    if (element != null &&
        element != owner &&
        NoSameKindDependencyRule.kindOfElement(element) == kind) {
      return true;
    }
    if (type is InterfaceType) return type.typeArguments.any(_sameKind);
    return false;
  }
}
