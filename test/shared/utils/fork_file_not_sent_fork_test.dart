// Fork: a message or edit that the server refuses because of one of its files names that file.

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/router/shell_navigator_keys.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';
import 'package:fluxer_app/shared/utils/fork_file_not_sent.dart';

import '../../helpers/test_l10n.dart';

DioException _refusal(int status, Object? body) {
  final RequestOptions request = RequestOptions(path: '/channels/1/messages');
  return DioException(
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: body,
    ),
    type: DioExceptionType.badResponse,
  );
}

DioException _cannot(String filename, String? mediaType) =>
    _refusal(400, <String, Object?>{
      'code': 'ATTACHMENT_CANNOT_BE_PROCESSED',
      'message': 'as the server puts it',
      'filename': filename,
      'media_type': mediaType,
    });

DioException _busy(String filename) => _refusal(503, <String, Object?>{
  'code': 'MEDIA_PROCESSING_BUSY',
  'message': 'as the server puts it',
  'filename': filename,
  'media_type': 'image',
});

Widget _app({required Widget home}) {
  final colorTheme = buildDarkColorTheme();
  return ProviderScope(
    child: MaterialApp(
      navigatorKey: rootNavigatorKey,
      locale: kTestLocale,
      localizationsDelegates: fluxerLocalizationsDelegates,
      supportedLocales: FluxerLocalizations.supportedLocales,
      theme: buildFluxerTheme(
        colorTheme: colorTheme,
        textTheme: FluxerTextTheme.fromColors(colorTheme),
        layoutTheme: FluxerLayoutTheme.scaled(),
      ),
      home: home,
    ),
  );
}

void main() {
  test('each refusal has its own text, with the name of the file', () {
    expect(
      forkFileNotSentText(testL10n, _busy('a.png')),
      testL10n.fork.fileNotSentBusy('a.png'),
    );
    for (final String? picture in <String?>['image', null, 'new']) {
      expect(
        forkFileNotSentText(testL10n, _cannot('a.png', picture)),
        testL10n.fork.fileNotSentPicture('a.png'),
      );
    }
    for (final String recording in <String>['video', 'audio']) {
      expect(
        forkFileNotSentText(testL10n, _cannot('a.mp4', recording)),
        testL10n.fork.fileNotSentRecording('a.mp4'),
      );
    }
  });

  test('another error has none', () {
    final List<Object> others = <Object>[
      _refusal(503, null),
      _refusal(503, 'Service Unavailable'),
      _refusal(503, <String, Object?>{'code': 'MEDIA_PROCESSING_BUSY'}),
      _refusal(400, <String, Object?>{
        'code': 'FILE_SIZE_TOO_LARGE',
        'filename': 'a.png',
      }),
      DioException(
        requestOptions: RequestOptions(path: '/'),
        type: DioExceptionType.receiveTimeout,
      ),
      StateError('a.png'),
    ];
    for (final Object error in others) {
      expect(forkFileNotSentText(testL10n, error), isNull, reason: '$error');
      expect(forkTellFileNotSent(error), isFalse, reason: '$error');
    }
  });

  test('a send and an edit keep their titles', () {
    for (final ApiErrorAction action in <ApiErrorAction>[
      ApiErrorAction.sendMessage,
      ApiErrorAction.editMessage,
    ]) {
      final ApiErrorPresentation general = presentApiErrorFrom(
        testL10n,
        action,
        _refusal(500, null),
      );
      final ApiErrorPresentation named = presentApiErrorFrom(
        testL10n,
        action,
        _cannot('a.png', 'image'),
      );
      expect(named, isA<ApiErrorDialog>());
      expect(
        (named as ApiErrorDialog).title,
        (general as ApiErrorDialog).title,
      );
      expect(named.body, testL10n.fork.fileNotSentPicture('a.png'));
      expect(named.body, isNot(general.body));
    }
  });

  testWidgets('it is said once the sheet it was sent from has closed', (
    WidgetTester tester,
  ) async {
    late BuildContext sheet;
    await tester.pumpWidget(_app(home: const Scaffold()));
    final Finder dialog = find.text(
      testL10n.fork.fileNotSentRecording('clip.mp4'),
    );

    showModalBottomSheet<void>(
      context: rootNavigatorKey.currentContext!,
      builder: (BuildContext context) {
        sheet = context;
        return const Text('sheet');
      },
    ).ignore();
    await tester.pumpAndSettle();
    expect(
      forkTellFileNotSent(_cannot('clip.mp4', 'video'), sheet: sheet),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);

    Navigator.of(sheet).pop();
    await tester.pumpAndSettle();
    expect(find.text('sheet'), findsNothing);
    expect(dialog, findsOneWidget);

    await tester.tap(find.text(testL10n.uiUnderstood));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);

    // The sheet is gone by now.
    expect(
      forkTellFileNotSent(_cannot('clip.mp4', 'video'), sheet: sheet),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
  });

  testWidgets('it is said to somebody who went on to another channel', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(home: const Scaffold()));
    final ViewModelContext elsewhere = ViewModelContext(
      read: () => const ChatViewState(
        channelId: 'another',
        messages: <Message>[],
        replyingTo: null,
        replyMentioning: true,
        editingMessage: null,
        messageText: '',
        scrollToBottomSignal: 0,
        isLoading: false,
        isSyncingMessages: false,
        isLoadingMore: false,
        isLoadingNewer: false,
        hasMoreMessages: false,
        hasMoreNewerMessages: false,
        errorMessage: null,
      ),
      write: (ChatViewState _) => fail('the message is not in this channel'),
      ref: () => fail('nothing is asked of this channel'),
    );

    elsewhere.sender.handleSendFailure('sent before', StateError('no file'));
    await tester.pumpAndSettle();
    expect(find.text(testL10n.uiUnderstood), findsNothing);

    elsewhere.sender.handleSendFailure('sent before', _busy('a.png'));
    await tester.pumpAndSettle();
    expect(find.text(testL10n.fork.fileNotSentBusy('a.png')), findsOneWidget);
  });
}
