import 'package:pterodactyl_mobile/src/features/credentials/models/active_account.dart';

sealed class LoginOutcome {
  const LoginOutcome();
}

class LoginSucceeded extends LoginOutcome {
  const LoginSucceeded(this.activeAccount);

  final ActiveAccount activeAccount;
}

class LoginNeedsTwoFactor extends LoginOutcome {
  const LoginNeedsTwoFactor({
    required this.baseUri,
    required this.profileId,
    required this.confirmationToken,
    this.csrfToken,
  });

  final Uri baseUri;
  final String profileId;
  final String confirmationToken;
  final String? csrfToken;
}

class LoginNeedsRecaptcha extends LoginOutcome {
  const LoginNeedsRecaptcha({
    required this.baseUri,
    required this.profileId,
    required this.siteKey,
  });

  final Uri baseUri;
  final String profileId;
  final String siteKey;
}

class LoginNeedsCloudflareAccess extends LoginOutcome {
  const LoginNeedsCloudflareAccess({
    required this.baseUri,
    required this.profileId,
  });

  final Uri baseUri;
  final String profileId;
}

class RecaptchaConfig {
  const RecaptchaConfig({required this.enabled, required this.siteKey});

  final bool enabled;
  final String siteKey;
}
