import 'dart:async';

import 'package:fpdart/fpdart.dart';

import '../error/error_mapper.dart';
import '../error/failures.dart';

extension StreamEitherX<T> on Stream<T> {
  /// Datos → `Right`, errores → `Left(Failure)`, sin cortar el stream.
  Stream<Either<Failure, T>> asEither() {
    return transform(
      StreamTransformer<T, Either<Failure, T>>.fromHandlers(
        handleData: (T data, EventSink<Either<Failure, T>> sink) {
          sink.add(Right(data));
        },
        handleError: (Object error, StackTrace _, sink) {
          sink.add(Left(mapErrorToFailure(error)));
        },
      ),
    );
  }
}
