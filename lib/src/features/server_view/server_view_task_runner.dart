import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';

typedef ServerViewTaskRunner =
    Future<T> Function<T>(Future<T> Function(ActiveAccount active) action);
