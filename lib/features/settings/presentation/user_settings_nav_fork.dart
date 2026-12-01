import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/instance/fork_fluxer_hosted_provider.dart';
import 'package:fluxer_app/features/settings/presentation/user_settings_nav.dart'
    show kFluxerFeedbackUrl;

// Fork: the settings rows that open Fluxer's pages. This build is Tyne's app,
// and its default instance is Tyne's own, which upstream takes for Fluxer's
// main instance (tyne-chat/tyne#1021, #1022).

/// Where feedback about Tyne goes.
const String kForkFeedbackUrl = 'https://github.com/tyne-chat/tyne/issues';

/// The app's own privacy policy, which applies whatever the instance.
const String kForkAppPrivacyPolicyUrl =
    'https://github.com/tyne-chat/tyne-mobile/blob/tyne/PRIVACY.md';

/// Where "Give feedback" goes: Fluxer's feedback board on an instance Fluxer
/// hosts, as upstream, and Tyne's issues everywhere else.
String forkFeedbackUrl(WidgetRef ref) =>
    ref.read(forkInstanceIsFluxerHostedProvider)
    ? kFluxerFeedbackUrl
    : kForkFeedbackUrl;
