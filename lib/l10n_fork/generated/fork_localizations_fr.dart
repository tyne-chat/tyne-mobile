// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class ForkLocalizationsFr extends ForkLocalizations {
  ForkLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Changer de persona';

  @override
  String get chatAttachmentPanelVoice => 'Voix';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Bouton du sélecteur rapide';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Remplacer le bouton de message vocal par un sélecteur rapide dans le champ de saisie pour une navigation rapide';

  @override
  String get userSettingsCheckForUpdates => 'Rechercher les mises à jour';

  @override
  String get userSettingsCheckingForUpdates => 'Recherche de mises à jour…';

  @override
  String get userSettingsAppUpToDate => 'Tyne est à jour';

  @override
  String get userSettingsUpdateAvailableTitle => 'Mise à jour disponible';

  @override
  String get userSettingsUpdateDownloadAction => 'Télécharger et installer';

  @override
  String get userSettingsUpdateInstallAction => 'Installer la mise à jour';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Téléchargement de la mise à jour ($percent %)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Échec de la recherche ou du téléchargement de la mise à jour.';

  @override
  String get personaSelectTitle => 'Sélectionner un persona';

  @override
  String get personaSettingsHeader => 'Paramètres des personas';

  @override
  String get personaManageAction => 'Gérer';

  @override
  String get personaSearchPlaceholder =>
      'Rechercher des personas, balises, pronoms…';

  @override
  String get personaModeManual => 'Manuel';

  @override
  String get personaModeLast => 'Dernier utilisé';

  @override
  String get personaModeManualDescription =>
      'Envoie toujours en tant que ce persona jusqu\'à modification.';

  @override
  String get personaModeLastDescription =>
      'Bascule automatiquement sur le persona utilisé dans votre dernier message.';

  @override
  String get personaRecentHeader => 'PERSONAS RÉCENTS';

  @override
  String personaAllHeader(int count) {
    return 'TOUS LES PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'RÉSULTATS DE RECHERCHE ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Compte principal (par défaut)';

  @override
  String get personaEmptyState =>
      'Aucun persona configuré pour l\'instant. Créez-en un dans Gérer les personas.';

  @override
  String get personaEmptySearch => 'Aucun persona correspondant trouvé.';

  @override
  String get personaEditTitle => 'Modifier le persona';

  @override
  String get personaCreateTitle => 'Créer un persona';

  @override
  String get personaDisplayNameLabel => 'Nom affiché';

  @override
  String get personaPronounsLabel => 'Pronoms';

  @override
  String get personaPronounsHint => 'ex. iel/elle/il';

  @override
  String get personaAliasesLabel => 'Alias';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'D’autres noms pour trouver cette persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Ajouter un alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Retirer l’alias';

  @override
  String get personaBioHint => 'Présentez ce persona aux autres…';

  @override
  String get personaUpdatedToast => 'Persona mis à jour';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Échec de la mise à jour du persona : $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Nom du persona';

  @override
  String personaSendingAsTag(String name) {
    return 'Envoi en tant que $name (Associé par balise)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Envoi en tant que $name (Verrouillé)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Envoi en tant que $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Publication en tant que $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Envoi en tant que @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Non envoyé : vos personas ne sont pas encore chargés.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Non envoyé : vos personas ne sont pas encore chargés. L\'envoyer en tant que @$username ?';
  }

  @override
  String get personaSendAsAccountAction => 'Envoyer quand même';

  @override
  String get personaMainAccount => 'Compte principal';

  @override
  String get personaEditPersona => 'Modifier le persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configurez votre mode de persona actif, votre badge d\'affichage personnalisé et gérez vos personas.';

  @override
  String get personaDisplayTagSection => 'Badge d\'affichage';

  @override
  String get personaDisplayTagDescription =>
      'Le badge d\'affichage apparaîtra à côté du nom de toutes vos personas dans les messages. Si aucun badge n\'est configuré, votre photo de profil de compte sera affichée.';

  @override
  String get personaDisplayTagLabel => 'Texte du badge';

  @override
  String get personaDisplayTagHint => 'ex. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Icône du badge';

  @override
  String get personaUploadTagIcon => 'Importer une icône';

  @override
  String get personaChangeTagIcon => 'Modifier l\'icône';

  @override
  String get personaRemoveTagIcon => 'Supprimer l\'icône';

  @override
  String get personaChatPreviewTitle => 'Aperçu du chat';

  @override
  String get personaChatPreviewSampleMessage =>
      'Bonjour ! Ceci est un aperçu de l\'affichage des messages avec votre badge d\'affichage et votre persona actif.';

  @override
  String get personaListTitle => 'Personas configurés';

  @override
  String get personaAddButton => 'Ajouter un persona';

  @override
  String get personaActiveBadge => 'Actif';

  @override
  String get personaMakeActive => 'Définir comme actif';

  @override
  String get personaDeleteTitle => 'Supprimer le persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Voulez-vous vraiment supprimer « $name » ? Vous pourrez restaurer les personas supprimées plus tard dans Réglages › Personas, sous « Personas supprimées ».';
  }

  @override
  String get personaDeleteConfirm => 'Supprimer';

  @override
  String get personaDeletedToast => 'Persona supprimé';

  @override
  String get personaCreatedToast => 'Persona créé';

  @override
  String personaCreateFailedToast(String error) {
    return 'Échec de la création du persona : $error';
  }

  @override
  String get personaChangeAvatar => 'Modifier l\'avatar';

  @override
  String get personaRemoveAvatar => 'Supprimer l\'avatar';

  @override
  String get personaUploadAvatar => 'Importer un avatar';

  @override
  String get personaTagsLabel => 'Balises de persona';

  @override
  String get personaAutoTagDisabledLabel =>
      'Ne pas reconnaître les balises de cette persona';

  @override
  String get personaAutoTagDisabledDescription =>
      'Saisir l\'une de ces balises ne basculera pas sur cette persona. La balise est envoyée telle quelle.';

  @override
  String get personaTagPrefixLabel => 'Préfixe';

  @override
  String get personaTagSuffixLabel => 'Suffixe';

  @override
  String get personaVisibilityLabel => 'Visibilité';

  @override
  String get personaVisibilityUnlisted => 'Non répertorié';

  @override
  String get personaVisibilityPublic => 'Public';

  @override
  String get personaVisibilityPrivate => 'Privé';

  @override
  String get personaNameRequired =>
      'Veuillez saisir un nom d\'affichage de persona';

  @override
  String get personaNameTooLong =>
      'Le nom d\'affichage du persona doit comporter 100 caractères ou moins';

  @override
  String get personaTagPrefixTooLong =>
      'Le préfixe de balise de persona doit comporter 32 caractères ou moins';

  @override
  String get personaTagSuffixTooLong =>
      'Le suffixe de balise de persona doit comporter 32 caractères ou moins';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'La balise « $tag » est déjà utilisée par « $name ».';
  }

  @override
  String get chatInsertTimestamp => 'Insérer un horodatage';

  @override
  String get chatAttachmentSendVoiceMessage => 'Envoyer un message vocal';

  @override
  String get timestampPickerTitle => 'Insérer un horodatage';

  @override
  String get timestampPickerInsert => 'Insérer';

  @override
  String get timestampCopied => 'Horodatage copié';

  @override
  String get timestampPickerTimeLabel => 'Heure';

  @override
  String get timestampPickerDateLabel => 'DATE';

  @override
  String get timestampPickerTimeSectionLabel => 'HEURE';

  @override
  String get timestampPickerTimezoneLabel => 'FUSEAU HORAIRE';

  @override
  String get timestampPickerFormatPreviewLabel => 'APERÇU DU FORMAT';

  @override
  String get timestampPickerNlpPlaceholder =>
      'ex. demain à 15h, dans 2 heures, maintenant';

  @override
  String get timestampPickerSearchTimezones =>
      'Rechercher des fuseaux horaires...';

  @override
  String get userProfileTimezoneSettingLabel => 'Fuseau horaire';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Utilisé pour afficher votre heure locale sur votre profil.';

  @override
  String get userProfileTimezoneNone => 'Aucun';

  @override
  String get chatReactAs => 'Réagir en tant que...';

  @override
  String get emojiCopy => 'Copier l\'emoji';

  @override
  String get emojiCopyLink => 'Copier le lien';

  @override
  String get emojiMarkFrequentlyUsed => 'Marquer comme fréquemment utilisé';

  @override
  String get emojiUnmarkFrequentlyUsed =>
      'Ne plus marquer comme fréquemment utilisé';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Marquer comme fréquemment utilisé par cette persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Ne plus marquer comme fréquemment utilisé par cette persona';

  @override
  String get personaSignatureEmojisLabel => 'Emojis signature';

  @override
  String get personaSignatureEmojisDescription =>
      'Réagir avec un emoji signature réagira toujours sous cette persona, quelle que soit la persona active.';

  @override
  String get personaAddSignatureEmoji => 'Ajouter un emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Cet emoji est déjà ajouté comme emoji signature';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'L\'emoji signature est déjà utilisé par la persona « $name »';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Supprimer l\'emoji signature';

  @override
  String get signalBarLabel => 'Barre de signaux';

  @override
  String get signalBarShow => 'Afficher la barre de signaux';

  @override
  String get signalBarHide => 'Masquer la barre de signaux';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label : $names';
  }

  @override
  String get signalBarNobody => 'Personne n’a activé ce signal';

  @override
  String get signalBarReset => 'Réinitialiser le signal pour tout le monde';

  @override
  String signalBarTurnOff(String name) {
    return 'Désactiver $name';
  }

  @override
  String get signalBarDmTurnOn => 'Activer la barre de signaux';

  @override
  String get signalBarDmTurnOff => 'Désactiver la barre de signaux';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Utilisez $domain pour l’instance par défaut, ou l’URL exacte d’une autre instance.';
  }

  @override
  String get instanceResetToDefault => 'Réinitialiser à l’instance par défaut';

  @override
  String get personaScopeTitle => 'Le persona s’applique à';

  @override
  String get personaScopeGlobal => 'Partout';

  @override
  String get personaScopeGlobalDescription =>
      'Un seul persona pour tous les salons.';

  @override
  String get personaScopeChannel => 'Dans chaque salon';

  @override
  String get personaScopeChannelDescription =>
      'Chaque salon conserve son propre persona. Les nouveaux salons commencent avec votre compte.';

  @override
  String get personaActiveForChannel => 'Persona active pour ce salon';

  @override
  String get personaPickerChannelOnly => 'Uniquement pour ce salon';

  @override
  String get personaProfilePrivate => 'Le profil de cette persona est privé.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Le fichier image est trop volumineux. Veuillez choisir un fichier de moins de $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Rechercher sur KLIPY';

  @override
  String get appUpdateDownloadFailed =>
      'Impossible de télécharger la mise à jour';

  @override
  String get appUpdateInstallFailed => 'Impossible d\'installer la mise à jour';

  @override
  String get personaChangeMessageFailed =>
      'Impossible de changer la persona du message';

  @override
  String get personaActiveCleared => 'Persona active retirée';

  @override
  String get klipyPoweredBy => 'Fourni par KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Paire de balises « $pattern » déjà présente sur cette persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Ajouter une paire de balises ($count/5)';
  }

  @override
  String get personaTagExampleText => 'texte';

  @override
  String get personaPreviewNameFallback => 'Utilisateur';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne s\'est fermé de manière inattendue. Partager des données anonymes de plantage et d\'erreur nous aide à corriger les problèmes plus rapidement.';

  @override
  String get crashReportingSectionDescription =>
      'Aidez à corriger les bugs de Tyne en partageant des données de plantage et de performances. Désactivé par défaut.';

  @override
  String get crashReportingDescription =>
      'Les rapports sont envoyés à l\'outil de suivi des erreurs de Tyne lui-même, même lorsque vous êtes connecté à une autre instance. Ils n\'incluent ni noms d\'instance, ni identifiants, ni contenu de message.';

  @override
  String get instanceStatusSignalLink =>
      'Rejoignez notre discussion Signal pour suivre les nouvelles';

  @override
  String get instanceOutageBody => 'Tentative de reconnexion…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain est en maintenance. Tyne se reconnectera tout seul dès son retour.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Impossible d\'exécuter /$name : $detail';
  }

  @override
  String get guildCommandBroken => 'Son script a un problème.';

  @override
  String guildCommandOneLine(String name) {
    return 'Ce que vous tapez après /$name doit tenir sur une ligne.';
  }

  @override
  String get permissionCreateCommands => 'Créer des commandes';

  @override
  String get permissionManageCommands => 'Gérer les commandes';

  @override
  String get permissionUseExternalCommands => 'Utiliser des commandes externes';

  @override
  String get permissionCreateCommandsDescription =>
      'Créer des commandes pour cette communauté, et modifier ou supprimer les vôtres.';

  @override
  String get permissionManageCommandsDescription =>
      'Modifier ou supprimer les commandes de n\'importe qui dans cette communauté.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Utiliser les commandes d\'autres communautés.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Utiliser les commandes d\'autres communautés dans ce salon.';

  @override
  String get guildSettingsCategoryMessageTools => 'Outils de message';

  @override
  String get guildSettingsCommands => 'Commandes';

  @override
  String get guildCommandsLoadFailed => 'Impossible de charger les commandes.';

  @override
  String get guildCommandsSubtitle =>
      'Des messages que les membres peuvent publier en tapant /name.';

  @override
  String get guildCommandsSlots => 'Emplacements de commandes';

  @override
  String get guildCommandsNew => 'Nouvelle commande';

  @override
  String get guildCommandsSearch => 'Rechercher des commandes';

  @override
  String get guildCommandsEmptyTitle => 'Aucune commande';

  @override
  String get guildCommandsEmptyBody =>
      'Cette communauté n\'a encore aucune commande.';

  @override
  String get guildCommandsSaved => 'Commandes enregistrées';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Impossible d\'enregistrer /$name : $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Modifier /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Supprimer /$name ?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Cette action est irréversible. Les messages créés avec elle indiquent toujours la commande qui les a créés.';

  @override
  String get guildCommandDelete => 'Supprimer';

  @override
  String get guildCommandDeleteCommand => 'Supprimer la commande';

  @override
  String get guildCommandSectionCommand => 'Commande';

  @override
  String get guildCommandName => 'Nom';

  @override
  String get guildCommandNameInvalid =>
      'Utilisez des minuscules, des chiffres, - et _, 32 caractères au maximum.';

  @override
  String get guildCommandNameTaken =>
      'Une autre commande ou une commande intégrée porte déjà ce nom.';

  @override
  String get guildCommandDescription => 'Description';

  @override
  String get guildCommandSectionInput => 'Entrée';

  @override
  String get guildCommandInputNone => 'Aucun';

  @override
  String get guildCommandInputOptional => 'Facultative';

  @override
  String get guildCommandInputRequired => 'Obligatoire';

  @override
  String get guildCommandHint => 'Indice';

  @override
  String get guildCommandMessage => 'Message';

  @override
  String get guildCommandInsert => 'Insérer :';

  @override
  String get guildCommandInsertPerson => 'Personne qui l\'utilise';

  @override
  String get guildCommandInsertInput => 'Ce qu\'on tape';

  @override
  String get guildCommandPreview => 'Prévisualiser';

  @override
  String get guildCommandSampleInput => 'Exemple de saisie';

  @override
  String guildCommandMadeWith(String name) {
    return 'Créé avec /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Videz la zone de message pour utiliser /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Cela ne publierait rien, donc la commande échouerait.';

  @override
  String get guildCommandUseScriptEditor => 'Utiliser l\'éditeur de script';

  @override
  String get guildCommandUseBasicEditor => 'Utiliser l\'éditeur de base';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Exécuter à nouveau';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Il n\'existe aucune balise nommée $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Il n\'existe aucun filtre nommé $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name n\'est jamais fermé.';
  }

  @override
  String get guildCommandIssueTooLong => 'Le script est trop long.';

  @override
  String get guildCommandIssueTooLarge => 'Le script génère trop de texte.';

  @override
  String get guildCommandIssueTooSlow =>
      'Le script a mis trop de temps à s\'exécuter.';

  @override
  String get guildCommandIssueInvalid => 'Impossible de lire cette partie.';

  @override
  String get guildCommandIssueFailed =>
      'Cette partie s\'est arrêtée sur une erreur.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Ligne $line, colonne $column : $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Référence des scripts';

  @override
  String get guildCommandReferencePerson =>
      'La personne qui l\'utilise, sous forme de mention';

  @override
  String get guildCommandReferencePersonName =>
      'Le nom de la personne qui l\'utilise';

  @override
  String get guildCommandReferenceTarget =>
      'La première personne mentionnée, s\'il y en a une';

  @override
  String get guildCommandReferenceTargetName => 'Le nom de cette personne';

  @override
  String get guildCommandReferenceChannel => 'Le salon, sous forme de mention';

  @override
  String get guildCommandReferenceCommunity => 'Le nom de cette communauté';

  @override
  String get guildCommandExampleRandom => 'Choisir une option au hasard';

  @override
  String get guildCommandExampleDepends =>
      'Changer le message selon ce qui a été tapé';

  @override
  String get guildCommandExampleOneWord => 'Choisir un mot au hasard';

  @override
  String get guildCommandExampleWordForNumber =>
      'Choisir le mot selon un nombre';

  @override
  String get guildCommandExampleOrdinal =>
      'Écrire un nombre sous la forme 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Guide complet des scripts';

  @override
  String get guildCommandCounters => 'Compteurs';

  @override
  String get guildCommandCounterAdd => 'Ajouter un compteur';

  @override
  String get guildCommandCounterSeparately =>
      'Compter séparément pour chaque :';

  @override
  String get guildCommandCounterPersonMentioned => 'Personne mentionnée';

  @override
  String get guildCommandCounterChannel => 'Salon';

  @override
  String get guildCommandCounterPersonas => 'Compter les personas séparément';

  @override
  String get guildCommandCounterRemove => 'Retirer le compteur';

  @override
  String get guildCommandCounterReset => 'Réinitialiser les comptes';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Réinitialiser les comptes de $name ? Cette action est irréversible.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Utilise des minuscules, des chiffres et _, commence par une lettre et évite les noms déjà utilisés par les scripts.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Utilise-le dans un script sous la forme $variable. Chaque exécution ajoute d’abord un, donc la première lit 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Alerter pour chaque message';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Si désactivé, une conversation animée vous alerte une seule fois, puis se met à jour en silence jusqu’à ce que vous la lisiez ou la fermiez.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Rechercher dans les personas de $name';
  }

  @override
  String get personaGallerySearchOwn => 'Rechercher dans vos personas';

  @override
  String get personaGallerySortBy => 'Trier par';

  @override
  String get personaGallerySortName => 'Nom (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Les plus utilisées';

  @override
  String get personaGallerySortRecentlyUsed => 'Utilisées récemment';

  @override
  String get personaGalleryViewGallery => 'Galerie';

  @override
  String get personaGalleryViewList => 'Liste';

  @override
  String get personaGalleryViewAvatars => 'Avatars';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown sur $total personas';
  }

  @override
  String get personaGalleryNoMatch =>
      'Aucune persona ne correspond à votre recherche.';

  @override
  String get personaGalleryLoadFailed => 'Impossible de charger les personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas publiques',
      one: '$count persona publique',
    );
    return 'Les autres voient $_temp0.';
  }

  @override
  String get personaGalleryShowHidden =>
      'Afficher les non répertoriées et les privées';

  @override
  String get personaGalleryManage => 'Gérer les personas';

  @override
  String get personaGalleryNonePublic =>
      'Aucune de vos personas n’est encore publique. Les autres voient une persona ici dès que vous réglez sa visibilité sur Public.';

  @override
  String get personaGalleryNoBio => 'Pas encore de bio.';

  @override
  String personaGalleryCreated(String date) {
    return 'Créée le $date';
  }

  @override
  String get personaBulkSelect => 'Sélectionner';

  @override
  String get personaBulkSelectAll => 'Tout sélectionner';

  @override
  String personaBulkSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnées',
      one: '$count sélectionnée',
    );
    return '$_temp0';
  }

  @override
  String get personaFilterAll => 'Tous';

  @override
  String get personaBulkMakePublic => 'Rendre publiques';

  @override
  String get personaBulkMakeUnlisted => 'Rendre non répertoriées';

  @override
  String get personaBulkMakePrivate => 'Rendre privées';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas publiques',
      one: '$count persona publique',
    );
    return 'Rendre $_temp0 ?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas privées',
      one: '$count persona privée',
    );
    return 'Rendre $_temp0 ?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Supprimer $_temp0 ?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Les autres les verront dans votre liste de personas et pourront ouvrir leurs profils. Vous pouvez revenir en arrière à tout moment.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Leurs profils seront masqués aux autres. Leurs noms et avatars resteront visibles sur leurs messages et réactions.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Vous pourrez restaurer les personas supprimées plus tard dans Réglages › Personas, sous « Personas supprimées ».';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas sont maintenant publiques',
      one: '$count persona est maintenant publique',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas sont maintenant non répertoriées',
      one: '$count persona est maintenant non répertoriée',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas sont maintenant privées',
      one: '$count persona est maintenant privée',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas supprimées',
      one: '$count persona supprimée',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Impossible de modifier les personas. Réessayez.';

  @override
  String get personaFilterEmpty => 'Aucune persona ici.';

  @override
  String get personaGalleryChooseFeatured =>
      'Choisir les personas à mettre en avant';

  @override
  String get personaUndo => 'Annuler';

  @override
  String get personaReactionsTitle => 'Vos réactions';

  @override
  String get personaReactionsEveryoneElse => 'TOUS LES AUTRES';

  @override
  String get personaReactionsCurrent => 'ACTUEL';

  @override
  String get personaReactionsAccount => 'Compte';

  @override
  String get personaReactionsSomeoneElse =>
      'Réagir en tant que quelqu\'un d\'autre...';

  @override
  String get personaReactionsDone => 'Terminé';

  @override
  String get personaSettingsReactionsHeader => 'Réactions';

  @override
  String get personaSettingsMultiReactions =>
      'Réagir en tant que plusieurs personas à la fois';

  @override
  String get personaDuplicateButton => 'Dupliquer le persona';

  @override
  String personaCopyOf(String name) {
    return 'Copie de $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count discussions',
      one: '$count discussion',
    );
    return 'Tes signaux partout · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count discussions',
      one: '$count discussion',
    );
    return 'Activer partout ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Activer $label partout';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Tout désactiver';

  @override
  String get signalsEverywhereRestore => 'Restaurer…';

  @override
  String get signalsEverywhereNone =>
      'Aucun de tes signaux n’est activé nulle part.';

  @override
  String get signalsRestoreTitle => 'Restaurer tes signaux ?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Rétablit ce que tu avais activé avant d’activer $label partout ($time). Ce que tu y as activé maintenant sera désactivé.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Rétablit ce que tu avais activé avant de tout désactiver ($time). Ce que tu y as activé maintenant sera désactivé.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Rétablit ce que tu avais activé avant ta dernière restauration ($time). Ce que tu y as activé maintenant sera désactivé.';
  }

  @override
  String get signalsRestoreNow => 'Maintenant';

  @override
  String get signalsRestoreAfter => 'Après';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Laissées de côté, car tu ne peux plus y écrire : $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Restaurer';

  @override
  String get signalsRestoreUnavailable =>
      'Impossible de charger ce que « Restaurer » changerait. Réessaie.';

  @override
  String get signalsRestoreNothing => 'Il n’y a rien à restaurer.';

  @override
  String get signalsProfileMenu => 'Signaux';

  @override
  String get signalsEverywhereTurnOffChat => 'Désactiver les signaux';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Rétablit ce que tu avais activé avant ta dernière modification partout ($time). Ce que tu y as activé maintenant sera désactivé.';
  }

  @override
  String get personaCopyBadge => 'Nouveau persona';

  @override
  String get deletedPersonasTitle => 'Personas supprimées';

  @override
  String get deletedPersonasDescription =>
      'Les personas supprimées apparaissent toujours sur leurs anciens messages, mais personne ne peut les choisir et elles ne comptent pas dans votre limite. Restaurer une persona la fait revenir telle quelle, avec son historique.';

  @override
  String get deletedPersonasShow => 'Afficher les personas supprimées';

  @override
  String get deletedPersonasLoadFailed =>
      'Les personas supprimées n\'ont pas pu être chargées.';

  @override
  String get deletedPersonasEmpty => 'Aucune persona supprimée.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Supprimée le $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utilisée $count fois',
      one: 'Utilisée une fois',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Restaurer';

  @override
  String personaRestored(String name) {
    return '$name est de retour.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Revenue sans $items : une autre persona les utilise maintenant.';
  }

  @override
  String get personaRestoreFailed => 'La persona n\'a pas pu être restaurée.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Restaurer $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Les stickers conservent leur propre taille, jusqu’à 2048 pixels de côté, et doivent peser moins de $maxSize. Les images statiques plus grandes sont réduites et compressées automatiquement. Les stickers animés et les SVG doivent déjà respecter cette limite.';
  }

  @override
  String get importedUserTag => 'Importé';

  @override
  String get importedUserTooltip =>
      'Compte provisoire pour une personne absente de Tyne : ces messages ont été importés depuis Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name n’est pas sur Tyne : cette conversation a été importée depuis Discord, et les nouveaux messages ne lui parviendront pas.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Trier et regrouper';

  @override
  String get guildEmojiSortName => 'Nom (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Ajoutés récemment';

  @override
  String get guildEmojiGroupSplit => 'Non animés et animés séparés';

  @override
  String get guildEmojiGroupTogether => 'Tous dans une seule liste';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojis ($count)';
  }

  @override
  String get forwardAs => 'Transférer en tant que';

  @override
  String forwardAsName(String name) {
    return 'Transférer en tant que $name';
  }

  @override
  String get personaGroupNew => 'Nouveau groupe';

  @override
  String get personaGroupNameLabel => 'Nom du groupe';

  @override
  String get personaGroupCreate => 'Créer le groupe';

  @override
  String get personaGroupRename => 'Renommer le groupe';

  @override
  String get personaGroupDelete => 'Supprimer le groupe';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Supprimer le groupe « $name » ? Les personas qu\'il contient sont conservées.';
  }

  @override
  String get personaGroupNone => 'Dans aucun groupe';

  @override
  String get personaGroups => 'Groupes';

  @override
  String get personaGroupAddTo => 'Ajouter au groupe';

  @override
  String get personaGroupNewEllipsis => 'Nouveau groupe…';

  @override
  String get personaGroupSelectMembers => 'Sélectionner ses personas';

  @override
  String get personaGroupsDone => 'Terminé';

  @override
  String personaGroupOptions(String name) {
    return 'Options de $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Retirer de « $name »';
  }

  @override
  String get personaGroupFailed =>
      'Impossible de modifier les groupes. Réessayez.';

  @override
  String get personaMentionableByLabel => 'Qui peut mentionner';

  @override
  String get personaMentionableByEveryone => 'Tout le monde';

  @override
  String get personaMentionableBySelf => 'Vous uniquement';

  @override
  String get personaMentionableByNobody => 'Personne';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Tout le monde peut trouver cette persona en tapant @ ou en cherchant.';

  @override
  String get personaMentionableBySelfDescription =>
      'Seul votre compte la trouve en tapant @ ou en cherchant.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Exclue des suggestions @ et des filtres de recherche, y compris les vôtres. Elle peut toujours parler, et son profil suit la visibilité.';

  @override
  String get personaMentionableByFollows =>
      'Suit la visibilité tant que vous n’avez pas choisi.';

  @override
  String get personaMentionableByFollowVisibility => 'Suivre la visibilité';

  @override
  String get personaBulkMentions => 'Mentions';

  @override
  String get personaBulkMentionsEveryone =>
      'Autoriser les mentions par tout le monde';

  @override
  String get personaBulkMentionsSelf =>
      'Autoriser les mentions par vous uniquement';

  @override
  String get personaBulkMentionsNobody =>
      'N’autoriser les mentions par personne';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Tout le monde peut désormais mentionner $_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Seul votre compte peut désormais mentionner $_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Plus personne ne peut mentionner $_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Les mentions de $_temp0 suivent désormais la visibilité';
  }

  @override
  String get personaNotMentionable =>
      'Personne ne voit cette persona dans les suggestions de mention';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Retirer ce message des messages enregistrés ?';

  @override
  String get chatAudioViewCover => 'Afficher la pochette';

  @override
  String get mediaViewerShowControls => 'Afficher les commandes';

  @override
  String get mediaViewerHideControls => 'Masquer les commandes';

  @override
  String get personaBlockButton => 'Bloquer';

  @override
  String get personaUnblockButton => 'Débloquer';

  @override
  String get personaBlockConfirmTitle => 'Bloquer la persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Bloquer $personaName ? Ses messages seront repliés, comme ceux d’un utilisateur bloqué. Les autres personas de $ownerName ne seront pas concernées.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Débloquer la persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Débloquer $personaName ?';
  }

  @override
  String get personaBlockFailed =>
      'Impossible de bloquer la persona. Réessaie.';

  @override
  String get personaUnblockFailed =>
      'Impossible de débloquer la persona. Réessaie.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Ajouter une espace après les émojis';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Désactivez cette option pour coller les émojis les uns aux autres, pour les images composées de plusieurs émojis.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'espacement des émojis';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Politique de confidentialité de l\'app Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Vous êtes hors ligne. Tyne se reconnectera dès que vous serez de nouveau en ligne.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Le contenu 18+ est désactivé sur iPhone et iPad. Pour voir ici les communautés et les salons marqués 18+, ouvrez Tyne sur le web ou sur ordinateur, allez dans « Confidentialité » dans vos paramètres et activez « Autoriser le contenu 18+ sur iPhone et iPad ».';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Pour choisir « Afficher » ici, ouvrez Tyne sur le web ou sur ordinateur, allez dans « Confidentialité » dans vos paramètres et activez « Autoriser le contenu 18+ sur iPhone et iPad ».';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Il semble que vous utilisiez $processor. Ajouter le traitement de Tyne par-dessus peut provoquer un effet de pompage ou de la distorsion. L\'entrée directe transmet votre audio tel quel.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Réception en arrière-plan limitée. Autorisez Tyne à s\'exécuter en arrière-plan pour que les notifications arrivent à temps';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Les rapports contiennent les journaux de plantage, les erreurs, les données de performance, la durée des requêtes réseau ainsi que les écrans et les appuis qui ont mené au problème, associés à un identifiant aléatoire propre à cette installation. Ils ne contiennent jamais le contenu des messages et sont envoyés uniquement à l\'outil de suivi des erreurs de Tyne. Vous pouvez désactiver cette option à tout moment.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Cette instance n\'est pas à jour pour cette application. Demandez à la personne qui gère $domain de la mettre à jour.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain utilise une version du serveur plus récente que celle prise en charge par cette application. Mettez l\'application à jour, puis réessayez.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain n\'utilise pas de connexion sécurisée (https). Tyne ne se connecte en http qu\'aux instances de votre réseau local.';
  }

  @override
  String get assistantNeedsLoginTyne =>
      'Ouvrez Tyne et connectez-vous d’abord.';

  @override
  String get assistantNotFoundTyne => 'Tyne n’a pas trouvé cela.';

  @override
  String get assistantFailedTyne => 'Tyne n’a pas pu terminer cette action.';

  @override
  String get assistantOkOpenedTyne => 'Ouverture de Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne demande votre code PIN lorsqu\'il est resté en arrière-plan pendant la durée que vous avez choisie. Le verrouillage de l\'application s\'applique à tous les comptes de cet appareil.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne s\'ouvrira sans demander votre code PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Déverrouiller Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Déverrouiller Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Exiger un code PIN pour ouvrir Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Activé. Se verrouille dès que vous quittez Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Exiger un code PIN ou $method pour ouvrir Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Impossible de rejoindre cette conférence depuis cette connexion pour le moment. Redémarrez Tyne et réessayez.';

  @override
  String messageA11yAccount(String name) {
    return 'Compte : $name';
  }

  @override
  String get personaRemoveTagPair => 'Supprimer la paire de balises';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne enregistre chaque favori sous forme de fichier sur ce téléphone et met à jour les copies quand vous ajoutez ou retirez des favoris. Si le fichier original d\'un favori n\'est plus disponible, vous pouvez le restaurer à partir de cette copie.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne enregistre chaque favori sous forme de fichier dans un dossier de votre choix et met à jour ce dossier quand vous ajoutez ou retirez des favoris. Si le fichier original d\'un favori n\'est plus disponible, vous pouvez le restaurer à partir de cette copie.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Cette archive a été créée par une version plus récente de Tyne. Mettez l\'application à jour et réessayez.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Ce fichier est illisible. Choisissez une archive de favoris Tyne (.zip) ou une liste de liens (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne n\'a pas pu enregistrer les copies sur ce téléphone. Réessayez.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne ne trouve pas le dossier. Reconnectez le disque ou choisissez un autre dossier.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne n\'a pas le droit d\'écrire dans ce dossier. Choisissez un autre dossier ou modifiez ses autorisations.';

  @override
  String get backupCodesGenerateNew => 'Générer de nouveaux codes';

  @override
  String get backupCodesGenerateNewDescription =>
      'Obtenez un nouveau jeu de codes de secours pour récupérer votre compte. Vos anciens codes cesseront de fonctionner.';

  @override
  String get backupCodesRegenerateTitle => 'Régénérer les codes de secours';

  @override
  String get backupCodesRegenerateDescription =>
      'Cela invalidera vos codes de secours actuels et en générera de nouveaux.';

  @override
  String get discardChangesTitle =>
      'Abandonner les modifications non enregistrées ?';

  @override
  String get discardChangesDescription =>
      'Vos modifications n\'ont pas été enregistrées. Une fois abandonnées, elles ne pourront plus être récupérées.';

  @override
  String get discardChangesKeepEditing => 'Continuer la modification';

  @override
  String get discardChangesConfirm => 'Abandonner les modifications';

  @override
  String personaDraftRestored(String time) {
    return 'Modifications non enregistrées restaurées ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Modifications non enregistrées restaurées ($time), sans les nouvelles images.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Gardez plusieurs comptes connectés à la fois, sur Tyne et sur d\'autres instances, avec une barre des comptes, un sélecteur de compte et une seule boîte de réception pour tous.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne se reconnecte. Réessayez dès que vous serez de nouveau en ligne.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'La connexion a été coupée un instant. Tyne vous reconnecte.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne n\'a pas répondu à temps à la demande de connexion.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne n\'a pas pu joindre le serveur vocal.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Le salon est peut-être plein, ou il nécessite une version plus récente de Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne est occupé et n’a pas pu préparer $filename. Réessayez dans un instant.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename n’a pas pu être envoyé. Tyne retire des photos et des vidéos les informations cachées, comme la position, et n’a pas pu le faire pour ce fichier. Essayez d’en enregistrer une nouvelle copie au format PNG ou JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename n’a pas pu être envoyé. Tyne retire des photos et des vidéos les informations cachées, comme la position, et n’a pas pu le faire pour ce fichier. Essayez de le convertir dans un autre format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Conserver les émojis et avatars inutilisés pendant';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Inclut les icônes de communauté.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 an';

  @override
  String get voiceMinimizeOwnPicture => 'Réduire ma propre image';

  @override
  String get voiceShowOwnPicture => 'Afficher ma propre image';
}
