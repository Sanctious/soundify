import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import 'auth_api.dart';
import 'auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    AuthApi(ref.watch(dioProvider)),
    ref.watch(tokenStorageProvider),
  ),
);
