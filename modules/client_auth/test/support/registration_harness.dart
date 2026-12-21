import 'package:auto_route/auto_route.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/data/repositories/in_memory_registration_token_repository.dart';
import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart';
import 'package:client_auth/src/common/domain/repositories/registration_token_repository.dart';
import 'package:client_auth/src/common/domain/usecases/load_legal_document_text_use_case.dart';
import 'package:client_auth/src/common/presentation/blocs/legal_document_text/legal_document_text_bloc.dart';
import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart';
import 'package:client_auth/src/features/registration/domain/repositories/registration_repository.dart';
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/update_registration_consents_use_case.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import 'auth_harness.dart' show gateRoutes;

class MockRegistrationRepository extends Mock
    implements RegistrationRepository {}

class MockLegalDocumentsRepository extends Mock
    implements LegalDocumentsRepository {}

class MockLegalDocumentTextRepository extends Mock
    implements LegalDocumentTextRepository {}

/// The consents of the sample data: two required, one optional.
const List<ConsentDocument> currentConsents = [
  ConsentDocument(
    id: 'terms',
    title: 'Terms of use',
    version: '1.0',
    isRequired: true,
  ),
  ConsentDocument(
    id: 'privacy',
    title: 'Privacy policy',
    version: '1.0',
    isRequired: true,
  ),
  ConsentDocument(
    id: 'news',
    title: 'News and offers',
    version: '1.0',
    isRequired: false,
  ),
];

RegistrationData registrationData() =>
    const RegistrationData(consents: currentConsents);

/// A held token, valid for 30 minutes from [now].
RegistrationToken registrationToken(DateTime now) => RegistrationToken(
  value: 'r' * 32,
  expiresAt: now.add(const Duration(minutes: 30)),
);

/// What `RegistrationRepository.register` completes with.
typedef RegisterResult = Either<Failure, String>;

/// A backend failure with [errorCode] and the envelope's context values.
BackendFailure registrationBackendFailure(
  String errorCode, {
  int statusCode = 422,
  DateTime? retryAt,
}) => BackendFailure(
  source: 'test',
  message: 'Backend message',
  details: FailureDetails(
    statusCode: statusCode,
    errorCode: errorCode,
    retryAt: retryAt,
  ),
);

/// The registration in English with the real bloc and use cases on mocked
/// repositories.
class RegistrationHarness {
  RegistrationHarness() {
    // The document sheets read the text from the data source; here it fails,
    // so they show the failure state.
    when(
      () => legalDocumentTexts.document(
        documentId: any(named: 'documentId'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) async => const Left(InvalidResponseFailure(source: 't')));
    GetIt.instance.registerFactory<LegalDocumentTextBloc>(
      () => LegalDocumentTextBloc(
        LoadLegalDocumentTextUseCase(legalDocumentTexts),
      ),
    );
    GetIt.instance.registerFactory<RegistrationBloc>(
      () => RegistrationBloc(
        LoadRegistrationDataUseCase(legalDocuments),
        UpdateRegistrationConsentsUseCase(),
        RegisterUserUseCase(repository, registrationTokens),
      ),
    );
  }

  final legalDocumentTexts = MockLegalDocumentTextRepository();

  final MockRegistrationRepository repository = MockRegistrationRepository();
  final MockLegalDocumentsRepository legalDocuments =
      MockLegalDocumentsRepository();
  final RegistrationTokenRepository registrationTokens =
      InMemoryRegistrationTokenRepository();
  final RecordingNavigationController navigation =
      RecordingNavigationController();

  /// The auth paths the flow pushed, as the app router receives them.
  final List<String> openedPaths = [];
  late RegistrationTestRouter router;

  static void setUpAll() {
    registerFallbackValue(
      const RegistrationSubmission(
        registrationToken: 'token',
        consents: <ConsentDocument>[],
        displayName: 'Name',
      ),
    );
    registerFallbackValue(
      const RegisterUserParams(
        consents: <ConsentDocument>[],
        grantedIds: <String>{},
        displayName: 'Name',
      ),
    );
  }

  /// The repository answers with the current documents.
  void stubData() {
    when(
      () => legalDocuments.currentConsents(
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) async => const Right(currentConsents));
  }

  void answerRegister(RegisterResult result) =>
      when(() => repository.register(any())).thenAnswer((_) async => result);

  Future<void> dispose() async {
    await navigation.dispose();
    await GetIt.instance.reset();
  }

  /// Pumps the registration over a placeholder shell route, so its first
  /// step can close the flow.
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    router = RegistrationTestRouter(openedPaths);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepositoryProvider<NavigationController>.value(
        value: navigation,
        child: MaterialApp.router(
          routerConfig: router.config(
            deepLinkBuilder: (_) => const DeepLink([
              RegistrationShellRoute(),
              RegistrationRoute(),
            ]),
          ),
          theme: DsTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
            ClientAuthLocalizations.delegate,
          ],
          supportedLocales: ClientAuthLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

/// Stands for the shell under the registration.
class RegistrationShellPage extends StatelessWidget {
  const RegistrationShellPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('Shell'));
}

class RegistrationShellRoute extends PageRouteInfo<void> {
  const RegistrationShellRoute() : super(name);

  static const name = 'RegistrationShellRoute';

  static final PageInfo page = PageInfo(
    name,
    builder: (_) => const RegistrationShellPage(),
  );
}

/// The registration of `clientAuthFlowRoutes` over a shell, as the client app
/// stacks it.
class RegistrationTestRouter extends RootStackRouter {
  RegistrationTestRouter(this.openedPaths);

  final List<String> openedPaths;

  @override
  List<AutoRoute> get routes => [
    ...gateRoutes(openedPaths),
    AutoRoute(page: RegistrationShellRoute.page, path: '/', initial: true),
    AutoRoute(
      page: RegistrationRoute.page,
      path: '/test-sign-up',
      children: registrationRoutes,
    ),
  ];
}
