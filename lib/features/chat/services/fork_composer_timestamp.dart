import 'dart:async';

import 'package:fluxer_app/features/chat/presentation/sheets/timestamp_picker_sheet.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';
import 'package:fluxer_app/features/chat/services/timestamp_inline_token.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_scroll.dart';

/// Inserts timestamps into the composer and edits the ones already in it.
extension ForkComposerTimestamp on ComposerContext {
  void forkInsertTimestamp(int epoch, String style) {
    controller.insertTimestamp(epoch, style);
    scheduleComposerScrollToEnd(
      composerScrollController,
      isMounted: () => mounted,
    );
  }

  void forkHandleTimestampTokenTap(TimestampInlineToken token) {
    unawaited(
      TimestampPickerSheet.show(
        context,
        initialEpoch: token.epoch,
        initialStyle: token.style,
        onInsert: (int epoch, String style) {
          token
            ..epoch = epoch
            ..style = style;
          controller.refreshTokens();
        },
      ),
    );
  }
}
