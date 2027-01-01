// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class ForkLocalizationsEs extends ForkLocalizations {
  ForkLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Cambiar persona';

  @override
  String get chatAttachmentPanelVoice => 'Voz';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Botón del selector rápido';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Reemplaza el botón de mensaje de voz por un botón de selector rápido para una navegación ágil';

  @override
  String get userSettingsCheckForUpdates => 'Buscar actualizaciones';

  @override
  String get userSettingsCheckingForUpdates => 'Buscando actualizaciones…';

  @override
  String get userSettingsAppUpToDate => 'Tyne está actualizado';

  @override
  String get userSettingsUpdateAvailableTitle => 'Actualización disponible';

  @override
  String get userSettingsUpdateDownloadAction => 'Descargar e instalar';

  @override
  String get userSettingsUpdateInstallAction => 'Instalar actualización';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Descargando actualización ($percent %)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Error al buscar o descargar la actualización.';

  @override
  String get personaSelectTitle => 'Seleccionar persona';

  @override
  String get personaSettingsHeader => 'Ajustes de personas';

  @override
  String get personaManageAction => 'Gestionar';

  @override
  String get personaSearchPlaceholder =>
      'Buscar personas, etiquetas, pronombres...';

  @override
  String get personaModeManual => 'Manual';

  @override
  String get personaModeLast => 'Usada por última vez';

  @override
  String get personaModeManualDescription =>
      'Envía siempre como la persona seleccionada hasta que se cambie.';

  @override
  String get personaModeLastDescription =>
      'Cambia automáticamente a la persona utilizada en tu último mensaje.';

  @override
  String get personaRecentHeader => 'PERSONAS RECIENTES';

  @override
  String personaAllHeader(int count) {
    return 'TODAS LAS PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'RESULTADOS DE BÚSQUEDA ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Cuenta principal (Por defecto)';

  @override
  String get personaEmptyState =>
      'Aún no hay ninguna persona configurada. Crea una desde Gestionar personas.';

  @override
  String get personaEmptySearch => 'No se encontraron personas que coincidan.';

  @override
  String get personaEditTitle => 'Editar persona';

  @override
  String get personaCreateTitle => 'Crear persona';

  @override
  String get personaDisplayNameLabel => 'Nombre visible';

  @override
  String get personaPronounsLabel => 'Pronombres';

  @override
  String get personaPronounsHint => 'p. ej. ella/él';

  @override
  String get personaAliasesLabel => 'Alias';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp =>
      'Otros nombres para encontrar a esta persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Añadir alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Quitar alias';

  @override
  String get personaBioHint => 'Cuenta a los demás sobre esta persona...';

  @override
  String get personaUpdatedToast => 'Persona actualizada';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Error al actualizar la persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Nombre de la persona';

  @override
  String personaSendingAsTag(String name) {
    return 'Enviando como $name (Coincidencia por etiqueta)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Enviando como $name (Fijada)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Enviando como $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Publicando como $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Enviando como @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'No se ha enviado: tus personas aún no se han cargado.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'No se ha enviado: tus personas aún no se han cargado. ¿Enviarlo como @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Enviar de todos modos';

  @override
  String get personaMainAccount => 'Cuenta principal';

  @override
  String get personaEditPersona => 'Editar persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configura tu modo de persona activo, tu etiqueta de visualización personalizada y gestiona personas individuales.';

  @override
  String get personaDisplayTagSection => 'Etiqueta de visualización';

  @override
  String get personaDisplayTagDescription =>
      'La etiqueta de visualización aparecerá junto al nombre de todas las personas en los mensajes. Si no configuras ninguna, se mostrará la foto de perfil de tu cuenta.';

  @override
  String get personaDisplayTagLabel => 'Texto de la etiqueta de visualización';

  @override
  String get personaDisplayTagHint => 'p. ej. SYS';

  @override
  String get personaDisplayTagIconLabel =>
      'Icono de la etiqueta de visualización';

  @override
  String get personaUploadTagIcon => 'Subir icono';

  @override
  String get personaChangeTagIcon => 'Cambiar icono';

  @override
  String get personaRemoveTagIcon => 'Eliminar icono';

  @override
  String get personaChatPreviewTitle => 'Vista previa del chat';

  @override
  String get personaChatPreviewSampleMessage =>
      '¡Hola! Esta es una vista previa de cómo se ven los mensajes con tu etiqueta de visualización y tu persona activa.';

  @override
  String get personaListTitle => 'Personas configuradas';

  @override
  String get personaAddButton => 'Añadir persona';

  @override
  String get personaActiveBadge => 'Activa';

  @override
  String get personaMakeActive => 'Activar';

  @override
  String get personaDeleteTitle => 'Eliminar persona';

  @override
  String personaDeleteMessage(String name) {
    return '¿Seguro que quieres eliminar \"$name\"? Más tarde puedes restaurar las personas eliminadas en Ajustes › Personas, en «Personas eliminadas».';
  }

  @override
  String get personaDeleteConfirm => 'Eliminar';

  @override
  String get personaDeletedToast => 'Persona eliminada';

  @override
  String get personaCreatedToast => 'Persona creada';

  @override
  String personaCreateFailedToast(String error) {
    return 'Error al crear la persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Cambiar avatar';

  @override
  String get personaRemoveAvatar => 'Eliminar avatar';

  @override
  String get personaUploadAvatar => 'Subir avatar';

  @override
  String get personaTagsLabel => 'Etiquetas de persona';

  @override
  String get personaAutoTagDisabledLabel =>
      'No reconocer las etiquetas de esta persona';

  @override
  String get personaAutoTagDisabledDescription =>
      'Escribir una de estas etiquetas no cambiará a esta persona. La etiqueta se envía tal como está escrita.';

  @override
  String get personaTagPrefixLabel => 'Prefijo';

  @override
  String get personaTagSuffixLabel => 'Sufijo';

  @override
  String get personaVisibilityLabel => 'Visibilidad';

  @override
  String get personaVisibilityUnlisted => 'Oculta';

  @override
  String get personaVisibilityPublic => 'Pública';

  @override
  String get personaVisibilityPrivate => 'Privada';

  @override
  String get personaNameRequired =>
      'Introduce un nombre para mostrar de la persona';

  @override
  String get personaNameTooLong =>
      'El nombre de la persona debe tener 100 caracteres o menos';

  @override
  String get personaTagPrefixTooLong =>
      'El prefijo de la etiqueta debe tener 32 caracteres o menos';

  @override
  String get personaTagSuffixTooLong =>
      'El sufijo de la etiqueta debe tener 32 caracteres o menos';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'La etiqueta \'$tag\' ya está en uso por \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Insertar marca de tiempo';

  @override
  String get chatAttachmentSendVoiceMessage => 'Enviar mensaje de voz';

  @override
  String get timestampPickerTitle => 'Insertar marca de tiempo';

  @override
  String get timestampPickerInsert => 'Insertar';

  @override
  String get timestampCopied => 'Marca de tiempo copiada';

  @override
  String get timestampPickerTimeLabel => 'Hora';

  @override
  String get timestampPickerDateLabel => 'FECHA';

  @override
  String get timestampPickerTimeSectionLabel => 'HORA';

  @override
  String get timestampPickerTimezoneLabel => 'ZONA HORARIA';

  @override
  String get timestampPickerFormatPreviewLabel => 'VISTA PREVIA DEL FORMATO';

  @override
  String get timestampPickerNlpPlaceholder =>
      'ej. mañana a las 3pm, en 2 horas, ahora';

  @override
  String get timestampPickerSearchTimezones => 'Buscar zonas horarias...';

  @override
  String get userProfileTimezoneSettingLabel => 'Zona horaria';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Se usa para mostrar tu hora local en tu perfil.';

  @override
  String get userProfileTimezoneNone => 'Ninguno';

  @override
  String get chatReactAs => 'Reaccionar como...';

  @override
  String get emojiCopy => 'Copiar emoji';

  @override
  String get emojiCopyLink => 'Copiar enlace';

  @override
  String get emojiMarkFrequentlyUsed => 'Marcar como de uso frecuente';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Desmarcar como de uso frecuente';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Marcar como de uso frecuente por esta persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Desmarcar como de uso frecuente por esta persona';

  @override
  String get personaSignatureEmojisLabel => 'Emojis de firma';

  @override
  String get personaSignatureEmojisDescription =>
      'Reaccionar con un emoji de firma siempre reaccionará como esta persona, independientemente de la persona activa.';

  @override
  String get personaAddSignatureEmoji => 'Añadir emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Este emoji ya está añadido como emoji de firma';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'El emoji de firma ya está en uso por la persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Eliminar emoji de firma';

  @override
  String get signalBarLabel => 'Barra de señales';

  @override
  String get signalBarShow => 'Mostrar barra de señales';

  @override
  String get signalBarHide => 'Ocultar barra de señales';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Nadie tiene esta señal activada';

  @override
  String get signalBarReset => 'Restablecer señal para todos';

  @override
  String signalBarTurnOff(String name) {
    return 'Desactivar $name';
  }

  @override
  String get signalBarDmTurnOn => 'Activar barra de señales';

  @override
  String get signalBarDmTurnOff => 'Desactivar barra de señales';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Usa $domain para la instancia predeterminada o la URL exacta de otra instancia.';
  }

  @override
  String get instanceResetToDefault =>
      'Restablecer a la instancia predeterminada';

  @override
  String get personaScopeTitle => 'La persona se aplica a';

  @override
  String get personaScopeGlobal => 'En todas partes';

  @override
  String get personaScopeGlobalDescription =>
      'Una persona para todos los canales.';

  @override
  String get personaScopeChannel => 'En cada canal';

  @override
  String get personaScopeChannelDescription =>
      'Cada canal conserva su propia persona. Los canales nuevos empiezan como tu cuenta.';

  @override
  String get personaActiveForChannel => 'Persona activa para este canal';

  @override
  String get personaPickerChannelOnly => 'Solo para este canal';

  @override
  String get personaProfilePrivate => 'El perfil de esta persona es privado.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'El archivo de imagen es demasiado grande. Por favor, elige un archivo de menos de $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Buscar en KLIPY';

  @override
  String get appUpdateDownloadFailed => 'No se pudo descargar la actualización';

  @override
  String get appUpdateInstallFailed => 'No se pudo instalar la actualización';

  @override
  String get personaChangeMessageFailed =>
      'No se pudo cambiar la persona del mensaje';

  @override
  String get personaActiveCleared => 'Persona activa quitada';

  @override
  String get klipyPoweredBy => 'Con la tecnología de KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Par de etiquetas \'$pattern\' duplicado en esta persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Añadir par de etiquetas ($count/5)';
  }

  @override
  String get personaTagExampleText => 'texto';

  @override
  String get personaPreviewNameFallback => 'Usuario';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne se cerró inesperadamente. Compartir datos anónimos de fallos y errores nos ayuda a solucionar los problemas más rápido.';

  @override
  String get crashReportingSectionDescription =>
      'Ayuda a corregir errores en Tyne compartiendo datos de fallos y rendimiento. Está desactivado de forma predeterminada.';

  @override
  String get crashReportingDescription =>
      'Los informes se envían al sistema de seguimiento de errores propio de Tyne, incluso cuando hayas iniciado sesión en otra instancia. No incluyen nombres de instancias, identificadores ni el contenido de los mensajes.';

  @override
  String get instanceStatusSignalLink =>
      'Únete a nuestro chat de Signal para recibir novedades';

  @override
  String get instanceOutageBody => 'Intentando volver a conectar…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain está en mantenimiento. Tyne se volverá a conectar por sí solo cuando vuelva a estar disponible.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'No se pudo ejecutar /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'El script del comando tiene un problema.';

  @override
  String guildCommandOneLine(String name) {
    return 'Lo que escribas después de /$name tiene que caber en una línea.';
  }

  @override
  String get permissionCreateCommands => 'Crear comandos';

  @override
  String get permissionManageCommands => 'Gestionar comandos';

  @override
  String get permissionUseExternalCommands => 'Usar comandos externos';

  @override
  String get permissionCreateCommandsDescription =>
      'Crear comandos para esta comunidad y editar o eliminar los tuyos.';

  @override
  String get permissionManageCommandsDescription =>
      'Editar o eliminar los comandos de cualquiera en esta comunidad.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Usar comandos de otras comunidades.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Usar comandos de otras comunidades en este canal.';

  @override
  String get guildSettingsCategoryMessageTools => 'Herramientas de mensajes';

  @override
  String get guildSettingsCommands => 'Comandos';

  @override
  String get guildCommandsLoadFailed => 'No se pudieron cargar los comandos.';

  @override
  String get guildCommandsSubtitle =>
      'Mensajes que los miembros pueden publicar escribiendo /name.';

  @override
  String get guildCommandsSlots => 'Espacios para comandos';

  @override
  String get guildCommandsNew => 'Nuevo comando';

  @override
  String get guildCommandsSearch => 'Buscar comandos';

  @override
  String get guildCommandsEmptyTitle => 'No hay comandos';

  @override
  String get guildCommandsEmptyBody => 'Esta comunidad aún no tiene comandos.';

  @override
  String get guildCommandsSaved => 'Comandos guardados';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'No se pudo guardar /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Editar /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return '¿Eliminar /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'No se puede deshacer. Los mensajes hechos con él siguen mostrando qué comando los hizo.';

  @override
  String get guildCommandDelete => 'Eliminar';

  @override
  String get guildCommandDeleteCommand => 'Eliminar comando';

  @override
  String get guildCommandSectionCommand => 'Comando';

  @override
  String get guildCommandName => 'Nombre';

  @override
  String get guildCommandNameInvalid =>
      'Usa minúsculas, números, - y _, hasta 32 caracteres.';

  @override
  String get guildCommandNameTaken =>
      'Otro comando o un comando integrado ya tiene este nombre.';

  @override
  String get guildCommandDescription => 'Descripción';

  @override
  String get guildCommandSectionInput => 'Entrada';

  @override
  String get guildCommandInputNone => 'Ninguno';

  @override
  String get guildCommandInputOptional => 'Opcional';

  @override
  String get guildCommandInputRequired => 'Obligatorio';

  @override
  String get guildCommandHint => 'Pista';

  @override
  String get guildCommandMessage => 'Mensaje';

  @override
  String get guildCommandInsert => 'Insertar:';

  @override
  String get guildCommandInsertPerson => 'Quien lo usa';

  @override
  String get guildCommandInsertInput => 'Lo que escriben';

  @override
  String get guildCommandPreview => 'Vista previa';

  @override
  String get guildCommandSampleInput => 'Texto de ejemplo';

  @override
  String guildCommandMadeWith(String name) {
    return 'Hecho con /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Vacía el cuadro de mensaje para usar /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Esto no publicaría nada, así que el comando fallaría.';

  @override
  String get guildCommandUseScriptEditor => 'Usar el editor de scripts';

  @override
  String get guildCommandUseBasicEditor => 'Usar el editor básico';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Ejecutar de nuevo';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'No hay ninguna etiqueta llamada $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'No hay ningún filtro llamado $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name nunca se cierra.';
  }

  @override
  String get guildCommandIssueTooLong => 'El script es demasiado largo.';

  @override
  String get guildCommandIssueTooLarge => 'El script genera demasiado texto.';

  @override
  String get guildCommandIssueTooSlow =>
      'El script ha tardado demasiado en ejecutarse.';

  @override
  String get guildCommandIssueInvalid => 'Esta parte no se puede leer.';

  @override
  String get guildCommandIssueFailed =>
      'Esta parte se ha detenido con un error.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Línea $line, columna $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Referencia de scripts';

  @override
  String get guildCommandReferencePerson => 'Quien lo usa, como mención';

  @override
  String get guildCommandReferencePersonName => 'El nombre de quien lo usa';

  @override
  String get guildCommandReferenceTarget =>
      'La primera persona que mencionen, si hay alguna';

  @override
  String get guildCommandReferenceTargetName => 'El nombre de esa persona';

  @override
  String get guildCommandReferenceChannel => 'El canal, como mención';

  @override
  String get guildCommandReferenceCommunity => 'El nombre de esta comunidad';

  @override
  String get guildCommandExampleRandom => 'Elegir una opción al azar';

  @override
  String get guildCommandExampleDepends =>
      'Cambiar el mensaje según lo que hayan escrito';

  @override
  String get guildCommandExampleOneWord => 'Elegir una palabra al azar';

  @override
  String get guildCommandExampleWordForNumber =>
      'Elegir la palabra según un número';

  @override
  String get guildCommandExampleOrdinal =>
      'Escribir un número como 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Guía completa de scripts';

  @override
  String get guildCommandCounters => 'Contadores';

  @override
  String get guildCommandCounterAdd => 'Añadir contador';

  @override
  String get guildCommandCounterSeparately => 'Contar por separado para cada:';

  @override
  String get guildCommandCounterPersonMentioned => 'Persona mencionada';

  @override
  String get guildCommandCounterChannel => 'Canal';

  @override
  String get guildCommandCounterPersonas => 'Contar las personas por separado';

  @override
  String get guildCommandCounterRemove => 'Quitar contador';

  @override
  String get guildCommandCounterReset => 'Restablecer recuentos';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return '¿Restablecer los recuentos de $name? Esto no se puede deshacer.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Usa minúsculas, números y _, empieza por una letra y no uses un nombre que ya usen los scripts.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Úsalo en un script como $variable. Cada ejecución suma uno primero, así que la primera lee 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Avisar con cada mensaje';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Si está desactivado, una conversación activa avisa una sola vez y luego se actualiza en silencio hasta que la leas o la descartes.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Buscar en las personas de $name';
  }

  @override
  String get personaGallerySearchOwn => 'Buscar en tus personas';

  @override
  String get personaGallerySortBy => 'Ordenar por';

  @override
  String get personaGallerySortName => 'Nombre (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Más usadas';

  @override
  String get personaGallerySortRecentlyUsed => 'Usadas recientemente';

  @override
  String get personaGalleryViewGallery => 'Galería';

  @override
  String get personaGalleryViewList => 'Lista';

  @override
  String get personaGalleryViewAvatars => 'Avatares';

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
    return '$shown de $total personas';
  }

  @override
  String get personaGalleryNoMatch =>
      'Ninguna persona coincide con tu búsqueda.';

  @override
  String get personaGalleryLoadFailed =>
      'No se han podido cargar las personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas públicas',
      one: '$count persona pública',
    );
    return 'Los demás ven $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Mostrar ocultas y privadas';

  @override
  String get personaGalleryManage => 'Gestionar personas';

  @override
  String get personaGalleryNonePublic =>
      'Ninguna de tus personas es pública todavía. Los demás ven una persona aquí cuando cambias su visibilidad a Pública.';

  @override
  String get personaGalleryNoBio => 'Aún no hay biografía.';

  @override
  String personaGalleryCreated(String date) {
    return 'Creada el $date';
  }

  @override
  String get personaBulkSelect => 'Seleccionar';

  @override
  String get personaBulkSelectAll => 'Seleccionar todas';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count seleccionadas';
  }

  @override
  String get personaFilterAll => 'Todas';

  @override
  String get personaBulkMakePublic => 'Hacer públicas';

  @override
  String get personaBulkMakeUnlisted => 'Ocultar';

  @override
  String get personaBulkMakePrivate => 'Hacer privadas';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'públicas $count personas',
      one: 'pública $count persona',
    );
    return '¿Hacer $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'privadas $count personas',
      one: 'privada $count persona',
    );
    return '¿Hacer $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return '¿Eliminar $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Los demás las verán en tu lista de personas y podrán abrir sus perfiles. Puedes cambiarlo cuando quieras.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Sus perfiles quedarán ocultos para los demás. Sus nombres y avatares seguirán apareciendo en sus mensajes y reacciones.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Más tarde puedes restaurar las personas eliminadas en Ajustes › Personas, en «Personas eliminadas».';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas ahora son públicas',
      one: '$count persona ahora es pública',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas ahora están ocultas',
      one: '$count persona ahora está oculta',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas ahora son privadas',
      one: '$count persona ahora es privada',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se han eliminado $count personas',
      one: 'Se ha eliminado $count persona',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'No se han podido cambiar las personas. Inténtalo de nuevo.';

  @override
  String get personaFilterEmpty => 'No hay personas aquí.';

  @override
  String get personaGalleryChooseFeatured => 'Elegir personas para destacar';

  @override
  String get personaUndo => 'Deshacer';

  @override
  String get personaReactionsTitle => 'Tus reacciones';

  @override
  String get personaReactionsEveryoneElse => 'TODOS LOS DEMÁS';

  @override
  String get personaReactionsCurrent => 'ACTUAL';

  @override
  String get personaReactionsAccount => 'Cuenta';

  @override
  String get personaReactionsSomeoneElse => 'Reaccionar como alguien más...';

  @override
  String get personaReactionsDone => 'Hecho';

  @override
  String get personaSettingsReactionsHeader => 'Reacciones';

  @override
  String get personaSettingsMultiReactions =>
      'Reaccionar como varias personas a la vez';

  @override
  String get personaDuplicateButton => 'Duplicar persona';

  @override
  String personaCopyOf(String name) {
    return 'Copia de $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Tus señales en todas partes · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Activar en todas partes ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Activar $label en todas partes';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Desactivar todas';

  @override
  String get signalsEverywhereRestore => 'Restaurar…';

  @override
  String get signalsEverywhereNone =>
      'No tienes ninguna señal activada en ningún sitio.';

  @override
  String get signalsRestoreTitle => '¿Restaurar tus señales?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Recupera lo que tenías activado antes de activar $label en todas partes ($time). Lo que tienes activado ahí ahora se desactivará.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Recupera lo que tenías activado antes de desactivarlo todo ($time). Lo que tienes activado ahí ahora se desactivará.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Recupera lo que tenías activado antes de tu última restauración ($time). Lo que tienes activado ahí ahora se desactivará.';
  }

  @override
  String get signalsRestoreNow => 'Ahora';

  @override
  String get signalsRestoreAfter => 'Después';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Se omiten porque ya no puedes escribir en ellos: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Restaurar';

  @override
  String get signalsRestoreUnavailable =>
      'No se ha podido cargar lo que cambiaría «Restaurar». Inténtalo de nuevo.';

  @override
  String get signalsRestoreNothing => 'No hay nada que restaurar.';

  @override
  String get signalsProfileMenu => 'Señales';

  @override
  String get signalsEverywhereTurnOffChat => 'Desactivar señales';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Recupera lo que tenías activado antes de tu último cambio en todas partes ($time). Lo que tienes activado ahí ahora se desactivará.';
  }

  @override
  String get personaCopyBadge => 'Nueva persona';

  @override
  String get deletedPersonasTitle => 'Personas eliminadas';

  @override
  String get deletedPersonasDescription =>
      'Las personas eliminadas siguen apareciendo en sus mensajes antiguos, pero nadie puede elegirlas y no cuentan para tu límite. Al restaurar una, vuelve la misma persona, con su historial.';

  @override
  String get deletedPersonasShow => 'Mostrar personas eliminadas';

  @override
  String get deletedPersonasLoadFailed =>
      'No se pudieron cargar las personas eliminadas.';

  @override
  String get deletedPersonasEmpty => 'No hay personas eliminadas.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Eliminada el $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usada $count veces',
      one: 'Usada una vez',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Restaurar';

  @override
  String personaRestored(String name) {
    return '$name ha vuelto.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Ha vuelto sin $items: ahora los tiene otra persona.';
  }

  @override
  String get personaRestoreFailed => 'No se pudo restaurar la persona.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Restaurar $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Las pegatinas conservan su propio tamaño, hasta 2048 píxeles por lado, y deben ocupar menos de $maxSize. Las imágenes estáticas más grandes se reducen y comprimen automáticamente. Las pegatinas animadas y los archivos SVG ya deben cumplir el límite.';
  }

  @override
  String get importedUserTag => 'Importado';

  @override
  String get importedUserTooltip =>
      'Marcador de posición para alguien que no está en Tyne: estos mensajes se importaron de Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name no está en Tyne: esta conversación se importó de Discord y los mensajes nuevos no le llegarán.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Ordenar y agrupar';

  @override
  String get guildEmojiSortName => 'Nombre (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Añadidos recientemente';

  @override
  String get guildEmojiGroupSplit => 'No animados y animados por separado';

  @override
  String get guildEmojiGroupTogether => 'Todos en una lista';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojis ($count)';
  }

  @override
  String get forwardAs => 'Reenviar como';

  @override
  String forwardAsName(String name) {
    return 'Reenviar como $name';
  }

  @override
  String get personaGroupNew => 'Nuevo grupo';

  @override
  String get personaGroupNameLabel => 'Nombre del grupo';

  @override
  String get personaGroupCreate => 'Crear grupo';

  @override
  String get personaGroupRename => 'Cambiar el nombre del grupo';

  @override
  String get personaGroupDelete => 'Eliminar grupo';

  @override
  String personaGroupDeleteConfirm(String name) {
    return '¿Eliminar el grupo «$name»? Las personas que contiene se conservan.';
  }

  @override
  String get personaGroupNone => 'Sin grupo';

  @override
  String get personaGroups => 'Grupos';

  @override
  String get personaGroupAddTo => 'Añadir al grupo';

  @override
  String get personaGroupNewEllipsis => 'Nuevo grupo…';

  @override
  String get personaGroupSelectMembers =>
      'Seleccionar las personas que contiene';

  @override
  String get personaGroupsDone => 'Listo';

  @override
  String personaGroupOptions(String name) {
    return 'Opciones de $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Quitar de «$name»';
  }

  @override
  String get personaGroupFailed =>
      'No se han podido cambiar los grupos. Inténtalo de nuevo.';

  @override
  String get personaMentionableByLabel => 'Quién puede mencionar';

  @override
  String get personaMentionableByEveryone => 'Todos';

  @override
  String get personaMentionableBySelf => 'Solo tú';

  @override
  String get personaMentionableByNobody => 'Nadie';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Cualquiera puede encontrar esta persona al escribir @ o al buscar.';

  @override
  String get personaMentionableBySelfDescription =>
      'Solo tu cuenta la encuentra al escribir @ o al buscar.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Excluida de las sugerencias de @ y de los filtros de búsqueda, también de los tuyos. Puede seguir hablando y su perfil sigue la visibilidad.';

  @override
  String get personaMentionableByFollows =>
      'Sigue la visibilidad hasta que elijas.';

  @override
  String get personaMentionableByFollowVisibility => 'Seguir la visibilidad';

  @override
  String get personaBulkMentions => 'Menciones';

  @override
  String get personaBulkMentionsEveryone => 'Permitir menciones de todos';

  @override
  String get personaBulkMentionsSelf => 'Permitir menciones solo de ti';

  @override
  String get personaBulkMentionsNobody => 'No permitir menciones de nadie';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Ahora todos pueden mencionar $_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Ahora solo tú puedes mencionar $_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Ahora nadie puede mencionar $_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Las menciones de $_temp0 ahora siguen la visibilidad';
  }

  @override
  String get personaNotMentionable =>
      'Nadie ve esta persona en las sugerencias de menciones';

  @override
  String get bookmarkRemoveConfirmDescription =>
      '¿Quitar este mensaje de guardados?';

  @override
  String get chatAudioViewCover => 'Ver portada';

  @override
  String get mediaViewerShowControls => 'Mostrar controles';

  @override
  String get mediaViewerHideControls => 'Ocultar controles';

  @override
  String get personaBlockButton => 'Bloquear';

  @override
  String get personaUnblockButton => 'Desbloquear';

  @override
  String get personaBlockConfirmTitle => 'Bloquear persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return '¿Bloquear a $personaName? Sus mensajes se contraerán, como los de un usuario bloqueado. Las demás personas de $ownerName no se verán afectadas.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Desbloquear persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return '¿Desbloquear a $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'No se ha podido bloquear la persona. Inténtalo de nuevo.';

  @override
  String get personaUnblockFailed =>
      'No se ha podido desbloquear la persona. Inténtalo de nuevo.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Añadir un espacio después de los emojis';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Desactívalo para poner los emojis pegados entre sí, para imágenes formadas por varios emojis.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword =>
      'espacio después de emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Política de privacidad de la app Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'No tienes conexión. Tyne se volverá a conectar cuando vuelvas a estar en línea.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'El contenido 18+ está desactivado en iPhone y iPad. Para ver aquí comunidades y canales marcados como 18+, abre Tyne en la web o en el escritorio, ve a «Privacidad» en tus ajustes y activa «Permitir contenido 18+ en iPhone y iPad».';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Para elegir «Mostrar» aquí, abre Tyne en la web o en el escritorio, ve a «Privacidad» en tus ajustes y activa «Permitir contenido 18+ en iPhone y iPad».';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Parece que estás usando $processor. Añadir encima el procesamiento de Tyne puede provocar bombeo o distorsión. La entrada directa envía tu audio sin modificar.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Entrega en segundo plano restringida. Permite que Tyne se ejecute en segundo plano para que las notificaciones lleguen a tiempo';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Los informes incluyen registros de fallos, errores, datos de rendimiento, tiempos de las solicitudes de red y las pantallas y toques que llevaron al problema, vinculados a un ID aleatorio de esta instalación. Nunca incluyen el contenido de los mensajes y solo se envían al sistema de seguimiento de errores propio de Tyne. Puedes desactivarlo en cualquier momento.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Esta instancia está desactualizada para esta aplicación. Pide a quien gestione $domain que la actualice.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain usa una versión del servidor más reciente de la que admite esta aplicación. Actualiza la aplicación e inténtalo de nuevo.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain no usa una conexión segura (https). Tyne solo se conecta por http a instancias de tu red local.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Abre Tyne e inicia sesión primero.';

  @override
  String get assistantNotFoundTyne => 'Tyne no ha podido encontrar eso.';

  @override
  String get assistantFailedTyne => 'Tyne no ha podido completar eso.';

  @override
  String get assistantOkOpenedTyne => 'Abriendo Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne te pide el PIN cuando ha estado en segundo plano durante el tiempo que elijas. El bloqueo de la aplicación se aplica a todas las cuentas de este dispositivo.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne se abrirá sin pedirte el PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Desbloquear Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Desbloquear Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Pedir un PIN para abrir Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Activado. Se bloquea en cuanto sales de Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Pedir un PIN o $method para abrir Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Todavía no puedes unirte a este escenario desde esta conexión. Reinicia Tyne e inténtalo de nuevo.';

  @override
  String messageA11yAccount(String name) {
    return 'Cuenta: $name';
  }

  @override
  String get personaRemoveTagPair => 'Quitar par de etiquetas';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne guarda cada favorito como un archivo en este teléfono y actualiza las copias cuando añades o quitas favoritos. Si el archivo original de un favorito ya no está disponible, puedes restaurarlo desde esta copia.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne guarda cada favorito como un archivo en la carpeta que elijas y la actualiza cuando añades o quitas favoritos. Si el archivo original de un favorito ya no está disponible, puedes restaurarlo desde esta copia.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Este archivo comprimido se creó con una versión más reciente de Tyne. Actualiza la aplicación e inténtalo de nuevo.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'No se puede leer ese archivo. Elige un archivo comprimido de favoritos de Tyne (.zip) o una lista de enlaces (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne no ha podido guardar las copias en este teléfono. Inténtalo de nuevo.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne no encuentra la carpeta. Vuelve a conectar la unidad o elige otra carpeta.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne no tiene permiso para escribir en esta carpeta. Elige otra carpeta o cambia sus permisos.';

  @override
  String get backupCodesGenerateNew => 'Generar códigos nuevos';

  @override
  String get backupCodesGenerateNewDescription =>
      'Obtén un nuevo conjunto de códigos de respaldo para recuperar la cuenta. Tus códigos anteriores dejarán de funcionar.';

  @override
  String get backupCodesRegenerateTitle => 'Regenerar códigos de respaldo';

  @override
  String get backupCodesRegenerateDescription =>
      'Esto invalidará tus códigos de respaldo existentes y generará otros nuevos.';

  @override
  String get discardChangesTitle => '¿Descartar los cambios sin guardar?';

  @override
  String get discardChangesDescription =>
      'Tus cambios no se han guardado. Una vez descartados, no se podrán recuperar.';

  @override
  String get discardChangesKeepEditing => 'Seguir editando';

  @override
  String get discardChangesConfirm => 'Descartar cambios';

  @override
  String personaDraftRestored(String time) {
    return 'Se han recuperado los cambios sin guardar ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Se han recuperado los cambios sin guardar ($time), sin las imágenes nuevas.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Mantén varias cuentas con la sesión iniciada a la vez, en Tyne y en otras instancias, con una barra de cuentas, un selector de cuentas y una sola bandeja de entrada para todas.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne se está volviendo a conectar. Inténtalo de nuevo cuando vuelvas a estar en línea.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'La conexión se ha cortado un momento. Tyne te está volviendo a conectar.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne no ha respondido a tiempo a la solicitud para unirte.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne no ha podido conectar con el servidor de voz.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Puede que el canal esté lleno o que necesite una versión más reciente de Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne está ocupado y no ha podido preparar $filename. Vuelve a intentarlo en un momento.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'No se ha podido enviar $filename. Tyne elimina de las fotos y los vídeos los datos ocultos, como la ubicación, y no ha podido hacerlo con este archivo. Prueba a guardar una copia nueva como PNG o JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'No se ha podido enviar $filename. Tyne elimina de las fotos y los vídeos los datos ocultos, como la ubicación, y no ha podido hacerlo con este archivo. Prueba a convertirlo a otro formato.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Conservar los emojis y avatares sin usar durante';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Incluye los iconos de comunidades.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 año';

  @override
  String get voiceMinimizeOwnPicture => 'Minimizar mi propia imagen';

  @override
  String get voiceShowOwnPicture => 'Mostrar mi propia imagen';
}

