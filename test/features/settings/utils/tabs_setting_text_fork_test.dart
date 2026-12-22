// Fork: the accounts setting's description names Tyne, not Fluxer
// (tyne-chat/tyne#1067).
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/settings/utils/user_settings/tabs_setting_text.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';

import '../../../helpers/test_l10n.dart';

void main() {
  test('the accounts setting on a computer names Tyne', () {
    expect(
      accountsSettingDescription(testL10n),
      testL10n.fork.accountsSettingDescriptionTyne,
    );
  });
}
