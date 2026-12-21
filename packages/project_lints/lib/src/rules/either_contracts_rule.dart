import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:path/path.dart' as p;
import 'package:project_lints/src/rules/generated_file.dart';

/// Reports an abstract member of a domain contract (a repository, store,
/// gateway, service or provider) whose return type is not `FutureEither`,
/// `Either` or `StreamEither`: a contract never throws, its failures are
/// values.
///
/// A contract with no asynchronous member (no `Future` or `FutureEither`
/// return type) holds the current state in memory: it does no I/O and cannot
/// fail, so it keeps plain return types (getters, a `Stream` of values, a
/// `void` write). In any contract a getter and a `void` method read and write
/// the state the repository holds in memory, so they are exempt too: a
/// repository that also does I/O keeps its cache members plain, and every
/// other member returns `Either`.
class EitherContractsRule extends AnalysisRule {
  EitherContractsRule()
    : super(
        name: 'either_contracts',
        description:
            'Domain contracts return FutureEither, Either or StreamEither.',
      );

  static const code = LintCode(
    'either_contracts',
    'A domain contract returns FutureEither, Either or StreamEither.',
    correctionMessage:
        'Return FutureEither<T>, Either<Failure, T> or StreamEither<T> and '
        'catch in the data implementation.',
    uniqueName: 'ProjectLints.eitherContracts',
  );

  static const _contractDirectories = {
    'repositories',
    'gateways',
    'services',
    'providers',
  };

  static const _allowedTypes = {'FutureEither', 'Either', 'StreamEither'};

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final path = context.definingUnit.file.path;
    if (isGeneratedCodeFile(path) || !isContractFile(path)) return;
    registry.addMethodDeclaration(this, _ContractMemberVisitor(this));
  }

  /// Whether [filePath] holds domain contracts: a file in
  /// `domain/{repositories,gateways,services,providers}`, directly in
  /// `domain/`, or in a shared `lib/src/repositories`.
  static bool isContractFile(String filePath) {
    final parts = p.split(p.normalize(filePath));
    final directories = parts.sublist(0, parts.length - 1);
    if (directories.isNotEmpty && directories.last == 'domain') return true;
    for (var i = 0; i < directories.length - 1; i++) {
      final next = directories[i + 1];
      if (directories[i] == 'domain' && _contractDirectories.contains(next)) {
        return true;
      }
      if (directories[i] == 'src' && next == 'repositories') return true;
    }
    return false;
  }

  /// Whether [contract] is an in-memory repository: none of its abstract
  /// members is asynchronous.
  static bool isInMemory(ClassDeclaration contract) {
    for (final member in contract.body.members) {
      if (member is! MethodDeclaration || !member.isAbstract) continue;
      if (_isAsynchronous(member.returnType)) return false;
    }
    return true;
  }

  /// Whether [type] is `void`: a synchronous write of held state.
  static bool isVoid(TypeAnnotation? type) =>
      type is NamedType && type.name.lexeme == 'void';

  static bool _isAsynchronous(TypeAnnotation? type) {
    if (type is! NamedType) return false;
    final name = type.name.lexeme;
    return name == 'Future' || name == 'FutureEither';
  }

  /// Whether [type] is `FutureEither`, `Either`, `StreamEither`, or a
  /// `Future`/`Stream` of `Either`.
  static bool isAllowed(TypeAnnotation? type) {
    if (type is! NamedType) return false;
    final name = type.name.lexeme;
    if (_allowedTypes.contains(name)) return true;
    if (name != 'Future' && name != 'Stream') return false;
    final arguments = type.typeArguments?.arguments;
    if (arguments == null || arguments.length != 1) return false;
    final inner = arguments.single;
    return inner is NamedType && inner.name.lexeme == 'Either';
  }
}

class _ContractMemberVisitor extends SimpleAstVisitor<void> {
  const _ContractMemberVisitor(this.rule);

  final EitherContractsRule rule;

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (node.isComplete || node.isSetter || node.isOperator) return;
    if (node.isStatic || node.parent?.parent is! ClassDeclaration) return;
    if (EitherContractsRule.isAllowed(node.returnType)) return;
    if (node.isGetter || EitherContractsRule.isVoid(node.returnType)) return;
    final owner = node.parent?.parent;
    if (owner is ClassDeclaration && EitherContractsRule.isInMemory(owner)) {
      return;
    }
    rule.reportAtToken(node.name);
  }
}
