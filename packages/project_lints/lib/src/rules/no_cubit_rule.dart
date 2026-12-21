import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:project_lints/src/rules/generated_file.dart';

/// Reports a class that extends `Cubit`: presentation state is always a
/// `Bloc<Event, State>`.
class NoCubitRule extends AnalysisRule {
  NoCubitRule()
    : super(
        name: 'no_cubit',
        description: 'Presentation state is a Bloc, never a Cubit.',
      );

  static const code = LintCode(
    'no_cubit',
    'Use a Bloc<Event, State> instead of a Cubit.',
    correctionMessage:
        'Turn each public method into an event and keep the Bloc, its '
        'events and its state in separate files.',
    uniqueName: 'ProjectLints.noCubit',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (isGeneratedCodeFile(context.definingUnit.file.path)) return;
    registry.addClassDeclaration(this, _NoCubitVisitor(this));
  }
}

class _NoCubitVisitor extends SimpleAstVisitor<void> {
  const _NoCubitVisitor(this.rule);

  final NoCubitRule rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final superclass = node.extendsClause?.superclass;
    if (superclass == null) return;
    final isCubit =
        superclass.name.lexeme == 'Cubit' ||
        (node.declaredFragment?.element.allSupertypes.any(
              (type) => type.element.name == 'Cubit',
            ) ??
            false);
    if (isCubit) rule.reportAtNode(superclass);
  }
}
