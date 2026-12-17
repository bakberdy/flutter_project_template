import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:path/path.dart' as p;
import 'package:project_lints/src/rules/generated_file.dart';

/// Reports a `try` in a file under `domain/usecases/`: a use case holds
/// business logic only. Repository contracts return `Either` and never throw,
/// their implementations catch, and a business fallback is written on the
/// result (`fold`, `getOrElse`).
class NoTryInUseCasesRule extends AnalysisRule {
  NoTryInUseCasesRule()
    : super(
        name: 'no_try_in_use_cases',
        description:
            'Keeps exception handling out of use cases: the data layer '
            'catches and returns Either.',
      );

  static const code = LintCode(
    'no_try_in_use_cases',
    'Avoid try in a use case.',
    correctionMessage:
        'Catch in the data implementation, return Either from the contract '
        'and write the fallback with fold or getOrElse.',
    uniqueName: 'ProjectLints.noTryInUseCases',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final path = context.definingUnit.file.path;
    if (isGeneratedCodeFile(path) || !isUseCaseFile(path)) return;
    registry.addTryStatement(this, _NoTryVisitor(this));
  }

  /// Whether [filePath] lies under a `domain/usecases` directory.
  static bool isUseCaseFile(String filePath) {
    final parts = p.split(p.normalize(filePath));
    for (var i = 0; i < parts.length - 1; i++) {
      if (parts[i] == 'domain' && parts[i + 1] == 'usecases') return true;
    }
    return false;
  }
}

class _NoTryVisitor extends SimpleAstVisitor<void> {
  const _NoTryVisitor(this.rule);

  final NoTryInUseCasesRule rule;

  @override
  void visitTryStatement(TryStatement node) {
    rule.reportAtToken(node.tryKeyword);
  }
}
