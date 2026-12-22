import 'package:core/utils/typedef.dart';

abstract class UseCase<T, Params> {
  const UseCase();

  FutureEither<T> call(Params params);
}

abstract interface class ObservableUseCase<T, Params> {
  StreamEither<T> connect(Params params);
  Future<void> disconnect();
}

class NoParams {
  const NoParams();
}