/// The translations for Spanish Castilian, as used in Latin America and the Caribbean (`es_419`).
class ForkLocalizationsEs419 extends ForkLocalizationsEs {
  ForkLocalizationsEs419() : super('es_419');

  @override
  String get chatMessageChangePersona => 'Cambiar persona';

  @override
  String get chatAttachmentPanelVoice => 'Voz';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Botón del selector rápido';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Reemplaza el botón de mensaje de voz por un botón de selector rápido para una navegación ágil';

  @override
  String get userSettingsCheckForUpdates => 'Buscar actualizaciones';

  @override
  String get userSettingsCheckingForUpdates => 'Buscando actualizaciones…';

  @override
  String get userSettingsAppUpToDate => 'Tyne está actualizado';

  @override
  String get userSettingsUpdateAvailableTitle => 'Actualización disponible';

  @override
  String get userSettingsUpdateDownloadAction => 'Descargar e instalar';

  @override
  String get userSettingsUpdateInstallAction => 'Instalar actualización';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Descargando actualización ($percent %)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Error al buscar o descargar la actualización.';

  @override
  String get personaSelectTitle => 'Seleccionar persona';

  @override
  String get personaSettingsHeader => 'Configuración de personas';

  @override
  String get personaManageAction => 'Administrar';

  @override
  String get personaSearchPlaceholder =>
      'Buscar personas, etiquetas, pronombres...';

