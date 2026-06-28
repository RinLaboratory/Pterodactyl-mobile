import './panel_profile.dart';
import './account_profile.dart';

class ActiveAccount {
  const ActiveAccount({required this.panel, required this.account});

  final PanelProfile panel;
  final AccountProfile account;

  Uri get baseUri => Uri.parse(panel.baseUrl);
  String get profileId => account.id;
}
