import 'error_mapper.dart';

/// Runs [request] and rethrows any failure as an [AppException].
Future<T> guardApi<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on Object catch (e) {
    throw ErrorMapper.map(e);
  }
}
