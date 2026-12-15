// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: an animated persona picture plays in someone's "Personas (N)" gallery,
// as it does in chat and on the profile (tyne-chat/tyne#1219), and stops while
// scrolled out of view, as an animated avatar does elsewhere
// (tyne-chat/tyne#625).

import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/profile/domain/persona_gallery.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/persona_gallery_sheet.dart';
import 'package:fluxer_app/features/profile/providers/persona_gallery_view_provider.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast_overlay.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/widgets/fork_pause_when_out_of_view.dart';

import '../../../../fork_support/wait_until.dart';
import '../../../../helpers/open_test_database.dart';
import '../../../../helpers/test_l10n.dart';
import '../widgets/user_profile_view_test.dart' hide main;

/// Someone else's account; the viewer is `forkKUserId`.
const String _ownerId = '2';
const String _listPath = '/users/$_ownerId/personas';

/// Answers the account's list with one persona whose avatar and banner are
/// animated, and 404 for anything else.
class _ListAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bool isList = options.path == _listPath;
    return ResponseBody.fromString(
      jsonEncode(isList ? _listBody : <String, Object?>{}),
      isList ? 200 : 404,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const Map<String, Object?> _listBody = <String, Object?>{
  'display_tag_text': null,
  'display_tag_icon': null,
  'personas': <Map<String, Object?>>[
    <String, Object?>{
      'id': '900',
      'name': 'Fox',
      'visibility': 'public',
      'avatar_hash': 'a_2a7e2e86',
      'banner_hash': 'a_eedd653d',
    },
  ],
};

class _FixedView extends PersonaGalleryViewNotifier {
  _FixedView(this._view);
  final PersonaGalleryView _view;

  @override
  PersonaGalleryView build() => _view;
}

Future<void> _pump(WidgetTester tester, PersonaGalleryView view) async {
  final ScrollController scrollController = ScrollController();
  addTearDown(scrollController.dispose);
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'))
    ..httpClientAdapter = _ListAdapter();
  final colorTheme = buildDarkColorTheme();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...forkUpstream.overrides(),
        fluxerDioProvider.overrideWithValue(dio),
        fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
        personaGalleryViewProvider.overrideWith(() => _FixedView(view)),
      ],
      child: MaterialApp(
        locale: kTestLocale,
        localizationsDelegates: FluxerLocalizations.localizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        theme: buildFluxerTheme(
          colorTheme: colorTheme,
          textTheme: FluxerTextTheme.fromColors(colorTheme),
          layoutTheme: FluxerLayoutTheme.scaled(),
        ),
        home: FluxerToastOverlay(
          child: Scaffold(
            body: PersonaGalleryBody(
              owner: (
                userId: _ownerId,
                isSelf: false,
                name: 'Account Name',
                avatarUrl: null,
                avatarColor: null,
                guildId: null,
              ),
              scrollController: scrollController,
              onClose: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await pumpUntil(
    tester,
    () => find.text('Fox').evaluate().isNotEmpty,
    'the persona list',
  );
}

/// The network images showing [hash], each with whether it pauses out of view.
List<({String url, bool pausesOutOfView})> _images(
  String hash,
) => <({String url, bool pausesOutOfView})>[
  for (final Element element in find.byType(CachedNetworkImage).evaluate())
    if ((element.widget as CachedNetworkImage).imageUrl.contains(hash))
      (
        url: (element.widget as CachedNetworkImage).imageUrl,
        pausesOutOfView:
            element.findAncestorWidgetOfExactType<ForkPauseWhenOutOfView>() !=
            null,
      ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Each test opens a database of its own and never closes it.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  for (final (PersonaGalleryView view, String hash)
      in <(PersonaGalleryView, String)>[
        (PersonaGalleryView.gallery, 'a_eedd653d'),
        (PersonaGalleryView.gallery, 'a_2a7e2e86'),
        (PersonaGalleryView.list, 'a_2a7e2e86'),
        (PersonaGalleryView.avatars, 'a_2a7e2e86'),
      ]) {
    testWidgets(
      'the ${view.name} view plays the animated picture $hash, paused out of '
      'view',
      (WidgetTester tester) async {
        await _pump(tester, view);

        final images = _images(hash);
        expect(images, isNotEmpty);
        for (final image in images) {
          expect(image.url, contains('animated=true'));
          expect(image.pausesOutOfView, isTrue);
        }
      },
    );
  }
}