  @override
  String get personaModeManual => 'Manual';

  @override
  String get personaModeLast => 'Usada por última vez';

  @override
  String get personaModeManualDescription =>
      'Siempre envía como la persona seleccionada hasta que se cambie.';

  @override
  String get personaModeLastDescription =>
      'Cambia automáticamente a la persona utilizada en tu último mensaje.';

  @override
  String get personaRecentHeader => 'PERSONAS RECIENTES';

  @override
  String personaAllHeader(int count) {
    return 'TODAS LAS PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'RESULTADOS DE BÚSQUEDA ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Cuenta principal (Por defecto)';

  @override
  String get personaEmptyState =>
      'Aún no hay ninguna persona configurada. Crea una desde Administrar personas.';

  @override
  String get personaEmptySearch => 'No se encontraron personas que coincidan.';

  @override
  String get personaEditTitle => 'Editar persona';

  @override
  String get personaCreateTitle => 'Crear persona';

  @override
  String get personaDisplayNameLabel => 'Nombre visible';

  @override
  String get personaPronounsLabel => 'Pronombres';

  @override
  String get personaPronounsHint => 'ej. ella/él';

  @override
  String get personaAliasesLabel => 'Alias';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp =>
      'Otros nombres para encontrar a esta persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Agregar alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Quitar alias';

  @override
  String get personaBioHint => 'Cuéntale a los demás sobre esta persona...';

  @override
  String get personaUpdatedToast => 'Persona actualizada';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Error al actualizar la persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Nombre de la persona';

  @override
  String personaSendingAsTag(String name) {
    return 'Enviando como $name (Coincidencia por etiqueta)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Enviando como $name (Fijada)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Enviando como $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Publicando como $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Enviando como @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'No se envió: tus personas todavía no se cargaron.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'No se envió: tus personas todavía no se cargaron. ¿Enviarlo como @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Enviar de todos modos';

  @override
  String get personaMainAccount => 'Cuenta principal';

  @override
  String get personaEditPersona => 'Editar persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configura tu modo de persona activo, tu etiqueta de visualización personalizada y administra personas individuales.';

  @override
  String get personaDisplayTagSection => 'Etiqueta de visualización';

  @override
  String get personaDisplayTagDescription =>
      'La etiqueta de visualización aparecerá junto al nombre de todas las personas en los mensajes. Si no configuras ninguna, se mostrará la foto de perfil de tu cuenta.';

  @override
  String get personaDisplayTagLabel => 'Texto de la etiqueta de visualización';

  @override
  String get personaDisplayTagHint => 'ej. SYS';

  @override
  String get personaDisplayTagIconLabel =>
      'Ícono de la etiqueta de visualización';

  @override
  String get personaUploadTagIcon => 'Subir ícono';

  @override
  String get personaChangeTagIcon => 'Cambiar ícono';

  @override
  String get personaRemoveTagIcon => 'Quitar ícono';

  @override
  String get personaChatPreviewTitle => 'Vista previa del chat';

  @override
  String get personaChatPreviewSampleMessage =>
      '¡Hola! Esta es una vista previa de cómo se ven los mensajes con tu etiqueta de visualización y tu persona activa.';

  @override
  String get personaListTitle => 'Personas configuradas';

  @override
  String get personaAddButton => 'Agregar persona';

  @override
  String get personaActiveBadge => 'Activa';

  @override
  String get personaMakeActive => 'Activar';

  @override
  String get personaDeleteTitle => 'Eliminar persona';

  @override
  String personaDeleteMessage(String name) {
    return '¿Seguro que quieres eliminar \"$name\"? Más tarde puedes restaurar las personas eliminadas en Configuración › Personas, en «Personas eliminadas».';
  }

  @override
  String get personaDeleteConfirm => 'Eliminar';

  @override
  String get personaDeletedToast => 'Persona eliminada';

  @override
  String get personaCreatedToast => 'Persona creada';

  @override
  String personaCreateFailedToast(String error) {
    return 'Error al crear la persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Cambiar avatar';

  @override
  String get personaRemoveAvatar => 'Eliminar avatar';

  @override
  String get personaUploadAvatar => 'Subir avatar';

  @override
  String get personaTagsLabel => 'Etiquetas de persona';

  @override
  String get personaAutoTagDisabledLabel =>
      'No reconocer las etiquetas de esta persona';

  @override
  String get personaAutoTagDisabledDescription =>
      'Escribir una de estas etiquetas no cambiará a esta persona. La etiqueta se envía tal como está escrita.';

  @override
  String get personaTagPrefixLabel => 'Prefijo';

  @override
  String get personaTagSuffixLabel => 'Sufijo';

  @override
  String get personaVisibilityLabel => 'Visibilidad';

  @override
  String get personaVisibilityUnlisted => 'No listada';

  @override
  String get personaVisibilityPublic => 'Pública';

  @override
  String get personaVisibilityPrivate => 'Privada';

  @override
  String get personaNameRequired =>
      'Ingresa un nombre para mostrar de la persona';

  @override
  String get personaNameTooLong =>
      'El nombre de la persona debe tener 100 caracteres o menos';

  @override
  String get personaTagPrefixTooLong =>
      'El prefijo de la etiqueta debe tener 32 caracteres o menos';

  @override
  String get personaTagSuffixTooLong =>
      'El sufijo de la etiqueta debe tener 32 caracteres o menos';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'La etiqueta \'$tag\' ya está en uso por \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Insertar marca de tiempo';

  @override
  String get chatAttachmentSendVoiceMessage => 'Enviar mensaje de voz';

  @override
  String get timestampPickerTitle => 'Insertar marca de tiempo';

  @override
  String get timestampPickerInsert => 'Insertar';

  @override
  String get timestampCopied => 'Marca de tiempo copiada';

  @override
  String get timestampPickerTimeLabel => 'Hora';

  @override
  String get timestampPickerDateLabel => 'FECHA';

  @override
  String get timestampPickerTimeSectionLabel => 'HORA';

  @override
  String get timestampPickerTimezoneLabel => 'ZONA HORARIA';

  @override
  String get timestampPickerFormatPreviewLabel => 'VISTA PREVIA DEL FORMATO';

  @override
  String get timestampPickerNlpPlaceholder =>
      'ej. mañana a las 3pm, en 2 horas, ahora';

  @override
  String get timestampPickerSearchTimezones => 'Buscar zonas horarias...';

  @override
  String get userProfileTimezoneSettingLabel => 'Zona horaria';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Se usa para mostrar tu hora local en tu perfil.';

  @override
  String get userProfileTimezoneNone => 'Ninguno';

  @override
  String get chatReactAs => 'Reaccionar como...';

  @override
  String get emojiCopy => 'Copiar emoji';

  @override
  String get emojiCopyLink => 'Copiar enlace';

  @override
  String get emojiMarkFrequentlyUsed => 'Marcar como frecuente';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Desmarcar como frecuente';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Marcar como frecuente para esta persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Desmarcar como frecuente para esta persona';

  @override
  String get personaSignatureEmojisLabel => 'Emojis de firma';

  @override
  String get personaSignatureEmojisDescription =>
      'Reaccionar con un emoji de firma siempre reaccionará como esta persona, independientemente de la persona activa.';

  @override
  String get personaAddSignatureEmoji => 'Agregar emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Este emoji ya está agregado como emoji de firma';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'El emoji de firma ya está en uso por la persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Eliminar emoji de firma';

  @override
  String get signalBarLabel => 'Barra de señales';

  @override
  String get signalBarShow => 'Mostrar barra de señales';

  @override
  String get signalBarHide => 'Ocultar barra de señales';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Nadie tiene esta señal activada';

  @override
  String get signalBarReset => 'Restablecer señal para todos';

  @override
  String signalBarTurnOff(String name) {
    return 'Desactivar $name';
  }

  @override
  String get signalBarDmTurnOn => 'Activar barra de señales';

  @override
  String get signalBarDmTurnOff => 'Desactivar barra de señales';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Usa $domain para la instancia predeterminada o la URL exacta de otra instancia.';
  }

  @override
  String get instanceResetToDefault =>
      'Restablecer a la instancia predeterminada';

  @override
  String get personaScopeTitle => 'La persona se aplica a';

  @override
  String get personaScopeGlobal => 'En todas partes';

  @override
  String get personaScopeGlobalDescription =>
      'Una persona para todos los canales.';

  @override
  String get personaScopeChannel => 'En cada canal';

  @override
  String get personaScopeChannelDescription =>
      'Cada canal conserva su propia persona. Los canales nuevos empiezan como tu cuenta.';

  @override
  String get personaActiveForChannel => 'Persona activa para este canal';

  @override
  String get personaPickerChannelOnly => 'Solo para este canal';

  @override
  String get personaProfilePrivate => 'El perfil de esta persona es privado.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'El archivo de imagen es demasiado grande. Por favor, elige un archivo inferior a $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Buscar KLIPY';

  @override
  String get appUpdateDownloadFailed => 'No se pudo descargar la actualización';

  @override
  String get appUpdateInstallFailed => 'No se pudo instalar la actualización';

  @override
  String get personaChangeMessageFailed =>
      'No se pudo cambiar la persona del mensaje';

  @override
  String get personaActiveCleared => 'Persona activa quitada';

  @override
  String get klipyPoweredBy => 'Con la tecnología de KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Par de etiquetas \'$pattern\' duplicado en esta persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Agregar par de etiquetas ($count/5)';
  }

  @override
  String get personaTagExampleText => 'texto';

  @override
  String get personaPreviewNameFallback => 'Usuario';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne se cerró inesperadamente. Compartir datos anónimos de fallas y errores nos ayuda a solucionar los problemas más rápido.';

  @override
  String get crashReportingSectionDescription =>
      'Ayuda a corregir errores en Tyne compartiendo datos de fallas y rendimiento. Está desactivado de manera predeterminada.';

  @override
  String get crashReportingDescription =>
      'Los informes se envían al sistema de seguimiento de errores propio de Tyne, incluso si iniciaste sesión en otro servidor. No incluyen nombres de servidores, identificadores ni el contenido de los mensajes.';

  @override
  String get instanceStatusSignalLink =>
      'Únete a nuestro chat de Signal para recibir novedades';

  @override
  String get instanceOutageBody => 'Intentando volver a conectar…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain está en mantenimiento. Tyne se volverá a conectar por sí solo cuando vuelva a estar disponible.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'No se pudo ejecutar /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'El script del comando tiene un problema.';

  @override
  String guildCommandOneLine(String name) {
    return 'Lo que escribas después de /$name debe caber en una línea.';
  }

  @override
  String get permissionCreateCommands => 'Crear comandos';

  @override
  String get permissionManageCommands => 'Administrar comandos';

  @override
  String get permissionUseExternalCommands => 'Usar comandos externos';

  @override
  String get permissionCreateCommandsDescription =>
      'Crear comandos para esta comunidad y editar o eliminar los tuyos.';

  @override
  String get permissionManageCommandsDescription =>
      'Editar o eliminar los comandos de cualquier persona en esta comunidad.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Usar comandos de otras comunidades.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Usar comandos de otras comunidades en este canal.';

  @override
  String get guildSettingsCategoryMessageTools => 'Herramientas de mensajes';

  @override
  String get guildSettingsCommands => 'Comandos';

  @override
  String get guildCommandsLoadFailed => 'No se pudieron cargar los comandos.';

  @override
  String get guildCommandsSubtitle =>
      'Mensajes que los miembros pueden publicar escribiendo /name.';

  @override
  String get guildCommandsSlots => 'Espacios para comandos';

  @override
  String get guildCommandsNew => 'Nuevo comando';

  @override
  String get guildCommandsSearch => 'Buscar comandos';

  @override
  String get guildCommandsEmptyTitle => 'No hay comandos';

  @override
  String get guildCommandsEmptyBody =>
      'Esta comunidad todavía no tiene comandos.';

  @override
  String get guildCommandsSaved => 'Comandos guardados';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'No se pudo guardar /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Editar /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return '¿Eliminar /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'No se puede deshacer. Los mensajes hechos con él siguen mostrando qué comando los hizo.';

  @override
  String get guildCommandDelete => 'Eliminar';

  @override
  String get guildCommandDeleteCommand => 'Eliminar comando';

  @override
  String get guildCommandSectionCommand => 'Comando';

  @override
  String get guildCommandName => 'Nombre';

  @override
  String get guildCommandNameInvalid =>
      'Usa minúsculas, números, - y _, hasta 32 caracteres.';

  @override
  String get guildCommandNameTaken =>
      'Otro comando o un comando integrado ya tiene este nombre.';

  @override
  String get guildCommandDescription => 'Descripción';

  @override
  String get guildCommandSectionInput => 'Entrada';

  @override
  String get guildCommandInputNone => 'Ninguno';

  @override
  String get guildCommandInputOptional => 'Opcional';

  @override
  String get guildCommandInputRequired => 'Obligatorio';

  @override
  String get guildCommandHint => 'Pista';

  @override
  String get guildCommandMessage => 'Mensaje';

  @override
  String get guildCommandInsert => 'Insertar:';

  @override
  String get guildCommandInsertPerson => 'Quien lo usa';

  @override
  String get guildCommandInsertInput => 'Lo que escriben';

  @override
  String get guildCommandPreview => 'Vista previa';

  @override
  String get guildCommandSampleInput => 'Texto de ejemplo';

  @override
  String guildCommandMadeWith(String name) {
    return 'Hecho con /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Vacía el cuadro de mensaje para usar /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Esto no publicaría nada, así que el comando fallaría.';

  @override
  String get guildCommandUseScriptEditor => 'Usar el editor de scripts';

  @override
  String get guildCommandUseBasicEditor => 'Usar el editor básico';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Ejecutar de nuevo';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'No hay ninguna etiqueta llamada $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'No hay ningún filtro llamado $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name nunca se cierra.';
  }

  @override
  String get guildCommandIssueTooLong => 'El script es demasiado largo.';

  @override
  String get guildCommandIssueTooLarge => 'El script genera demasiado texto.';

  @override
  String get guildCommandIssueTooSlow =>
      'El script tardó demasiado en ejecutarse.';

  @override
  String get guildCommandIssueInvalid => 'Esta parte no se puede leer.';

  @override
  String get guildCommandIssueFailed => 'Esta parte se detuvo con un error.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Línea $line, columna $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Referencia de scripts';

  @override
  String get guildCommandReferencePerson => 'Quien lo usa, como mención';

  @override
  String get guildCommandReferencePersonName => 'El nombre de quien lo usa';

  @override
  String get guildCommandReferenceTarget =>
      'La primera persona que mencionen, si hay alguna';

  @override
  String get guildCommandReferenceTargetName => 'El nombre de esa persona';

  @override
  String get guildCommandReferenceChannel => 'El canal, como mención';

  @override
  String get guildCommandReferenceCommunity => 'El nombre de esta comunidad';

  @override
  String get guildCommandExampleRandom => 'Elegir una opción al azar';

  @override
  String get guildCommandExampleDepends =>
      'Cambiar el mensaje según lo que hayan escrito';

  @override
  String get guildCommandExampleOneWord => 'Elegir una palabra al azar';

  @override
  String get guildCommandExampleWordForNumber =>
      'Elegir la palabra según un número';

  @override
  String get guildCommandExampleOrdinal =>
      'Escribir un número como 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Guía completa de scripts';

  @override
  String get guildCommandCounters => 'Contadores';

  @override
  String get guildCommandCounterAdd => 'Agregar contador';

  @override
  String get guildCommandCounterSeparately => 'Contar por separado para cada:';

  @override
  String get guildCommandCounterPersonMentioned => 'Persona mencionada';

  @override
  String get guildCommandCounterChannel => 'Canal';

  @override
  String get guildCommandCounterPersonas => 'Contar las personas por separado';

  @override
  String get guildCommandCounterRemove => 'Quitar contador';

  @override
  String get guildCommandCounterReset => 'Restablecer conteos';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return '¿Restablecer los conteos de $name? Esto no se puede deshacer.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Usa minúsculas, números y _, empieza con una letra y no uses un nombre que ya usen los scripts.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Úsalo en un script como $variable. Cada ejecución suma uno primero, así que la primera lee 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Avisar con cada mensaje';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Si está desactivado, una conversación activa avisa una sola vez y luego se actualiza en silencio hasta que la leas o la descartes.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Buscar en las personas de $name';
  }

