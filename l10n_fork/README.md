# Fork-only translations

Strings that exist only in this fork live here, one `fork_<locale>.arb` per locale, with
`fork_en.arb` as the template. The upstream catalogues in `lib/l10n` (and their generated code)
are never edited by the fork, so they stay identical to upstream and cannot conflict on rebase.

To add or change a fork string:

1. Add the key to `fork_en.arb` (with its `@key` metadata) and to every other `fork_<locale>.arb`
   (Tyne's own terms, such as persona and signal bar, take the words in the web's
   [glossary](https://github.com/tyne-chat/tyne/blob/tyne/fluxer_app/src/features/i18n/fork_locales/GLOSSARY.md), which both apps follow)
   with a real translation. Do not copy the English text; if a value really is the same word in a
   language, list the key under that locale in `reviewed_unchanged.json`.
2. Run `bash tool/fork_l10n.sh` and commit `lib/l10n_fork/generated`.
3. Use it as `l10n.fork.myKey`, importing
   `package:fluxer_app/l10n_fork/fork_localizations_x.dart`.
4. `flutter test test/l10n_fork` checks that every locale has every key, that no value is empty or
   an untranslated English copy, and that placeholders match.
5. `dart run tool/fork_string_lint.dart` reports hard-coded user-facing strings on the fork's lines,
   which never reach a catalogue and so are invisible to step 4. Mark a literal that is
   deliberately not translated with `// i18n-ignore: <reason>`.

Never add fork keys to `lib/l10n/*.arb`.

An upstream string that names Fluxer where Tyne users see it is replaced the same way: a fork key
named after it with `Tyne` appended (`gatewayOfflineToast` becomes `gatewayOfflineToastTyne`),
read in place of the upstream one. The `upstream-brand-string` lint (`tool/fork_lint.dart`) reports
reads of such upstream strings; the ones Tyne users never see are recorded in
`tool/fork_lint_reviewed.json` (tyne-chat/tyne#1067).
