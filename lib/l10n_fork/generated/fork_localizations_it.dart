// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class ForkLocalizationsIt extends ForkLocalizations {
  ForkLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Cambia persona';

  @override
  String get chatAttachmentPanelVoice => 'Voce';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Pulsante selettore rapido';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Sostituisci il pulsante dei messaggi vocali nel campo di testo con un selettore rapido per una navigazione veloce';

  @override
  String get userSettingsCheckForUpdates => 'Controlla aggiornamenti';

  @override
  String get userSettingsCheckingForUpdates =>
      'Controllo aggiornamenti in corso…';

  @override
  String get userSettingsAppUpToDate => 'Tyne è aggiornato';

  @override
  String get userSettingsUpdateAvailableTitle => 'Aggiornamento disponibile';

  @override
  String get userSettingsUpdateDownloadAction => 'Scarica e installa';

  @override
  String get userSettingsUpdateInstallAction => 'Installa aggiornamento';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Download aggiornamento in corso ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Impossibile verificare o scaricare l\'aggiornamento.';

  @override
  String get personaSelectTitle => 'Seleziona persona';

  @override
  String get personaSettingsHeader => 'Impostazioni personas';

  @override
  String get personaManageAction => 'Gestisci';

  @override
  String get personaSearchPlaceholder => 'Cerca personas, tag, pronomi...';

  @override
  String get personaModeManual => 'Manuale';

  @override
  String get personaModeLast => 'Usata di recente';

  @override
  String get personaModeManualDescription =>
      'Invia sempre come persona selezionata finché non viene modificata.';

  @override
  String get personaModeLastDescription =>
      'Passa automaticamente alla persona usata nel tuo ultimo messaggio.';

  @override
  String get personaRecentHeader => 'PERSONAS RECENTI';

  @override
  String personaAllHeader(int count) {
    return 'TUTTE LE PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'RISULTATI DELLA RICERCA ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Account principale (Predefinito)';

  @override
  String get personaEmptyState =>
      'Nessuna persona ancora configurata. Creane una tramite Gestisci personas.';

  @override
  String get personaEmptySearch => 'Nessuna persona corrispondente trovata.';

  @override
  String get personaEditTitle => 'Modifica persona';

  @override
  String get personaCreateTitle => 'Crea persona';

  @override
  String get personaDisplayNameLabel => 'Nome visualizzato';

  @override
  String get personaPronounsLabel => 'Pronomi';

  @override
  String get personaPronounsHint => 'es. lei/lui';

  @override
  String get personaAliasesLabel => 'Alias';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Altri nomi con cui trovare questa persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Aggiungi alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Rimuovi alias';

  @override
  String get personaBioHint => 'Racconta agli altri di questa persona...';

  @override
  String get personaUpdatedToast => 'Persona aggiornata';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Impossibile aggiornare la persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Nome della persona';

  @override
  String personaSendingAsTag(String name) {
    return 'Invio come $name (Corrispondenza per tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Invio come $name (Fissata)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Invio come $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Pubblicazione come $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Invio come @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Non inviato: le tue persona non sono ancora state caricate.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Non inviato: le tue persona non sono ancora state caricate. Inviarlo come @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Invia comunque';

  @override
  String get personaMainAccount => 'Account principale';

  @override
  String get personaEditPersona => 'Modifica persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configura la modalità persona attiva, il tag di visualizzazione personalizzato e gestisci le singole personas.';

  @override
  String get personaDisplayTagSection => 'Tag di visualizzazione';

  @override
  String get personaDisplayTagDescription =>
      'Il tag di visualizzazione apparirà accanto a tutti i nomi delle personas nei messaggi. Se non imposti alcun tag, verrà mostrata l\'immagine del profilo del tuo account.';

  @override
  String get personaDisplayTagLabel => 'Testo del tag di visualizzazione';

  @override
  String get personaDisplayTagHint => 'es. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Icona del tag di visualizzazione';

  @override
  String get personaUploadTagIcon => 'Carica icona';

  @override
  String get personaChangeTagIcon => 'Cambia icona';

  @override
  String get personaRemoveTagIcon => 'Rimuovi icona';

  @override
  String get personaChatPreviewTitle => 'Anteprima della chat';

  @override
  String get personaChatPreviewSampleMessage =>
      'Ciao! Questa è un\'anteprima di come appaiono i messaggi con il tuo tag di visualizzazione e la persona attiva.';

  @override
  String get personaListTitle => 'Personas configurate';

  @override
  String get personaAddButton => 'Aggiungi persona';

  @override
  String get personaActiveBadge => 'Attiva';

  @override
  String get personaMakeActive => 'Imposta come attiva';

  @override
  String get personaDeleteTitle => 'Elimina persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Vuoi davvero eliminare \"$name\"? Potrai ripristinare le persona eliminate più tardi in Impostazioni › Personas, sotto Persona eliminate.';
  }

  @override
  String get personaDeleteConfirm => 'Elimina';

  @override
  String get personaDeletedToast => 'Persona eliminata';

  @override
  String get personaCreatedToast => 'Persona creata';

  @override
  String personaCreateFailedToast(String error) {
    return 'Impossibile creare la persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Cambia avatar';

  @override
  String get personaRemoveAvatar => 'Rimuovi avatar';

  @override
  String get personaUploadAvatar => 'Carica avatar';

  @override
  String get personaTagsLabel => 'Tag di persona';

  @override
  String get personaAutoTagDisabledLabel =>
      'Non riconoscere i tag di questa persona';

  @override
  String get personaAutoTagDisabledDescription =>
      'Digitare uno di questi tag non passerà a questa persona. Il tag viene inviato così come è scritto.';

  @override
  String get personaTagPrefixLabel => 'Prefisso';

  @override
  String get personaTagSuffixLabel => 'Suffisso';

  @override
  String get personaVisibilityLabel => 'Visibilità';

  @override
  String get personaVisibilityUnlisted => 'Non in elenco';

  @override
  String get personaVisibilityPublic => 'Pubblica';

  @override
  String get personaVisibilityPrivate => 'Privata';

  @override
  String get personaNameRequired =>
      'Inserisci un nome visualizzato per la persona';

  @override
  String get personaNameTooLong =>
      'Il nome visualizzato della persona deve contenere massimo 100 caratteri';

  @override
  String get personaTagPrefixTooLong =>
      'Il prefisso del tag della persona deve contenere massimo 32 caratteri';

  @override
  String get personaTagSuffixTooLong =>
      'Il suffisso del tag della persona deve contenere massimo 32 caratteri';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Il tag \'$tag\' è già utilizzato da \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Inserisci timestamp';

  @override
  String get chatAttachmentSendVoiceMessage => 'Invia messaggio vocale';

  @override
  String get timestampPickerTitle => 'Inserisci timestamp';

  @override
  String get timestampPickerInsert => 'Inserisci';

  @override
  String get timestampCopied => 'Timestamp copiato';

  @override
  String get timestampPickerTimeLabel => 'Ora';

  @override
  String get timestampPickerDateLabel => 'DATA';

  @override
  String get timestampPickerTimeSectionLabel => 'ORA';

  @override
  String get timestampPickerTimezoneLabel => 'FUSO ORARIO';

  @override
  String get timestampPickerFormatPreviewLabel => 'ANTEPRIMA FORMATO';

  @override
  String get timestampPickerNlpPlaceholder =>
      'es. domani alle 15:00, tra 2 ore, adesso';

  @override
  String get timestampPickerSearchTimezones => 'Cerca fusi orari...';

  @override
  String get userProfileTimezoneSettingLabel => 'Fuso orario';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Usato per mostrare la tua ora locale sul tuo profilo.';

  @override
  String get userProfileTimezoneNone => 'Nessuno';

  @override
  String get chatReactAs => 'Reagisci come...';

  @override
  String get emojiCopy => 'Copia emoji';

  @override
  String get emojiCopyLink => 'Copia link';

  @override
  String get emojiMarkFrequentlyUsed => 'Segna come usata spesso';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Non segnare più come usata spesso';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Segna come usata spesso da questa persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Non segnare più come usata spesso da questa persona';

  @override
  String get personaSignatureEmojisLabel => 'Emoji distintive';

  @override
  String get personaSignatureEmojisDescription =>
      'Reagire con un\'emoji distintiva reagirà sempre come questa persona, indipendentemente dalla persona attiva.';

  @override
  String get personaAddSignatureEmoji => 'Aggiungi emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Questa emoji è già stata aggiunta come emoji distintiva';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Emoji distintiva già in uso dalla persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Rimuovi emoji distintiva';

  @override
  String get signalBarLabel => 'Barra dei segnali';

  @override
  String get signalBarShow => 'Mostra barra dei segnali';

  @override
  String get signalBarHide => 'Nascondi barra dei segnali';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Nessuno ha attivato questo segnale';

  @override
  String get signalBarReset => 'Reimposta il segnale per tutti';

  @override
  String signalBarTurnOff(String name) {
    return 'Disattiva $name';
  }

  @override
  String get signalBarDmTurnOn => 'Attiva barra dei segnali';

  @override
  String get signalBarDmTurnOff => 'Disattiva barra dei segnali';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Usa $domain per l’istanza predefinita, oppure l’URL esatto di un’altra istanza.';
  }

  @override
  String get instanceResetToDefault => 'Ripristina l’istanza predefinita';

  @override
  String get personaScopeTitle => 'La persona si applica a';

  @override
  String get personaScopeGlobal => 'Ovunque';

  @override
  String get personaScopeGlobalDescription =>
      'Una sola persona per tutti i canali.';

  @override
  String get personaScopeChannel => 'In ogni canale';

  @override
  String get personaScopeChannelDescription =>
      'Ogni canale mantiene la propria persona. I nuovi canali partono con il tuo account.';

  @override
  String get personaActiveForChannel => 'Persona attiva per questo canale';

  @override
  String get personaPickerChannelOnly => 'Solo per questo canale';

  @override
  String get personaProfilePrivate => 'Il profilo di questa persona è privato.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Il file immagine è troppo grande. Scegli un file più piccolo di $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Cerca KLIPY';

  @override
  String get appUpdateDownloadFailed =>
      'Impossibile scaricare l\'aggiornamento';

  @override
  String get appUpdateInstallFailed =>
      'Impossibile installare l\'aggiornamento';

  @override
  String get personaChangeMessageFailed =>
      'Impossibile cambiare la persona del messaggio';

  @override
  String get personaActiveCleared => 'Persona attiva rimossa';

  @override
  String get klipyPoweredBy => 'Fornito da KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Coppia di tag \'$pattern\' duplicata su questa persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Aggiungi coppia di tag ($count/5)';
  }

  @override
  String get personaTagExampleText => 'testo';

  @override
  String get personaPreviewNameFallback => 'Utente';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne si è chiuso in modo imprevisto. Condividere dati anonimi su arresti anomali ed errori ci aiuta a risolvere i problemi più velocemente.';

  @override
  String get crashReportingSectionDescription =>
      'Aiuta a correggere i bug di Tyne condividendo dati su arresti anomali e prestazioni. È disattivato per impostazione predefinita.';

  @override
  String get crashReportingDescription =>
      'I report vengono inviati al sistema di tracciamento degli errori di Tyne stesso, anche quando hai effettuato l\'accesso a un\'altra istanza. Non includono nomi di istanze, ID o contenuti dei messaggi.';

  @override
  String get instanceStatusSignalLink =>
      'Unisciti alla nostra chat Signal per gli aggiornamenti';

  @override
  String get instanceOutageBody => 'Tentativo di riconnessione…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain è in manutenzione. Tyne si riconnetterà da solo appena tornerà disponibile.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Impossibile eseguire /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Il suo script ha un problema.';

  @override
  String guildCommandOneLine(String name) {
    return 'Ciò che scrivi dopo /$name deve stare su una riga.';
  }

  @override
  String get permissionCreateCommands => 'Crea comandi';

  @override
  String get permissionManageCommands => 'Gestisci comandi';

  @override
  String get permissionUseExternalCommands => 'Usa comandi esterni';

  @override
  String get permissionCreateCommandsDescription =>
      'Crea comandi per questa community e modifica o elimina i tuoi.';

  @override
  String get permissionManageCommandsDescription =>
      'Modifica o elimina i comandi di chiunque in questa community.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Usa i comandi di altre community.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Usa i comandi di altre community in questo canale.';

  @override
  String get guildSettingsCategoryMessageTools => 'Strumenti messaggi';

  @override
  String get guildSettingsCommands => 'Comandi';

  @override
  String get guildCommandsLoadFailed => 'Impossibile caricare i comandi.';

  @override
  String get guildCommandsSubtitle =>
      'Messaggi che i membri possono pubblicare digitando /name.';

  @override
  String get guildCommandsSlots => 'Slot comandi';

  @override
  String get guildCommandsNew => 'Nuovo comando';

  @override
  String get guildCommandsSearch => 'Cerca comandi';

  @override
  String get guildCommandsEmptyTitle => 'Nessun comando';

  @override
  String get guildCommandsEmptyBody =>
      'Questa community non ha ancora comandi.';

  @override
  String get guildCommandsSaved => 'Comandi salvati';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Impossibile salvare /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Modifica /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Eliminare /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Non può essere annullato. I messaggi creati con questo comando continuano a mostrare quale comando li ha creati.';

  @override
  String get guildCommandDelete => 'Elimina';

  @override
  String get guildCommandDeleteCommand => 'Elimina comando';

  @override
  String get guildCommandSectionCommand => 'Comando';

  @override
  String get guildCommandName => 'Nome';

  @override
  String get guildCommandNameInvalid =>
      'Usa lettere minuscole, numeri, - e _, fino a 32 caratteri.';

  @override
  String get guildCommandNameTaken =>
      'Un altro comando o un comando integrato ha già questo nome.';

  @override
  String get guildCommandDescription => 'Descrizione';

  @override
  String get guildCommandSectionInput => 'Input';

  @override
  String get guildCommandInputNone => 'Nessuno';

  @override
  String get guildCommandInputOptional => 'Facoltativo';

  @override
  String get guildCommandInputRequired => 'Obbligatorio';

  @override
  String get guildCommandHint => 'Suggerimento';

  @override
  String get guildCommandMessage => 'Messaggio';

  @override
  String get guildCommandInsert => 'Inserisci:';

  @override
  String get guildCommandInsertPerson => 'Chi lo usa';

  @override
  String get guildCommandInsertInput => 'Ciò che si scrive';

  @override
  String get guildCommandPreview => 'Anteprima';

  @override
  String get guildCommandSampleInput => 'Testo di esempio';

  @override
  String guildCommandMadeWith(String name) {
    return 'Creato con /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Svuota la casella del messaggio per usare /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Non verrebbe pubblicato nulla, quindi il comando non riuscirebbe.';

  @override
  String get guildCommandUseScriptEditor => 'Usa l\'editor di script';

  @override
  String get guildCommandUseBasicEditor => 'Usa l\'editor di base';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Esegui di nuovo';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Non esiste nessun tag chiamato $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Non esiste nessun filtro chiamato $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name non viene mai chiuso.';
  }

  @override
  String get guildCommandIssueTooLong => 'Lo script è troppo lungo.';

  @override
  String get guildCommandIssueTooLarge => 'Lo script genera troppo testo.';

  @override
  String get guildCommandIssueTooSlow =>
      'L\'esecuzione dello script ha richiesto troppo tempo.';

  @override
  String get guildCommandIssueInvalid => 'Questa parte non può essere letta.';

  @override
  String get guildCommandIssueFailed =>
      'Questa parte si è fermata con un errore.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Riga $line, colonna $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Guida agli script';

  @override
  String get guildCommandReferencePerson => 'Chi lo usa, come menzione';

  @override
  String get guildCommandReferencePersonName => 'Il nome di chi lo usa';

  @override
  String get guildCommandReferenceTarget =>
      'La prima persona menzionata, se c\'è';

  @override
  String get guildCommandReferenceTargetName => 'Il nome di quella persona';

  @override
  String get guildCommandReferenceChannel => 'Il canale, come menzione';

  @override
  String get guildCommandReferenceCommunity => 'Il nome di questa community';

  @override
  String get guildCommandExampleRandom => 'Scegli un\'opzione a caso';

  @override
  String get guildCommandExampleDepends =>
      'Cambia il messaggio in base a ciò che è stato scritto';

  @override
  String get guildCommandExampleOneWord => 'Scegli una parola a caso';

  @override
  String get guildCommandExampleWordForNumber =>
      'Scegli la parola in base a un numero';

  @override
  String get guildCommandExampleOrdinal =>
      'Scrivi un numero come 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Guida completa agli script';

  @override
  String get guildCommandCounters => 'Contatori';

  @override
  String get guildCommandCounterAdd => 'Aggiungi contatore';

  @override
  String get guildCommandCounterSeparately => 'Conta separatamente per ogni:';

  @override
  String get guildCommandCounterPersonMentioned => 'Persona menzionata';

  @override
  String get guildCommandCounterChannel => 'Canale';

  @override
  String get guildCommandCounterPersonas => 'Conta le persona separatamente';

  @override
  String get guildCommandCounterRemove => 'Rimuovi contatore';

  @override
  String get guildCommandCounterReset => 'Azzera i conteggi';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Azzerare i conteggi di $name? L’azione non può essere annullata.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Usa lettere minuscole, numeri e _, inizia con una lettera e non usare un nome già usato dagli script.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Usalo in uno script come $variable. Ogni esecuzione aggiunge prima uno, quindi la prima legge 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Avvisa per ogni messaggio';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Se disattivato, una conversazione animata avvisa una sola volta, poi si aggiorna in silenzio finché non la leggi o la chiudi.';

  @override
  String personaGalleryTitle(int count) {
    return 'Persona ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Cerca tra le persona di $name';
  }

  @override
  String get personaGallerySearchOwn => 'Cerca tra le tue persona';

  @override
  String get personaGallerySortBy => 'Ordina per';

  @override
  String get personaGallerySortName => 'Nome (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Più usate';

  @override
  String get personaGallerySortRecentlyUsed => 'Usate di recente';

  @override
  String get personaGalleryViewGallery => 'Galleria';

  @override
  String get personaGalleryViewList => 'Elenco';

  @override
  String get personaGalleryViewAvatars => 'Avatar';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown di $total persona';
  }

  @override
  String get personaGalleryNoMatch =>
      'Nessuna persona corrisponde alla tua ricerca.';

  @override
  String get personaGalleryLoadFailed => 'Impossibile caricare le persona.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona pubbliche',
      one: '$count persona pubblica',
    );
    return 'Gli altri vedono $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Mostra non in elenco e private';

  @override
  String get personaGalleryManage => 'Gestisci persona';

  @override
  String get personaGalleryNonePublic =>
      'Nessuna delle tue persona è ancora pubblica. Gli altri vedono una persona qui quando imposti la sua visibilità su Pubblica.';

  @override
  String get personaGalleryNoBio => 'Ancora nessuna bio.';

  @override
  String personaGalleryCreated(String date) {
    return 'Creata il $date';
  }

  @override
  String get personaBulkSelect => 'Seleziona';

  @override
  String get personaBulkSelectAll => 'Seleziona tutte';

  @override
  String personaBulkSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionate',
      one: '$count selezionata',
    );
    return '$_temp0';
  }

  @override
  String get personaFilterAll => 'Tutte';

  @override
  String get personaBulkMakePublic => 'Rendi pubbliche';

  @override
  String get personaBulkMakeUnlisted => 'Togli dall’elenco';

  @override
  String get personaBulkMakePrivate => 'Rendi private';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pubbliche $count persona',
      one: 'pubblica $count persona',
    );
    return 'Rendere $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'private $count persona',
      one: 'privata $count persona',
    );
    return 'Rendere $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Eliminare $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Gli altri le vedranno nel tuo elenco di persona e potranno aprirne i profili. Puoi cambiare idea in qualsiasi momento.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'I loro profili saranno nascosti agli altri. Nomi e avatar resteranno visibili sui loro messaggi e reazioni.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Potrai ripristinare le persona eliminate più tardi in Impostazioni › Personas, sotto Persona eliminate.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona ora sono pubbliche',
      one: '$count persona ora è pubblica',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona ora non sono in elenco',
      one: '$count persona ora non è in elenco',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona ora sono private',
      one: '$count persona ora è privata',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona eliminate',
      one: '$count persona eliminata',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'Impossibile modificare le persona. Riprova.';

  @override
  String get personaFilterEmpty => 'Nessuna persona qui.';

  @override
  String get personaGalleryChooseFeatured =>
      'Scegli le persona da mettere in evidenza';

  @override
  String get personaUndo => 'Annulla';

  @override
  String get personaReactionsTitle => 'Le tue reazioni';

  @override
  String get personaReactionsEveryoneElse => 'TUTTI GLI ALTRI';

  @override
  String get personaReactionsCurrent => 'ATTUALE';

  @override
  String get personaReactionsAccount => 'Account';

  @override
  String get personaReactionsSomeoneElse => 'Reagisci come qualcun altro...';

  @override
  String get personaReactionsDone => 'Fatto';

  @override
  String get personaSettingsReactionsHeader => 'Reazioni';

  @override
  String get personaSettingsMultiReactions =>
      'Reagisci come più persona insieme';

  @override
  String get personaDuplicateButton => 'Duplica persona';

  @override
  String personaCopyOf(String name) {
    return 'Copia di $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chat',
      one: '$count chat',
    );
    return 'I tuoi segnali ovunque · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chat',
      one: '$count chat',
    );
    return 'Attiva ovunque ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Attiva $label ovunque';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Disattiva tutti';

  @override
  String get signalsEverywhereRestore => 'Ripristina…';

  @override
  String get signalsEverywhereNone =>
      'Nessuno dei tuoi segnali è attivo da nessuna parte.';

  @override
  String get signalsRestoreTitle => 'Ripristinare i tuoi segnali?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Rimette ciò che avevi attivo prima di attivare $label ovunque ($time). Ciò che hai attivo lì ora verrà disattivato.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Rimette ciò che avevi attivo prima di disattivare tutto ($time). Ciò che hai attivo lì ora verrà disattivato.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Rimette ciò che avevi attivo prima del tuo ultimo ripristino ($time). Ciò che hai attivo lì ora verrà disattivato.';
  }

  @override
  String get signalsRestoreNow => 'Ora';

  @override
  String get signalsRestoreAfter => 'Dopo';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Escluse perché non puoi più scrivere lì: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Ripristina';

  @override
  String get signalsRestoreUnavailable =>
      'Impossibile caricare cosa cambierebbe «Ripristina». Riprova.';

  @override
  String get signalsRestoreNothing => 'Non c\'è nulla da ripristinare.';

  @override
  String get signalsProfileMenu => 'Segnali';

  @override
  String get signalsEverywhereTurnOffChat => 'Disattiva segnali';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Rimette ciò che avevi attivo prima della tua ultima modifica ovunque ($time). Ciò che hai attivo lì ora verrà disattivato.';
  }

  @override
  String get personaCopyBadge => 'Nuova persona';

  @override
  String get deletedPersonasTitle => 'Persona eliminate';

  @override
  String get deletedPersonasDescription =>
      'Le persona eliminate restano visibili sui loro vecchi messaggi, ma nessuno può sceglierle e non contano ai fini del tuo limite. Ripristinarne una riporta indietro la stessa persona, con la sua cronologia.';

  @override
  String get deletedPersonasShow => 'Mostra persona eliminate';

  @override
  String get deletedPersonasLoadFailed =>
      'Impossibile caricare le persona eliminate.';

  @override
  String get deletedPersonasEmpty => 'Nessuna persona eliminata.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Eliminata il $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usata $count volte',
      one: 'Usata una volta',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Ripristina';

  @override
  String personaRestored(String name) {
    return '$name è di nuovo qui.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'È tornata senza $items: ora appartengono a un\'altra persona.';
  }

  @override
  String get personaRestoreFailed => 'Impossibile ripristinare la persona.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Ripristina $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Gli sticker mantengono le proprie dimensioni, fino a 2048 pixel per lato, e devono avere una dimensione inferiore a $maxSize. Le immagini statiche più grandi vengono ridotte e compresse automaticamente. Gli sticker animati e i file SVG devono già rispettare il limite.';
  }

  @override
  String get importedUserTag => 'Importato';

  @override
  String get importedUserTooltip =>
      'Segnaposto per qualcuno che non è su Tyne: questi messaggi sono stati importati da Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name non è su Tyne: questa conversazione è stata importata da Discord e i nuovi messaggi non possono raggiungerlo.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Ordina e raggruppa';

  @override
  String get guildEmojiSortName => 'Nome (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Aggiunte di recente';

  @override
  String get guildEmojiGroupSplit => 'Non animate e animate separate';

  @override
  String get guildEmojiGroupTogether => 'Tutte in un unico elenco';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emoji ($count)';
  }

  @override
  String get forwardAs => 'Inoltra come';

  @override
  String forwardAsName(String name) {
    return 'Inoltra come $name';
  }

  @override
  String get personaGroupNew => 'Nuovo gruppo';

  @override
  String get personaGroupNameLabel => 'Nome del gruppo';

  @override
  String get personaGroupCreate => 'Crea gruppo';

  @override
  String get personaGroupRename => 'Rinomina gruppo';

  @override
  String get personaGroupDelete => 'Elimina gruppo';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Eliminare il gruppo «$name»? Le persona al suo interno vengono mantenute.';
  }

  @override
  String get personaGroupNone => 'In nessun gruppo';

  @override
  String get personaGroups => 'Gruppi';

  @override
  String get personaGroupAddTo => 'Aggiungi al gruppo';

  @override
  String get personaGroupNewEllipsis => 'Nuovo gruppo…';

  @override
  String get personaGroupSelectMembers => 'Seleziona le persona al suo interno';

  @override
  String get personaGroupsDone => 'Fatto';

  @override
  String personaGroupOptions(String name) {
    return 'Opzioni per $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Rimuovi da “$name”';
  }

  @override
  String get personaGroupFailed => 'Impossibile modificare i gruppi. Riprova.';

  @override
  String get personaMentionableByLabel => 'Menzioni consentite a';

  @override
  String get personaMentionableByEveryone => 'Tutti';

  @override
  String get personaMentionableBySelf => 'Solo tu';

  @override
  String get personaMentionableByNobody => 'Nessuno';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Chiunque può trovare questa persona digitando @ o cercando.';

  @override
  String get personaMentionableBySelfDescription =>
      'Solo il tuo account la trova digitando @ o cercando.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Esclusa dai suggerimenti di @ e dai filtri di ricerca, anche i tuoi. Può ancora parlare e il suo profilo segue Visibilità.';

  @override
  String get personaMentionableByFollows =>
      'Segue Visibilità finché non scegli.';

  @override
  String get personaMentionableByFollowVisibility => 'Segui Visibilità';

  @override
  String get personaBulkMentions => 'Menzioni';

  @override
  String get personaBulkMentionsEveryone => 'Consenti menzioni a tutti';

  @override
  String get personaBulkMentionsSelf => 'Consenti menzioni solo a te';

  @override
  String get personaBulkMentionsNobody => 'Non consentire menzioni a nessuno';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona ora sono menzionabili da tutti',
      one: '$count persona ora è menzionabile da tutti',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona ora sono menzionabili solo da te',
      one: '$count persona ora è menzionabile solo da te',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona ora non sono menzionabili da nessuno',
      one: '$count persona ora non è menzionabile da nessuno',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le menzioni di $count persona ora seguono Visibilità',
      one: 'Le menzioni di $count persona ora seguono Visibilità',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Nessuno riceve questa persona nei suggerimenti di menzione';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Rimuovere questo messaggio dai messaggi salvati?';

  @override
  String get chatAudioViewCover => 'Visualizza copertina';

  @override
  String get mediaViewerShowControls => 'Mostra controlli';

  @override
  String get mediaViewerHideControls => 'Nascondi controlli';

  @override
  String get personaBlockButton => 'Blocca';

  @override
  String get personaUnblockButton => 'Sblocca';

  @override
  String get personaBlockConfirmTitle => 'Blocca persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Bloccare $personaName? I suoi messaggi verranno compressi, come quelli di un utente bloccato. Le altre persona di $ownerName non saranno coinvolte.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Sblocca persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Sbloccare $personaName?';
  }

  @override
  String get personaBlockFailed => 'Impossibile bloccare la persona. Riprova.';

  @override
  String get personaUnblockFailed =>
      'Impossibile sbloccare la persona. Riprova.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Aggiungi uno spazio dopo le emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Disattiva per mettere le emoji una accanto all\'altra, per immagini composte da più emoji.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'spazio dopo le emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Informativa sulla privacy dell\'app Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Sei offline. Tyne si riconnetterà quando tornerai online.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'I contenuti 18+ sono disattivati su iPhone e iPad. Per vedere qui le community e i canali contrassegnati come 18+, apri Tyne sul web o su desktop, vai su \"Privacy\" nelle impostazioni e attiva \"Consenti contenuti 18+ su iPhone e iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Per scegliere \"Mostra\" qui, apri Tyne sul web o su desktop, vai su \"Privacy\" nelle impostazioni e attiva \"Consenti contenuti 18+ su iPhone e iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Sembra che tu stia usando $processor. Aggiungere sopra l\'elaborazione di Tyne può causare effetto pompaggio o distorsione. L\'input diretto trasmette l\'audio senza modifiche.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Consegna in background limitata. Consenti a Tyne di funzionare in background per ricevere le notifiche in tempo';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'I report includono log degli arresti anomali, errori, dati sulle prestazioni, tempi delle richieste di rete e le schermate e i tocchi che hanno portato a un problema, collegati a un ID casuale per questa installazione. Non includono mai il contenuto dei messaggi e vengono inviati solo al sistema di tracciamento degli errori di Tyne. Puoi disattivarli in qualsiasi momento.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Questa istanza non è aggiornata per questa app. Chiedi a chi gestisce $domain di aggiornarla.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain usa una versione del server più recente di quella supportata da questa app. Aggiorna l\'app e riprova.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain non usa una connessione sicura (https). Tyne si connette tramite http solo alle istanze sulla tua rete locale.';
  }

  @override
  String get assistantNeedsLoginTyne =>
      'Prima apri Tyne ed effettua l\'accesso.';

  @override
  String get assistantNotFoundTyne => 'Tyne non è riuscito a trovarlo.';

  @override
  String get assistantFailedTyne =>
      'Tyne non è riuscito a completare l\'operazione.';

  @override
  String get assistantOkOpenedTyne => 'Apertura di Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne chiede il PIN dopo essere rimasto in background per il tempo che scegli. Il blocco dell\'app si applica a tutti gli account su questo dispositivo.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne si aprirà senza chiedere il PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Sblocca Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Sblocca Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Richiedi un PIN per aprire Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Attivato. Si blocca appena esci da Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Richiedi un PIN o $method per aprire Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Non puoi ancora entrare in questo Stage da questa connessione. Riavvia Tyne e riprova.';

  @override
  String messageA11yAccount(String name) {
    return 'Account: $name';
  }

  @override
  String get personaRemoveTagPair => 'Rimuovi coppia di tag';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne salva ogni preferito come file su questo telefono e aggiorna le copie quando aggiungi o rimuovi preferiti. Se il file originale di un preferito non è più disponibile, puoi ripristinarlo da questa copia.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne salva ogni preferito come file in una cartella a tua scelta e aggiorna la cartella quando aggiungi o rimuovi preferiti. Se il file originale di un preferito non è più disponibile, puoi ripristinarlo da questa copia.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Questo archivio è stato creato con una versione più recente di Tyne. Aggiorna l\'app e riprova.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Impossibile leggere il file. Scegli un archivio di preferiti di Tyne (.zip) o un elenco di link (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne non è riuscito a salvare le copie su questo telefono. Riprova.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne non trova la cartella. Ricollega l\'unità o scegli un\'altra cartella.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne non ha il permesso di scrivere in questa cartella. Scegli un\'altra cartella o cambiane i permessi.';

  @override
  String get backupCodesGenerateNew => 'Genera nuovi codici';

  @override
  String get backupCodesGenerateNewDescription =>
      'Ottieni un nuovo set di codici di backup per recuperare l\'account. I vecchi codici smetteranno di funzionare.';

  @override
  String get backupCodesRegenerateTitle => 'Rigenera codici di backup';

  @override
  String get backupCodesRegenerateDescription =>
      'Questa operazione invaliderà i codici di backup esistenti e ne genererà di nuovi.';

  @override
  String get discardChangesTitle => 'Scartare le modifiche non salvate?';

  @override
  String get discardChangesDescription =>
      'Le tue modifiche non sono state salvate. Una volta scartate, non potranno essere recuperate.';

  @override
  String get discardChangesKeepEditing => 'Continua a modificare';

  @override
  String get discardChangesConfirm => 'Scarta modifiche';

  @override
  String personaDraftRestored(String time) {
    return 'Modifiche non salvate ripristinate ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Modifiche non salvate ripristinate ($time), senza le nuove immagini.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Tieni connessi più account contemporaneamente, su Tyne e su altre istanze, con una barra degli account, un selettore di account e un\'unica posta in arrivo per tutti.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne si sta riconnettendo. Riprova quando tornerai online.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'La connessione è caduta per un attimo. Tyne ti sta riconnettendo.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne non ha risposto in tempo alla richiesta di accesso.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne non è riuscito a raggiungere il server vocale.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Il canale potrebbe essere pieno o richiedere una versione più recente di Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne è occupato e non è riuscito a preparare $filename. Riprova tra un momento.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Impossibile inviare $filename. Tyne rimuove da foto e video i dettagli nascosti, come la posizione, e non è riuscito a farlo per questo file. Prova a salvarne una nuova copia in formato PNG o JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Impossibile inviare $filename. Tyne rimuove da foto e video i dettagli nascosti, come la posizione, e non è riuscito a farlo per questo file. Prova a convertirlo in un altro formato.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Conserva emoji e avatar inutilizzati per';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Include le icone delle community.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 anno';

  @override
  String get voiceMinimizeOwnPicture => 'Riduci a icona la mia immagine';

  @override
  String get voiceShowOwnPicture => 'Mostra la mia immagine';
}