  @override
  String get personaGallerySearchOwn => 'Buscar en tus personas';

  @override
  String get personaGallerySortBy => 'Ordenar por';

  @override
  String get personaGallerySortName => 'Nombre (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Más usadas';

  @override
  String get personaGallerySortRecentlyUsed => 'Usadas recientemente';

  @override
  String get personaGalleryViewGallery => 'Galería';

  @override
  String get personaGalleryViewList => 'Lista';

  @override
  String get personaGalleryViewAvatars => 'Avatares';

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
    return '$shown de $total personas';
  }

  @override
  String get personaGalleryNoMatch =>
      'Ninguna persona coincide con tu búsqueda.';

  @override
  String get personaGalleryLoadFailed => 'No se pudieron cargar las personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas públicas',
      one: '$count persona pública',
    );
    return 'Los demás ven $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Mostrar no listadas y privadas';

  @override
  String get personaGalleryManage => 'Administrar personas';

  @override
  String get personaGalleryNonePublic =>
      'Ninguna de tus personas es pública todavía. Los demás ven una persona aquí cuando cambias su visibilidad a Pública.';

  @override
  String get personaGalleryNoBio => 'Aún no hay biografía.';

  @override
  String personaGalleryCreated(String date) {
    return 'Creada el $date';
  }

  @override
  String get personaBulkSelect => 'Seleccionar';

  @override
  String get personaBulkSelectAll => 'Seleccionar todas';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count seleccionadas';
  }

  @override
  String get personaFilterAll => 'Todas';

  @override
  String get personaBulkMakePublic => 'Hacer públicas';

  @override
  String get personaBulkMakeUnlisted => 'Hacer no listadas';

  @override
  String get personaBulkMakePrivate => 'Hacer privadas';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'públicas $count personas',
      one: 'pública $count persona',
    );
    return '¿Hacer $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'privadas $count personas',
      one: 'privada $count persona',
    );
    return '¿Hacer $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return '¿Eliminar $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Los demás las verán en tu lista de personas y podrán abrir sus perfiles. Puedes cambiarlo cuando quieras.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Sus perfiles quedarán ocultos para los demás. Sus nombres y avatares seguirán apareciendo en sus mensajes y reacciones.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Más tarde puedes restaurar las personas eliminadas en Configuración › Personas, en «Personas eliminadas».';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas ahora son públicas',
      one: '$count persona ahora es pública',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas ahora no están listadas',
      one: '$count persona ahora no está listada',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas ahora son privadas',
      one: '$count persona ahora es privada',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminaron $count personas',
      one: 'Se eliminó $count persona',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'No se pudieron cambiar las personas. Inténtalo de nuevo.';

  @override
  String get personaFilterEmpty => 'No hay personas aquí.';

  @override
  String get personaGalleryChooseFeatured => 'Elegir personas para destacar';

  @override
  String get personaUndo => 'Deshacer';

  @override
  String get personaReactionsTitle => 'Tus reacciones';

  @override
  String get personaReactionsEveryoneElse => 'TODOS LOS DEMÁS';

  @override
  String get personaReactionsCurrent => 'ACTUAL';

  @override
  String get personaReactionsAccount => 'Cuenta';

  @override
  String get personaReactionsSomeoneElse => 'Reaccionar como alguien más...';

  @override
  String get personaReactionsDone => 'Listo';

  @override
  String get personaSettingsReactionsHeader => 'Reacciones';

  @override
  String get personaSettingsMultiReactions =>
      'Reaccionar como varias personas a la vez';

  @override
  String get personaDuplicateButton => 'Duplicar persona';

  @override
  String personaCopyOf(String name) {
    return 'Copia de $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Tus señales en todas partes · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Activar en todas partes ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Activar $label en todas partes';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Desactivar todas';

  @override
  String get signalsEverywhereRestore => 'Restaurar…';

  @override
  String get signalsEverywhereNone =>
      'No tienes ninguna señal activada en ningún lado.';

  @override
  String get signalsRestoreTitle => '¿Restaurar tus señales?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Recupera lo que tenías activado antes de activar $label en todas partes ($time). Lo que tienes activado ahí ahora se desactivará.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Recupera lo que tenías activado antes de desactivar todo ($time). Lo que tienes activado ahí ahora se desactivará.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Recupera lo que tenías activado antes de tu última restauración ($time). Lo que tienes activado ahí ahora se desactivará.';
  }

  @override
  String get signalsRestoreNow => 'Ahora';

  @override
  String get signalsRestoreAfter => 'Después';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Se omitieron porque ya no puedes escribir ahí: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Restaurar';

  @override
  String get signalsRestoreUnavailable =>
      'No se pudo cargar lo que cambiaría “Restaurar”. Inténtalo de nuevo.';

  @override
  String get signalsRestoreNothing => 'No hay nada que restaurar.';

  @override
  String get signalsProfileMenu => 'Señales';

  @override
  String get signalsEverywhereTurnOffChat => 'Desactivar señales';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Recupera lo que tenías activado antes de tu último cambio en todas partes ($time). Lo que tienes activado ahí ahora se desactivará.';
  }

  @override
  String get personaCopyBadge => 'Nueva persona';

  @override
  String get deletedPersonasTitle => 'Personas eliminadas';

  @override
  String get deletedPersonasDescription =>
      'Las personas eliminadas siguen apareciendo en sus mensajes anteriores, pero nadie puede elegirlas y no cuentan para tu límite. Al restaurar una, vuelve la misma persona, con su historial.';

  @override
  String get deletedPersonasShow => 'Mostrar personas eliminadas';

  @override
  String get deletedPersonasLoadFailed =>
      'No se pudieron cargar las personas eliminadas.';

  @override
  String get deletedPersonasEmpty => 'No hay personas eliminadas.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Eliminada el $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usada $count veces',
      one: 'Usada una vez',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Restaurar';

  @override
  String personaRestored(String name) {
    return '$name volvió.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Volvió sin $items: ahora los tiene otra persona.';
  }

  @override
  String get personaRestoreFailed => 'No se pudo restaurar la persona.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Restaurar $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Los stickers conservan su propio tamaño, hasta 2048 píxeles por lado, y deben ocupar menos de $maxSize. Las imágenes estáticas más grandes se reducen y comprimen automáticamente. Los stickers animados y los archivos SVG ya deben cumplir el límite.';
  }

  @override
  String get importedUserTag => 'Importado';

  @override
  String get importedUserTooltip =>
      'Marcador para alguien que no está en Tyne: estos mensajes se importaron de Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name no está en Tyne: esta conversación se importó de Discord y los mensajes nuevos no le llegarán.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Ordenar y agrupar';

  @override
  String get guildEmojiSortName => 'Nombre (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Agregados recientemente';

  @override
  String get guildEmojiGroupSplit => 'No animados y animados por separado';

  @override
  String get guildEmojiGroupTogether => 'Todos en una lista';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojis ($count)';
  }

  @override
  String get forwardAs => 'Reenviar como';

  @override
  String forwardAsName(String name) {
    return 'Reenviar como $name';
  }

  @override
  String get personaGroupNew => 'Nuevo grupo';

  @override
  String get personaGroupNameLabel => 'Nombre del grupo';

  @override
  String get personaGroupCreate => 'Crear grupo';

  @override
  String get personaGroupRename => 'Cambiar nombre del grupo';

  @override
  String get personaGroupDelete => 'Eliminar grupo';

  @override
  String personaGroupDeleteConfirm(String name) {
    return '¿Eliminar el grupo “$name”? Las personas que contiene se conservan.';
  }

  @override
  String get personaGroupNone => 'Sin grupo';

  @override
  String get personaGroups => 'Grupos';

  @override
  String get personaGroupAddTo => 'Agregar al grupo';

  @override
  String get personaGroupNewEllipsis => 'Nuevo grupo…';

  @override
  String get personaGroupSelectMembers =>
      'Seleccionar las personas que contiene';

  @override
  String get personaGroupsDone => 'Listo';

  @override
  String personaGroupOptions(String name) {
    return 'Opciones de $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Quitar de “$name”';
  }

  @override
  String get personaGroupFailed =>
      'No se pudieron cambiar los grupos. Inténtalo de nuevo.';

  @override
  String get personaMentionableByLabel => 'Quién puede mencionar';

  @override
  String get personaMentionableByEveryone => 'Todos';

  @override
  String get personaMentionableBySelf => 'Solo tú';

  @override
  String get personaMentionableByNobody => 'Nadie';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Cualquiera puede encontrar esta persona al escribir @ o al buscar.';

  @override
  String get personaMentionableBySelfDescription =>
      'Solo tu cuenta la encuentra al escribir @ o al buscar.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Excluida de las sugerencias de @ y de los filtros de búsqueda, también de los tuyos. Puede seguir hablando y su perfil sigue la visibilidad.';

  @override
  String get personaMentionableByFollows =>
      'Sigue la visibilidad hasta que elijas.';

  @override
  String get personaMentionableByFollowVisibility => 'Seguir la visibilidad';

  @override
  String get personaBulkMentions => 'Menciones';

  @override
  String get personaBulkMentionsEveryone => 'Permitir menciones de todos';

  @override
  String get personaBulkMentionsSelf => 'Permitir menciones solo de ti';

  @override
  String get personaBulkMentionsNobody => 'No permitir menciones de nadie';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Ahora todos pueden mencionar $_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Ahora solo tú puedes mencionar $_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Ahora nadie puede mencionar $_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Las menciones de $_temp0 ahora siguen la visibilidad';
  }

  @override
  String get personaNotMentionable =>
      'Nadie ve esta persona en las sugerencias de menciones';

  @override
  String get bookmarkRemoveConfirmDescription =>
      '¿Quitar este mensaje de guardados?';

  @override
  String get chatAudioViewCover => 'Ver portada';

  @override
  String get mediaViewerShowControls => 'Mostrar controles';

  @override
  String get mediaViewerHideControls => 'Ocultar controles';

  @override
  String get personaBlockButton => 'Bloquear';

  @override
  String get personaUnblockButton => 'Desbloquear';

  @override
  String get personaBlockConfirmTitle => 'Bloquear persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return '¿Bloquear a $personaName? Sus mensajes se contraerán, como los de un usuario bloqueado. Las demás personas de $ownerName no se verán afectadas.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Desbloquear persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return '¿Desbloquear a $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'No se pudo bloquear la persona. Inténtalo de nuevo.';

  @override
  String get personaUnblockFailed =>
      'No se pudo desbloquear la persona. Inténtalo de nuevo.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Agregar un espacio después de los emojis';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Desactívalo para poner los emojis pegados entre sí, para imágenes formadas por varios emojis.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword =>
      'espacio después de emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Política de privacidad de la app Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'No tienes conexión. Tyne se volverá a conectar cuando vuelvas a estar en línea.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'El contenido 18+ está desactivado en iPhone y iPad. Para ver aquí comunidades y canales marcados como 18+, abre Tyne en la web o en el escritorio, ve a “Privacidad” en tu configuración y activa “Permitir contenido 18+ en iPhone y iPad”.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Para elegir “Mostrar” aquí, abre Tyne en la web o en el escritorio, ve a “Privacidad” en tu configuración y activa “Permitir contenido 18+ en iPhone y iPad”.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Parece que estás usando $processor. Sumar encima el procesamiento de Tyne puede causar bombeo o distorsión. La entrada directa envía tu audio sin modificar.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Entrega en segundo plano restringida. Permite que Tyne se ejecute en segundo plano para que las notificaciones lleguen a tiempo';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Los reportes incluyen registros de fallos, errores, datos de rendimiento, tiempos de las solicitudes de red y las pantallas y toques que llevaron a un problema, vinculados a un ID aleatorio de esta instalación. Nunca incluyen el contenido de los mensajes y solo se envían al sistema de seguimiento de errores propio de Tyne. Puedes desactivar esto en cualquier momento.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Esta instancia está desactualizada para esta app. Pídele a quien administra $domain que la actualice.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain usa una versión del servidor más reciente de la que admite esta app. Actualiza la app y vuelve a intentarlo.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain no usa una conexión segura (https). Tyne solo se conecta por http a instancias de tu red local.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Abre Tyne e inicia sesión primero.';

  @override
  String get assistantNotFoundTyne => 'Tyne no pudo encontrar eso.';

  @override
  String get assistantFailedTyne => 'Tyne no pudo completar la acción.';

  @override
  String get assistantOkOpenedTyne => 'Abriendo Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne te pide el PIN después de estar en segundo plano durante el tiempo que elijas. El bloqueo de la app se aplica a todas las cuentas de este dispositivo.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne se abrirá sin pedirte el PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Desbloquear Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Desbloquear Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Solicitar un PIN para abrir Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Activado. Se bloquea en cuanto sales de Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Solicitar un PIN o $method para abrir Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Todavía no puedes unirte a este escenario desde esta conexión. Reinicia Tyne y vuelve a intentarlo.';

  @override
  String messageA11yAccount(String name) {
    return 'Cuenta: $name';
  }

  @override
  String get personaRemoveTagPair => 'Quitar par de etiquetas';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne guarda cada favorito como un archivo en este teléfono y actualiza las copias cuando agregas o quitas favoritos. Si el archivo original de un favorito ya no está disponible, puedes restaurarlo desde esta copia.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne guarda cada favorito como un archivo en la carpeta que elijas y la actualiza cuando agregas o quitas favoritos. Si el archivo original de un favorito ya no está disponible, puedes restaurarlo desde esta copia.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Este archivo comprimido se creó con una versión más reciente de Tyne. Actualiza la aplicación e inténtalo de nuevo.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'No se puede leer ese archivo. Elige un archivo comprimido de favoritos de Tyne (.zip) o una lista de enlaces (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne no pudo guardar las copias en este teléfono. Inténtalo de nuevo.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne no encuentra la carpeta. Vuelve a conectar la unidad o elige otra carpeta.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne no tiene permiso para escribir en esta carpeta. Elige otra carpeta o cambia sus permisos.';

  @override
  String get backupCodesGenerateNew => 'Generar códigos nuevos';

  @override
  String get backupCodesGenerateNewDescription =>
      'Obtén un nuevo conjunto de códigos de respaldo para recuperar tu cuenta. Tus códigos anteriores dejarán de funcionar.';

  @override
  String get backupCodesRegenerateTitle => 'Regenerar códigos de respaldo';

  @override
  String get backupCodesRegenerateDescription =>
      'Esto invalidará tus códigos de respaldo existentes y generará otros nuevos.';

  @override
  String get discardChangesTitle => '¿Descartar los cambios sin guardar?';

  @override
  String get discardChangesDescription =>
      'Tus cambios no se guardaron. Una vez descartados, no se pueden recuperar.';

  @override
  String get discardChangesKeepEditing => 'Seguir editando';

  @override
  String get discardChangesConfirm => 'Descartar cambios';

  @override
  String personaDraftRestored(String time) {
    return 'Se recuperaron los cambios sin guardar ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Se recuperaron los cambios sin guardar ($time), sin las imágenes nuevas.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Mantén varias cuentas con la sesión iniciada al mismo tiempo, en Tyne y en otras instancias, con una barra de cuentas, un selector de cuentas y una sola bandeja de entrada para todas.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne se está volviendo a conectar. Inténtalo de nuevo cuando vuelvas a estar en línea.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'La conexión se cortó por un momento. Tyne te está volviendo a conectar.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne no respondió a tiempo a la solicitud para unirte.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne no pudo conectarse al servidor de voz.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Es posible que el canal esté lleno o que necesite una versión más reciente de Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne está ocupado y no pudo preparar $filename. Vuelve a intentarlo en un momento.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'No se pudo enviar $filename. Tyne elimina de las fotos y los videos los datos ocultos, como la ubicación, y no pudo hacerlo con este archivo. Intenta guardar una copia nueva como PNG o JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'No se pudo enviar $filename. Tyne elimina de las fotos y los videos los datos ocultos, como la ubicación, y no pudo hacerlo con este archivo. Intenta convertirlo a otro formato.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Conservar los emojis y avatares sin usar durante';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Incluye los íconos de comunidades.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 año';

  @override
  String get voiceMinimizeOwnPicture => 'Minimizar mi imagen';

  @override
  String get voiceShowOwnPicture => 'Mostrar mi imagen';
}
