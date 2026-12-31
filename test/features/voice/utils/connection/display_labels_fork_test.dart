import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/voice/domain/connect_failure.dart';
import 'package:fluxer_app/features/voice/domain/connection_display.dart';
import 'package:fluxer_app/features/voice/utils/connection/display_labels.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';

// Upstream's texts about a call in trouble name its own app (tyne-chat/tyne#1492).
void main() {
  test('no text about a call in trouble names Fluxer, in any language', () {
    for (final Locale locale in FluxerLocalizations.supportedLocales) {
      final FluxerLocalizations l10n = lookupFluxerLocalizations(locale);
      final List<String> texts = <String>[
        for (final ConnectionStatus status in ConnectionStatus.values)
          connectionHint(l10n, ConnectionDisplay(status: status)),
        for (final VoiceConnectFailure? failure in <VoiceConnectFailure?>[
          null,
          ...VoiceConnectFailure.values,
        ]) ...<String>[
          connectFailureTitle(l10n, failure),
          connectFailureReason(l10n, failure),
          connectFailureAdvice(l10n, failure),
        ],
      ];
      expect(
        texts.where((String text) => text.contains('Fluxer')),
        isEmpty,
        reason: '$locale',
      );
      expect(texts.where((String text) => text.contains('Tyne')), isNotEmpty);
    }
  });
}
