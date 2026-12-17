import 'package:auto_route/auto_route.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart';
import 'package:client_auth/src/common/domain/usecases/load_legal_document_text_use_case.dart';
import 'package:client_auth/src/common/presentation/blocs/legal_document_text_cubit.dart';
import 'package:client_auth/src/features/auth/data/storage/in_memory_registration_token_holder.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart';
import 'package:client_auth/src/features/registration/domain/repositories/registration_repository.dart';
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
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

class MockCatalogRepository extends Mock implements CatalogRepository {}

class MockGuestChoicesStore extends Mock implements GuestChoicesStore {}

/// The current documents of the backend's static reader.
final List<LegalDocument> currentDocuments = [
  for (final type in LegalDocumentType.values)
    LegalDocument(type: type, version: '1.0', title: 'Title ${type.name}'),
];

const almaty = CatalogCity(
  id: '2a28dc09-fb56-53ec-ad97-5bca5d84256a',
  slug: 'almaty',
  name: 'Almaty',
  isDefault: true,
);

const volleyball = CatalogCategory(
  id: '11111111-1111-5111-8111-111111111111',
  slug: 'volleyball',
  name: 'Volleyball',
  position: 0,
);

RegistrationData registrationData({
  List<CatalogCategory> categories = const [],
  GuestChoices guestChoices = const GuestChoices(),
}) => RegistrationData(
  documents: currentDocuments,
  cities: const [almaty],
  categories: categories,
  defaultCityId: almaty.id,
  guestChoices: guestChoices,
);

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
    when(guestChoices.read)
        .thenAnswer((_) async => const Right(GuestChoices()));
    // The document sheets read the text from the server; here it fails, so
    // they keep the local summary.
    when(
      () => legalDocumentTexts.currentDocumentId(
        type: any(named: 'type'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) async => const Left(InvalidResponseFailure(source: 't')));
    GetIt.instance.registerFactory<LegalDocumentTextCubit>(
      () => LegalDocumentTextCubit(
        LoadLegalDocumentTextUseCase(legalDocumentTexts),
      ),
    );
    GetIt.instance.registerFactory<RegistrationBloc>(
      () => RegistrationBloc(
        LoadRegistrationDataUseCase(legalDocuments, catalogs, guestChoices),
        RegisterUserUseCase(repository, tokenHolder),
      ),
    );
  }

  final guestChoices = MockGuestChoicesStore();
  final legalDocumentTexts = MockLegalDocumentTextRepository();

  final MockRegistrationRepository repository = MockRegistrationRepository();
  final MockLegalDocumentsRepository legalDocuments =
      MockLegalDocumentsRepository();
  final MockCatalogRepository catalogs = MockCatalogRepository();
  final RegistrationTokenHolder tokenHolder = InMemoryRegistrationTokenHolder();
  final CoreNavigationBloc navigation = CoreNavigationBloc();

  /// The auth paths the flow pushed, as the app router receives them.
  final List<String> openedPaths = [];
  late RegistrationTestRouter router;

  static void setUpAll() {
    registerFallbackValue(
      RegistrationSubmission(
        registrationToken: 'token',
        c5Granted: false,
        documents: const [],
        dateOfBirth: DateTime(2000),
        displayName: 'Name',
        interestIds: const [],
        cityId: almaty.id,
      ),
    );
    registerFallbackValue(
      RegisterUserParams(
        c1Granted: true,
        c5Granted: false,
        documents: const [],
        dateOfBirth: DateTime(2000),
        displayName: 'Name',
        interestIds: const [],
        cityId: almaty.id,
      ),
    );
  }

  /// The repositories answer with the current documents, Almaty and
  /// [categories].
  void stubData({List<CatalogCategory> categories = const []}) {
    when(
      () => legalDocuments.currentDocuments(
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) async => Right(currentDocuments));
    when(() => catalogs.cities(languageCode: any(named: 'languageCode')))
        .thenAnswer((_) async => const Right([almaty]));
    when(() => catalogs.categories(languageCode: any(named: 'languageCode')))
        .thenAnswer((_) async => Right(categories));
  }

  void answerRegister(RegisterResult result) =>
      when(() => repository.register(any())).thenAnswer((_) async => result);

  Future<void> dispose() async {
    await navigation.close();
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
      BlocProvider.value(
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

/// Stands for the guest shell under the registration.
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
