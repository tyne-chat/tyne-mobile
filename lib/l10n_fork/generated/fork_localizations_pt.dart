// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class ForkLocalizationsPt extends ForkLocalizations {
  ForkLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Mudar persona';

  @override
  String get chatAttachmentPanelVoice => 'Voz';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Botão do seletor rápido';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Substitui o botão de mensagem de voz na caixa de mensagem por um botão do seletor rápido, para navegares mais depressa';

  @override
  String get userSettingsCheckForUpdates => 'Procurar atualizações';

  @override
  String get userSettingsCheckingForUpdates => 'A procurar atualizações…';

  @override
  String get userSettingsAppUpToDate => 'O Tyne está atualizado';

  @override
  String get userSettingsUpdateAvailableTitle => 'Atualização disponível';

  @override
  String get userSettingsUpdateDownloadAction => 'Transferir e instalar';

  @override
  String get userSettingsUpdateInstallAction => 'Instalar atualização';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'A transferir atualização ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Falha ao procurar ou transferir a atualização.';

  @override
  String get personaSelectTitle => 'Selecionar persona';

  @override
  String get personaSettingsHeader => 'Definições de personas';

  @override
  String get personaManageAction => 'Gerir';

  @override
  String get personaSearchPlaceholder =>
      'Pesquisar personas, tags, pronomes...';

  @override
  String get personaModeManual => 'Manual';

  @override
  String get personaModeLast => 'Última utilizada';

  @override
  String get personaModeManualDescription =>
      'Envia sempre como a persona selecionada até ser alterada.';

  @override
  String get personaModeLastDescription =>
      'Muda automaticamente para a persona utilizada na tua última mensagem.';

  @override
  String get personaRecentHeader => 'PERSONAS RECENTES';

  @override
  String personaAllHeader(int count) {
    return 'TODAS AS PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'RESULTADOS DA PESQUISA ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Conta principal (Padrão)';

  @override
  String get personaEmptyState =>
      'Nenhuma persona configurada ainda. Cria uma em Gerir personas.';

  @override
  String get personaEmptySearch => 'Nenhuma persona correspondente encontrada.';

  @override
  String get personaEditTitle => 'Editar persona';

  @override
  String get personaCreateTitle => 'Criar persona';

  @override
  String get personaDisplayNameLabel => 'Nome de exibição';

  @override
  String get personaPronounsLabel => 'Pronomes';

  @override
  String get personaPronounsHint => 'ex.: ela/ele';

  @override
  String get personaAliasesLabel => 'Alcunhas';

  @override
  String get personaAliasLabel => 'Alcunha';

  @override
  String get personaAliasesHelp => 'Outros nomes para encontrar esta persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Adicionar alcunha ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Remover alcunha';

  @override
  String get personaBioHint => 'Conta aos outros algo sobre esta persona...';

  @override
  String get personaUpdatedToast => 'Persona atualizada';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Falha ao atualizar a persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Nome da persona';

  @override
  String personaSendingAsTag(String name) {
    return 'A enviar como $name (correspondência por tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'A enviar como $name (fixada)';
  }

  @override
  String personaSendingAs(String name) {
    return 'A enviar como $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'A publicar como $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'A enviar como @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Não enviada: as tuas personas ainda não foram carregadas.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Não enviada: as tuas personas ainda não foram carregadas. Enviar antes como @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Enviar mesmo assim';

  @override
  String get personaMainAccount => 'Conta principal';

  @override
  String get personaEditPersona => 'Editar persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configura o teu modo de persona ativa e a tua tag de exibição personalizada, e gere cada uma das tuas personas.';

  @override
  String get personaDisplayTagSection => 'Tag de exibição';

  @override
  String get personaDisplayTagDescription =>
      'A tag de exibição aparecerá ao lado do nome de todas as personas nas mensagens. Se nenhuma tag de exibição for definida, a foto de perfil da tua conta será exibida.';

  @override
  String get personaDisplayTagLabel => 'Texto da tag de exibição';

  @override
  String get personaDisplayTagHint => 'ex.: SYS';

  @override
  String get personaDisplayTagIconLabel => 'Ícone da tag de exibição';

  @override
  String get personaUploadTagIcon => 'Carregar ícone';

  @override
  String get personaChangeTagIcon => 'Alterar ícone';

  @override
  String get personaRemoveTagIcon => 'Remover ícone';

  @override
  String get personaChatPreviewTitle => 'Pré-visualização do chat';

  @override
  String get personaChatPreviewSampleMessage =>
      'Olá! Esta é uma pré-visualização de como as mensagens aparecem com a tua tag de exibição e persona ativa.';

  @override
  String get personaListTitle => 'Personas configuradas';

  @override
  String get personaAddButton => 'Adicionar persona';

  @override
  String get personaActiveBadge => 'Ativa';

  @override
  String get personaMakeActive => 'Tornar ativa';

  @override
  String get personaDeleteTitle => 'Eliminar persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Tens a certeza de que desejas eliminar \"$name\"? Podes restaurar personas eliminadas mais tarde em Definições › Personas, em Personas eliminadas.';
  }

  @override
  String get personaDeleteConfirm => 'Eliminar';

  @override
  String get personaDeletedToast => 'Persona eliminada';

  @override
  String get personaCreatedToast => 'Persona criada';

  @override
  String personaCreateFailedToast(String error) {
    return 'Falha ao criar a persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Alterar avatar';

  @override
  String get personaRemoveAvatar => 'Remover avatar';

  @override
  String get personaUploadAvatar => 'Carregar avatar';

  @override
  String get personaTagsLabel => 'Tags de persona';

  @override
  String get personaAutoTagDisabledLabel =>
      'Não reconhecer as tags desta persona';

  @override
  String get personaAutoTagDisabledDescription =>
      'Escrever uma destas tags não muda para esta persona. A tag é enviada tal como foi escrita.';

  @override
  String get personaTagPrefixLabel => 'Prefixo';

  @override
  String get personaTagSuffixLabel => 'Sufixo';

  @override
  String get personaVisibilityLabel => 'Visibilidade';

  @override
  String get personaVisibilityUnlisted => 'Não listada';

  @override
  String get personaVisibilityPublic => 'Pública';

  @override
  String get personaVisibilityPrivate => 'Privada';

  @override
  String get personaNameRequired =>
      'Introduz um nome de exibição para a persona';

  @override
  String get personaNameTooLong =>
      'O nome de exibição da persona deve ter 100 carateres ou menos';

  @override
  String get personaTagPrefixTooLong =>
      'O prefixo da tag da persona deve ter 32 carateres ou menos';

  @override
  String get personaTagSuffixTooLong =>
      'O sufixo da tag da persona deve ter 32 carateres ou menos';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'A tag \'$tag\' já está a ser usada por \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Inserir carimbo de data/hora';

  @override
  String get chatAttachmentSendVoiceMessage => 'Enviar mensagem de voz';

  @override
  String get timestampPickerTitle => 'Inserir carimbo de data/hora';

  @override
  String get timestampPickerInsert => 'Inserir';

  @override
  String get timestampCopied => 'Carimbo de data/hora copiado';

  @override
  String get timestampPickerTimeLabel => 'Hora';

  @override
  String get timestampPickerDateLabel => 'DATA';

  @override
  String get timestampPickerTimeSectionLabel => 'HORA';

  @override
  String get timestampPickerTimezoneLabel => 'FUSO HORÁRIO';

  @override
  String get timestampPickerFormatPreviewLabel => 'PRÉ-VISUALIZAÇÃO DO FORMATO';

  @override
  String get timestampPickerNlpPlaceholder =>
      'ex.: tomorrow at 3pm, in 2 hours, now';

  @override
  String get timestampPickerSearchTimezones => 'Pesquisar fusos horários...';

  @override
  String get userProfileTimezoneSettingLabel => 'Fuso horário';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Usado para mostrar a tua hora local no teu perfil.';

  @override
  String get userProfileTimezoneNone => 'Nenhum';

  @override
  String get chatReactAs => 'Reagir como...';

  @override
  String get emojiCopy => 'Copiar emoji';

  @override
  String get emojiCopyLink => 'Copiar link';

  @override
  String get emojiMarkFrequentlyUsed => 'Marcar como utilizado com frequência';

  @override
  String get emojiUnmarkFrequentlyUsed =>
      'Desmarcar como utilizado com frequência';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Marcar como utilizado com frequência por esta persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Desmarcar como utilizado com frequência por esta persona';

  @override
  String get personaSignatureEmojisLabel => 'Emojis de assinatura';

  @override
  String get personaSignatureEmojisDescription =>
      'Reagir com um emoji de assinatura sempre reagirá como esta persona, independentemente da persona ativa.';

  @override
  String get personaAddSignatureEmoji => 'Adicionar emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Este emoji já foi adicionado como emoji de assinatura';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'O emoji de assinatura já está em uso pela persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Remover emoji de assinatura';

  @override
  String get signalBarLabel => 'Barra de sinais';

  @override
  String get signalBarShow => 'Mostrar barra de sinais';

  @override
  String get signalBarHide => 'Ocultar barra de sinais';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Ninguém está com este sinal ligado';

  @override
  String get signalBarReset => 'Repor o sinal para todos';

  @override
  String signalBarTurnOff(String name) {
    return 'Desligar $name';
  }

  @override
  String get signalBarDmTurnOn => 'Ligar barra de sinais';

  @override
  String get signalBarDmTurnOff => 'Desligar barra de sinais';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Usa $domain para a instância predefinida ou o URL exato de outra instância.';
  }

  @override
  String get instanceResetToDefault => 'Repor a instância predefinida';

  @override
  String get personaScopeTitle => 'A persona aplica-se a';

  @override
  String get personaScopeGlobal => 'Em todo o lado';

  @override
  String get personaScopeGlobalDescription =>
      'Uma persona para todos os canais.';

  @override
  String get personaScopeChannel => 'Em cada canal';

  @override
  String get personaScopeChannelDescription =>
      'Cada canal mantém a sua própria persona. Os canais novos começam como a tua conta.';

  @override
  String get personaActiveForChannel => 'Persona ativa para este canal';

  @override
  String get personaPickerChannelOnly => 'Apenas para este canal';

  @override
  String get personaProfilePrivate => 'O perfil desta persona é privado.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'O ficheiro de imagem é demasiado grande. Escolhe um ficheiro com menos de $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Pesquisar KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Falha ao transferir a atualização';

  @override
  String get appUpdateInstallFailed => 'Falha ao instalar a atualização';

  @override
  String get personaChangeMessageFailed =>
      'Falha ao alterar a persona da mensagem';

  @override
  String get personaActiveCleared => 'Persona ativa removida';

  @override
  String get klipyPoweredBy => 'Com tecnologia KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Par de tags \'$pattern\' duplicado nesta persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Adicionar par de tags ($count/5)';
  }

  @override
  String get personaTagExampleText => 'texto';

  @override
  String get personaPreviewNameFallback => 'Utilizador';

  @override
  String get crashReportingConsentSubtitle =>
      'O Tyne fechou inesperadamente. Partilhar dados anónimos de falhas e erros ajuda-nos a resolver problemas mais depressa.';

  @override
  String get crashReportingSectionDescription =>
      'Ajuda a corrigir erros no Tyne ao partilhar dados de falhas e de desempenho. Está desativado por predefinição.';

  @override
  String get crashReportingDescription =>
      'Os relatórios são enviados para o sistema de registo de erros do próprio Tyne, mesmo quando tens sessão iniciada noutra instância. Não incluem nomes de instâncias, IDs nem o conteúdo das mensagens.';

  @override
  String get instanceStatusSignalLink =>
      'Junta-te ao nosso chat do Signal para receberes novidades';

  @override
  String get instanceOutageBody => 'A tentar voltar a ligar…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain está em manutenção. O Tyne volta a ligar-se sozinho assim que estiver de volta.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Não foi possível executar /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'O script do comando tem um problema.';

  @override
  String guildCommandOneLine(String name) {
    return 'O que escreveres depois de /$name tem de caber numa linha.';
  }

  @override
  String get permissionCreateCommands => 'Criar comandos';

  @override
  String get permissionManageCommands => 'Gerir comandos';

  @override
  String get permissionUseExternalCommands => 'Usar comandos externos';

  @override
  String get permissionCreateCommandsDescription =>
      'Criar comandos para esta comunidade e editar ou eliminar os próprios.';

  @override
  String get permissionManageCommandsDescription =>
      'Editar ou eliminar os comandos de qualquer pessoa nesta comunidade.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Usar comandos de outras comunidades.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Usar comandos de outras comunidades neste canal.';

  @override
  String get guildSettingsCategoryMessageTools => 'Ferramentas de mensagem';

  @override
  String get guildSettingsCommands => 'Comandos';

  @override
  String get guildCommandsLoadFailed =>
      'Não foi possível carregar os comandos.';

  @override
  String get guildCommandsSubtitle =>
      'Mensagens que os membros podem publicar ao escrever /name.';

  @override
  String get guildCommandsSlots => 'Espaços para comandos';

  @override
  String get guildCommandsNew => 'Novo comando';

  @override
  String get guildCommandsSearch => 'Pesquisar comandos';

  @override
  String get guildCommandsEmptyTitle => 'Nenhum comando';

  @override
  String get guildCommandsEmptyBody =>
      'Esta comunidade ainda não tem comandos.';

  @override
  String get guildCommandsSaved => 'Comandos guardados';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Não foi possível guardar /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Editar /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Eliminar /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Isto não pode ser anulado. As mensagens feitas com ele continuam a mostrar que comando as fez.';

  @override
  String get guildCommandDelete => 'Eliminar';

  @override
  String get guildCommandDeleteCommand => 'Eliminar comando';

  @override
  String get guildCommandSectionCommand => 'Comando';

  @override
  String get guildCommandName => 'Nome';

  @override
  String get guildCommandNameInvalid =>
      'Usa letras minúsculas, números, - e _, até 32 carateres.';

  @override
  String get guildCommandNameTaken =>
      'Outro comando ou um comando integrado já tem este nome.';

  @override
  String get guildCommandDescription => 'Descrição';

  @override
  String get guildCommandSectionInput => 'Entrada';

  @override
  String get guildCommandInputNone => 'Nenhum';

  @override
  String get guildCommandInputOptional => 'Opcional';

  @override
  String get guildCommandInputRequired => 'Obrigatório';

  @override
  String get guildCommandHint => 'Sugestão';

  @override
  String get guildCommandMessage => 'Mensagem';

  @override
  String get guildCommandInsert => 'Inserir:';

  @override
  String get guildCommandInsertPerson => 'Quem usa';

  @override
  String get guildCommandInsertInput => 'O que escrevem';

  @override
  String get guildCommandPreview => 'Pré-visualização';

  @override
  String get guildCommandSampleInput => 'Texto de exemplo';

  @override
  String guildCommandMadeWith(String name) {
    return 'Feito com /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Esvazia a caixa de mensagem para usar /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Isto não publicaria nada, por isso o comando falharia.';

  @override
  String get guildCommandUseScriptEditor => 'Usar o editor de scripts';

  @override
  String get guildCommandUseBasicEditor => 'Usar o editor básico';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Executar novamente';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Não existe nenhuma tag chamada $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Não existe nenhum filtro chamado $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name nunca é fechado.';
  }

  @override
  String get guildCommandIssueTooLong => 'O script é demasiado longo.';

  @override
  String get guildCommandIssueTooLarge => 'O script gera demasiado texto.';

  @override
  String get guildCommandIssueTooSlow =>
      'O script demorou demasiado tempo a ser executado.';

  @override
  String get guildCommandIssueInvalid => 'Não é possível ler esta parte.';

  @override
  String get guildCommandIssueFailed => 'Esta parte parou com um erro.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Linha $line, coluna $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Referência de scripts';

  @override
  String get guildCommandReferencePerson => 'Quem usa, como menção';

  @override
  String get guildCommandReferencePersonName => 'O nome de quem usa';

  @override
  String get guildCommandReferenceTarget =>
      'A primeira pessoa mencionada, se houver';

  @override
  String get guildCommandReferenceTargetName => 'O nome dessa pessoa';

  @override
  String get guildCommandReferenceChannel => 'O canal, como menção';

  @override
  String get guildCommandReferenceCommunity => 'O nome desta comunidade';

  @override
  String get guildCommandExampleRandom => 'Escolher uma opção ao acaso';

  @override
  String get guildCommandExampleDepends =>
      'Mudar a mensagem conforme o que escreveram';

  @override
  String get guildCommandExampleOneWord => 'Escolher uma palavra ao acaso';

  @override
  String get guildCommandExampleWordForNumber =>
      'Escolher a palavra de acordo com um número';

  @override
  String get guildCommandExampleOrdinal =>
      'Escrever um número como 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Guia completo de scripts';

  @override
  String get guildCommandCounters => 'Contadores';

  @override
  String get guildCommandCounterAdd => 'Adicionar contador';

  @override
  String get guildCommandCounterSeparately => 'Contar separadamente para cada:';

  @override
  String get guildCommandCounterPersonMentioned => 'Pessoa mencionada';

  @override
  String get guildCommandCounterChannel => 'Canal';

  @override
  String get guildCommandCounterPersonas => 'Contar personas separadamente';

  @override
  String get guildCommandCounterRemove => 'Remover contador';

  @override
  String get guildCommandCounterReset => 'Repor contagens';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Repor as contagens de $name? Isto não pode ser anulado.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Usa letras minúsculas, números e _, a começar por uma letra, e não um nome que os scripts já usem.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Usa-o num script como $variable. Cada execução soma um primeiro, por isso a primeira dá 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Alertar a cada mensagem';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Quando está desativado, uma conversa movimentada alerta apenas uma vez e depois atualiza-se em silêncio até a leres ou dispensares.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Pesquisar nas personas de $name';
  }

  @override
  String get personaGallerySearchOwn => 'Pesquisar nas tuas personas';

  @override
  String get personaGallerySortBy => 'Ordenar por';

  @override
  String get personaGallerySortName => 'Nome (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Mais usadas';

  @override
  String get personaGallerySortRecentlyUsed => 'Usadas recentemente';

  @override
  String get personaGalleryViewGallery => 'Galeria';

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
      'Nenhuma persona corresponde à tua pesquisa.';

  @override
  String get personaGalleryLoadFailed =>
      'Não foi possível carregar as personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas públicas',
      one: '$count persona pública',
    );
    return 'Os outros veem $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Mostrar não listadas e privadas';

  @override
  String get personaGalleryManage => 'Gerir personas';

  @override
  String get personaGalleryNonePublic =>
      'Nenhuma das tuas personas é pública ainda. Os outros veem uma persona aqui quando definires a visibilidade dela como Pública.';

  @override
  String get personaGalleryNoBio => 'Ainda sem biografia.';

  @override
  String personaGalleryCreated(String date) {
    return 'Criada em $date';
  }

  @override
  String get personaBulkSelect => 'Selecionar';

  @override
  String get personaBulkSelectAll => 'Selecionar todas';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count selecionadas';
  }

  @override
  String get personaFilterAll => 'Todas';

  @override
  String get personaBulkMakePublic => 'Tornar públicas';

  @override
  String get personaBulkMakeUnlisted => 'Tornar não listadas';

  @override
  String get personaBulkMakePrivate => 'Tornar privadas';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tornar $count personas públicas?',
      one: 'Tornar $count persona pública?',
    );
    return '$_temp0';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tornar $count personas privadas?',
      one: 'Tornar $count persona privada?',
    );
    return '$_temp0';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminar $count personas?',
      one: 'Eliminar $count persona?',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Os outros vão vê-las na tua lista de personas e podem abrir os perfis delas. Podes voltar atrás a qualquer momento.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Os perfis delas ficam ocultos para os outros. Os nomes e avatares continuam a aparecer nas mensagens e reações delas.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Podes restaurar personas eliminadas mais tarde em Definições › Personas, em Personas eliminadas.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas são agora públicas',
      one: '$count persona é agora pública',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas são agora não listadas',
      one: '$count persona é agora não listada',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas são agora privadas',
      one: '$count persona é agora privada',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas eliminadas',
      one: '$count persona eliminada',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Não foi possível alterar as personas. Tenta novamente.';

  @override
  String get personaFilterEmpty => 'Não há personas aqui.';

  @override
  String get personaGalleryChooseFeatured => 'Escolher personas a destacar';

  @override
  String get personaUndo => 'Anular';

  @override
  String get personaReactionsTitle => 'As tuas reações';

  @override
  String get personaReactionsEveryoneElse => 'TODOS OS OUTROS';

  @override
  String get personaReactionsCurrent => 'ATUAL';

  @override
  String get personaReactionsAccount => 'Conta';

  @override
  String get personaReactionsSomeoneElse => 'Reagir como outra pessoa...';

  @override
  String get personaReactionsDone => 'Concluído';

  @override
  String get personaSettingsReactionsHeader => 'Reações';

  @override
  String get personaSettingsMultiReactions =>
      'Reagir como várias personas ao mesmo tempo';

  @override
  String get personaDuplicateButton => 'Duplicar persona';

  @override
  String personaCopyOf(String name) {
    return 'Cópia de $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversas',
      many: '$count conversas',
      one: '$count conversa',
    );
    return 'Os teus sinais em todo o lado · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversas',
      many: '$count conversas',
      one: '$count conversa',
    );
    return 'Definir em todo o lado ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Definir $label em todo o lado';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Desligar todos';

  @override
  String get signalsEverywhereRestore => 'Restaurar…';

  @override
  String get signalsEverywhereNone =>
      'Nenhum dos teus sinais está ligado em lado nenhum.';

  @override
  String get signalsRestoreTitle => 'Restaurar os teus sinais?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Repõe o que tinhas ligado antes de definires $label em todo o lado ($time). O que tens ligado lá agora será desligado.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Repõe o que tinhas ligado antes de desligares tudo ($time). O que tens ligado lá agora será desligado.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Repõe o que tinhas ligado antes do teu último restauro ($time). O que tens ligado lá agora será desligado.';
  }

  @override
  String get signalsRestoreNow => 'Agora';

  @override
  String get signalsRestoreAfter => 'Depois';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Ficam de fora porque já não podes publicar nelas: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Restaurar';

  @override
  String get signalsRestoreUnavailable =>
      'Não foi possível carregar o que «Restaurar» mudaria. Tenta novamente.';

  @override
  String get signalsRestoreNothing => 'Não há nada para restaurar.';

  @override
  String get signalsProfileMenu => 'Sinais';

  @override
  String get signalsEverywhereTurnOffChat => 'Desligar sinais';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Repõe o que tinhas ligado antes da tua última alteração em todo o lado ($time). O que tens ligado lá agora será desligado.';
  }

  @override
  String get personaCopyBadge => 'Nova persona';

  @override
  String get deletedPersonasTitle => 'Personas eliminadas';

  @override
  String get deletedPersonasDescription =>
      'As personas eliminadas continuam a aparecer nas mensagens antigas, mas ninguém as pode escolher e não contam para o teu limite. Restaurar uma traz de volta a mesma persona, com o respetivo histórico.';

  @override
  String get deletedPersonasShow => 'Mostrar personas eliminadas';

  @override
  String get deletedPersonasLoadFailed =>
      'Não foi possível carregar as personas eliminadas.';

  @override
  String get deletedPersonasEmpty => 'Nenhuma persona eliminada.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Eliminada em $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usada $count vezes',
      many: 'Usada $count vezes',
      one: 'Usada uma vez',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Restaurar';

  @override
  String personaRestored(String name) {
    return '$name está de volta.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Voltou sem $items: agora pertencem a outra persona.';
  }

  @override
  String get personaRestoreFailed => 'Não foi possível restaurar a persona.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Restaurar $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Os autocolantes mantêm o seu próprio tamanho, até 2048 píxeis em cada lado, e têm de ter menos de $maxSize. As imagens estáticas maiores são reduzidas e comprimidas automaticamente. Os autocolantes animados e os SVG já têm de cumprir o limite.';
  }

  @override
  String get importedUserTag => 'Importado';

  @override
  String get importedUserTooltip =>
      'Conta provisória de alguém que não está no Tyne: estas mensagens foram importadas do Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name não está no Tyne: esta conversa foi importada do Discord, e as novas mensagens não lhe chegarão.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Ordenar e agrupar';

  @override
  String get guildEmojiSortName => 'Nome (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Adicionados recentemente';

  @override
  String get guildEmojiGroupSplit => 'Não animados e animados em separado';

  @override
  String get guildEmojiGroupTogether => 'Todos numa só lista';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojis ($count)';
  }

  @override
  String get forwardAs => 'Reencaminhar como';

  @override
  String forwardAsName(String name) {
    return 'Reencaminhar como $name';
  }

  @override
  String get personaGroupNew => 'Novo grupo';

  @override
  String get personaGroupNameLabel => 'Nome do grupo';

  @override
  String get personaGroupCreate => 'Criar grupo';

  @override
  String get personaGroupRename => 'Mudar o nome do grupo';

  @override
  String get personaGroupDelete => 'Eliminar grupo';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Eliminar o grupo «$name»? As personas nele são mantidas.';
  }

  @override
  String get personaGroupNone => 'Sem grupo';

  @override
  String get personaGroups => 'Grupos';

  @override
  String get personaGroupAddTo => 'Adicionar ao grupo';

  @override
  String get personaGroupNewEllipsis => 'Novo grupo…';

  @override
  String get personaGroupSelectMembers => 'Selecionar as personas nele';

  @override
  String get personaGroupsDone => 'Concluído';

  @override
  String personaGroupOptions(String name) {
    return 'Opções de $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Remover de “$name”';
  }

  @override
  String get personaGroupFailed =>
      'Não foi possível alterar os grupos. Tenta novamente.';

  @override
  String get personaMentionableByLabel => 'Permitir menções de';

  @override
  String get personaMentionableByEveryone => 'Todos';

  @override
  String get personaMentionableBySelf => 'Só tu';

  @override
  String get personaMentionableByNobody => 'Ninguém';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Qualquer pessoa encontra esta persona ao escrever @ ou ao pesquisar.';

  @override
  String get personaMentionableBySelfDescription =>
      'Só a tua conta a encontra ao escrever @ ou ao pesquisar.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Fica fora das sugestões de @ e dos filtros de pesquisa, incluindo os teus. Continua a poder falar, e o perfil segue a Visibilidade.';

  @override
  String get personaMentionableByFollows =>
      'Segue a Visibilidade até escolheres.';

  @override
  String get personaMentionableByFollowVisibility => 'Seguir Visibilidade';

  @override
  String get personaBulkMentions => 'Menções';

  @override
  String get personaBulkMentionsEveryone => 'Permitir menções de todos';

  @override
  String get personaBulkMentionsSelf => 'Permitir menções só de ti';

  @override
  String get personaBulkMentionsNobody => 'Não permitir menções de ninguém';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas podem agora ser mencionadas por todos',
      many: '$count personas podem agora ser mencionadas por todos',
      one: '$count persona pode agora ser mencionada por todos',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas podem agora ser mencionadas só por ti',
      many: '$count personas podem agora ser mencionadas só por ti',
      one: '$count persona pode agora ser mencionada só por ti',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas já não podem ser mencionadas por ninguém',
      many: '$count personas já não podem ser mencionadas por ninguém',
      one: '$count persona já não pode ser mencionada por ninguém',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'As menções de $count personas seguem agora a Visibilidade',
      many: 'As menções de $count personas seguem agora a Visibilidade',
      one: 'As menções de $count persona seguem agora a Visibilidade',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Esta persona não aparece a ninguém nas sugestões de menção';

  @override
  String get bookmarkRemoveConfirmDescription => 'Remover este marcador?';

  @override
  String get chatAudioViewCover => 'Ver capa';

  @override
  String get mediaViewerShowControls => 'Mostrar controlos';

  @override
  String get mediaViewerHideControls => 'Ocultar controlos';

  @override
  String get personaBlockButton => 'Bloquear';

  @override
  String get personaUnblockButton => 'Desbloquear';

  @override
  String get personaBlockConfirmTitle => 'Bloquear persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Bloquear $personaName? As mensagens dela vão ficar recolhidas, como as de um utilizador bloqueado. As outras personas de $ownerName não serão afetadas.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Desbloquear persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Desbloquear $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Não foi possível bloquear a persona. Tenta novamente.';

  @override
  String get personaUnblockFailed =>
      'Não foi possível desbloquear a persona. Tenta novamente.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Adicionar um espaço depois do emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Desative para colocar emojis encostados uns aos outros, para imagens compostas por vários emojis.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'espaço depois do emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Política de privacidade do app Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Você está offline. O Tyne se reconecta quando você voltar a ficar online.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'O conteúdo 18+ está desativado no iPhone e iPad. Para ver aqui comunidades e canais marcados como 18+, abra o Tyne na web ou no desktop, vá em \"Privacidade\" nas suas configurações e ative \"Permitir conteúdo 18+ no iPhone e iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Para escolher \"Mostrar\" aqui, abra o Tyne na web ou no desktop, vá em \"Privacidade\" nas suas configurações e ative \"Permitir conteúdo 18+ no iPhone e iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Parece que estás a usar $processor. Juntar o processamento do Tyne por cima pode causar efeito de bombeamento ou distorção. A entrada direta passa o teu áudio sem alterações.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Entrega em segundo plano restrita. Permite que o Tyne seja executado em segundo plano para que as notificações cheguem a horas';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Os relatórios incluem registros de falhas, erros, dados de desempenho, tempos de solicitações de rede e as telas e toques que levaram ao problema, vinculados a um ID aleatório desta instalação. Eles nunca incluem o conteúdo das mensagens e vão apenas para o rastreador de erros do próprio Tyne. Você pode desativar isso a qualquer momento.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Esta instância está desatualizada para esta aplicação. Pede a quem gere $domain que a atualize.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain usa uma versão do servidor mais recente do que esta aplicação suporta. Atualiza a aplicação e tenta novamente.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain não usa uma conexão segura (https). O Tyne só se conecta por http a instâncias na tua rede local.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Abra o Tyne e entre primeiro.';

  @override
  String get assistantNotFoundTyne => 'O Tyne não encontrou isso.';

  @override
  String get assistantFailedTyne => 'O Tyne não conseguiu concluir isso.';

  @override
  String get assistantOkOpenedTyne => 'Abrindo o Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'O Tyne pede o teu PIN depois de estar em segundo plano durante o tempo que escolheres. O bloqueio da aplicação aplica-se a todas as contas neste dispositivo.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'O Tyne vai abrir sem pedir o teu PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Desbloquear o Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Desbloquear o Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Pedir um PIN para abrir o Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Ativado. Bloqueia assim que sais do Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Pedir um PIN ou $method para abrir o Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Ainda não é possível entrar neste palco a partir desta ligação. Reinicia o Tyne e tenta novamente.';

  @override
  String messageA11yAccount(String name) {
    return 'Conta: $name';
  }

  @override
  String get personaRemoveTagPair => 'Remover par de tags';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'O Tyne guarda cada favorito como um ficheiro neste telemóvel e atualiza as cópias quando adicionas ou removes favoritos. Se o ficheiro original de um favorito já não estiver disponível, podes restaurá-lo a partir desta cópia.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'O Tyne guarda cada favorito como um ficheiro numa pasta à tua escolha e atualiza a pasta quando adicionas ou removes favoritos. Se o ficheiro original de um favorito já não estiver disponível, podes restaurá-lo a partir desta cópia.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Este ficheiro comprimido foi criado por uma versão mais recente do Tyne. Atualiza a aplicação e tenta novamente.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Não foi possível ler esse ficheiro. Escolhe um ficheiro comprimido de favoritos do Tyne (.zip) ou uma lista de links (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'O Tyne não conseguiu guardar as cópias neste telemóvel. Tenta novamente.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'O Tyne não encontra a pasta. Volta a ligar a unidade ou escolhe outra pasta.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'O Tyne não tem permissão para escrever nesta pasta. Escolhe outra pasta ou altera as permissões dela.';

  @override
  String get backupCodesGenerateNew => 'Gerar novos códigos';

  @override
  String get backupCodesGenerateNewDescription =>
      'Obtém um novo conjunto de códigos de segurança para recuperar a conta. Os códigos antigos deixam de funcionar.';

  @override
  String get backupCodesRegenerateTitle => 'Gerar novos códigos de segurança';

  @override
  String get backupCodesRegenerateDescription =>
      'Isto invalida os teus códigos de segurança atuais e gera novos.';

  @override
  String get discardChangesTitle => 'Descartar alterações não guardadas?';

  @override
  String get discardChangesDescription =>
      'As tuas alterações não foram guardadas. Depois de descartadas, não será possível recuperá-las.';

  @override
  String get discardChangesKeepEditing => 'Continuar a editar';

  @override
  String get discardChangesConfirm => 'Descartar alterações';

  @override
  String personaDraftRestored(String time) {
    return 'Alterações não guardadas restauradas ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Alterações não guardadas restauradas ($time), sem as novas imagens.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Mantém várias contas com sessão iniciada ao mesmo tempo, no Tyne e noutras instâncias, com uma barra de contas, um seletor de contas e uma única caixa de entrada para todas.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'O Tyne está se reconectando. Tente de novo quando você voltar a ficar online.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'A ligação caiu por um momento. O Tyne está a voltar a ligar-te.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'O Tyne não respondeu a tempo ao pedido para entrares.';

  @override
  String get voicePanelReasonTransportTyne =>
      'O Tyne não conseguiu contactar o servidor de voz.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'O canal pode estar cheio ou precisar de uma versão mais recente do Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'O Tyne está ocupado e não conseguiu preparar $filename. Tenta novamente daqui a pouco.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Não foi possível enviar $filename. O Tyne remove detalhes ocultos, como a localização, de fotos e vídeos, e não conseguiu fazê-lo com este ficheiro. Tenta guardar uma nova cópia como PNG ou JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Não foi possível enviar $filename. O Tyne remove detalhes ocultos, como a localização, de fotos e vídeos, e não conseguiu fazê-lo com este ficheiro. Tenta convertê-lo para outro formato.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Manter emojis e avatares não utilizados durante';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Inclui os ícones de comunidades.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 ano';

  @override
  String get voiceMinimizeOwnPicture => 'Minimizar a minha imagem';

  @override
  String get voiceShowOwnPicture => 'Mostrar a minha imagem';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class ForkLocalizationsPtBr extends ForkLocalizationsPt {
  ForkLocalizationsPtBr() : super('pt_BR');

  @override
  String get chatMessageChangePersona => 'Mudar persona';

  @override
  String get chatAttachmentPanelVoice => 'Voz';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Botão do seletor rápido';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Substitui o botão de mensagem de voz na entrada de texto por um seletor rápido para navegação veloz';

  @override
  String get userSettingsCheckForUpdates => 'Verificar atualizações';

  @override
  String get userSettingsCheckingForUpdates => 'Verificando atualizações…';

  @override
  String get userSettingsAppUpToDate => 'O Tyne está atualizado';

  @override
  String get userSettingsUpdateAvailableTitle => 'Atualização disponível';

  @override
  String get userSettingsUpdateDownloadAction => 'Baixar e instalar';

  @override
  String get userSettingsUpdateInstallAction => 'Instalar atualização';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Baixando atualização ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Falha ao verificar ou baixar a atualização.';

  @override
  String get personaSelectTitle => 'Selecionar persona';

  @override
  String get personaSettingsHeader => 'Configurações de personas';

  @override
  String get personaManageAction => 'Gerenciar';

  @override
  String get personaSearchPlaceholder =>
      'Pesquisar personas, tags, pronomes...';

  @override
  String get personaModeManual => 'Manual';

  @override
  String get personaModeLast => 'Usada por último';

  @override
  String get personaModeManualDescription =>
      'Sempre envia como a persona selecionada até que seja alterada.';

  @override
  String get personaModeLastDescription =>
      'Alterna automaticamente para a persona usada na sua última mensagem.';

  @override
  String get personaRecentHeader => 'PERSONAS RECENTES';

  @override
  String personaAllHeader(int count) {
    return 'TODAS AS PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'RESULTADOS DA PESQUISA ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Conta principal (Padrão)';

  @override
  String get personaEmptyState =>
      'Nenhuma persona configurada ainda. Crie uma em Gerenciar personas.';

  @override
  String get personaEmptySearch => 'Nenhuma persona correspondente encontrada.';

  @override
  String get personaEditTitle => 'Editar persona';

  @override
  String get personaCreateTitle => 'Criar persona';

  @override
  String get personaDisplayNameLabel => 'Nome de exibição';

  @override
  String get personaPronounsLabel => 'Pronomes';

  @override
  String get personaPronounsHint => 'ex. ela/dela';

  @override
  String get personaAliasesLabel => 'Apelidos';

  @override
  String get personaAliasLabel => 'Apelido';

  @override
  String get personaAliasesHelp => 'Outros nomes para encontrar esta persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Adicionar apelido ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Remover apelido';

  @override
  String get personaBioHint => 'Conte aos outros sobre essa persona...';

  @override
  String get personaUpdatedToast => 'Persona atualizada';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Falha ao atualizar a persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Nome da persona';

  @override
  String personaSendingAsTag(String name) {
    return 'Enviando como $name (Correspondência por tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Enviando como $name (Fixada)';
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
      'Não enviado: suas personas ainda não foram carregadas.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Não enviado: suas personas ainda não foram carregadas. Enviar como @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Enviar mesmo assim';

  @override
  String get personaMainAccount => 'Conta principal';

  @override
  String get personaEditPersona => 'Editar persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configure seu modo de persona ativo, sua tag de exibição personalizada e gerencie personas individuais.';

  @override
  String get personaDisplayTagSection => 'Tag de exibição';

  @override
  String get personaDisplayTagDescription =>
      'A tag de exibição aparecerá ao lado do nome de todas as personas nas mensagens. Se nenhuma tag de exibição for definida, a foto de perfil da sua conta será exibida.';

  @override
  String get personaDisplayTagLabel => 'Texto da tag de exibição';

  @override
  String get personaDisplayTagHint => 'ex. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Ícone da tag de exibição';

  @override
  String get personaUploadTagIcon => 'Enviar ícone';

  @override
  String get personaChangeTagIcon => 'Alterar ícone';

  @override
  String get personaRemoveTagIcon => 'Remover ícone';

  @override
  String get personaChatPreviewTitle => 'Prévia do chat';

  @override
  String get personaChatPreviewSampleMessage =>
      'Olá! Esta é uma prévia de como as mensagens aparecem com sua tag de exibição e persona ativa.';

  @override
  String get personaListTitle => 'Personas configuradas';

  @override
  String get personaAddButton => 'Adicionar persona';

  @override
  String get personaActiveBadge => 'Ativo';

  @override
  String get personaMakeActive => 'Tornar ativa';

  @override
  String get personaDeleteTitle => 'Excluir persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Tem certeza de que deseja excluir \"$name\"? Você pode restaurar personas excluídas depois em Configurações › Personas, em Personas excluídas.';
  }

  @override
  String get personaDeleteConfirm => 'Excluir';

  @override
  String get personaDeletedToast => 'Persona excluída';

  @override
  String get personaCreatedToast => 'Persona criada';

  @override
  String personaCreateFailedToast(String error) {
    return 'Falha ao criar a persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Alterar avatar';

  @override
  String get personaRemoveAvatar => 'Remover avatar';

  @override
  String get personaUploadAvatar => 'Enviar avatar';

  @override
  String get personaTagsLabel => 'Tags de persona';

  @override
  String get personaAutoTagDisabledLabel =>
      'Não reconhecer as tags desta persona';

  @override
  String get personaAutoTagDisabledDescription =>
      'Digitar uma dessas tags não muda para esta persona. A tag é enviada como foi escrita.';

  @override
  String get personaTagPrefixLabel => 'Prefixo';

  @override
  String get personaTagSuffixLabel => 'Sufixo';

  @override
  String get personaVisibilityLabel => 'Visibilidade';

  @override
  String get personaVisibilityUnlisted => 'Não listada';

  @override
  String get personaVisibilityPublic => 'Pública';

  @override
  String get personaVisibilityPrivate => 'Privada';

  @override
  String get personaNameRequired =>
      'Por favor, insira um nome de exibição para a persona';

  @override
  String get personaNameTooLong =>
      'O nome de exibição da persona deve ter 100 caracteres ou menos';

  @override
  String get personaTagPrefixTooLong =>
      'O prefixo da tag da persona deve ter 32 caracteres ou menos';

  @override
  String get personaTagSuffixTooLong =>
      'O sufixo da tag da persona deve ter 32 caracteres ou menos';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'A tag \'$tag\' já está em uso por \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Inserir carimbo de data/hora';

  @override
  String get chatAttachmentSendVoiceMessage => 'Enviar mensagem de voz';

  @override
  String get timestampPickerTitle => 'Inserir carimbo de data/hora';

  @override
  String get timestampPickerInsert => 'Inserir';

  @override
  String get timestampCopied => 'Carimbo de data/hora copiado';

  @override
  String get timestampPickerTimeLabel => 'Hora';

  @override
  String get timestampPickerDateLabel => 'DATA';

  @override
  String get timestampPickerTimeSectionLabel => 'HORA';

  @override
  String get timestampPickerTimezoneLabel => 'FUSO HORÁRIO';

  @override
  String get timestampPickerFormatPreviewLabel => 'PRÉ-VISUALIZAÇÃO DO FORMATO';

  @override
  String get timestampPickerNlpPlaceholder =>
      'ex.: amanhã às 15h, em 2 horas, agora';

  @override
  String get timestampPickerSearchTimezones => 'Pesquisar fusos horários...';

  @override
  String get userProfileTimezoneSettingLabel => 'Fuso horário';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Usado para mostrar sua hora local em seu perfil.';

  @override
  String get userProfileTimezoneNone => 'Nenhum';

  @override
  String get chatReactAs => 'Reagir como...';

  @override
  String get emojiCopy => 'Copiar emoji';

  @override
  String get emojiCopyLink => 'Copiar link';

  @override
  String get emojiMarkFrequentlyUsed => 'Marcar como usado com frequência';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Desmarcar como usado com frequência';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Marcar como usado com frequência por esta persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Desmarcar como usado com frequência por esta persona';

  @override
  String get personaSignatureEmojisLabel => 'Emojis de assinatura';

  @override
  String get personaSignatureEmojisDescription =>
      'Reagir com um emoji de assinatura sempre reagirá como esta persona, independentemente da persona ativa.';

  @override
  String get personaAddSignatureEmoji => 'Adicionar emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Este emoji já foi adicionado como emoji de assinatura';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'O emoji de assinatura já está em uso pela persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Remover emoji de assinatura';

  @override
  String get signalBarLabel => 'Barra de sinais';

  @override
  String get signalBarShow => 'Mostrar barra de sinais';

  @override
  String get signalBarHide => 'Ocultar barra de sinais';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Ninguém está com este sinal ligado';

  @override
  String get signalBarReset => 'Redefinir sinal para todos';

  @override
  String signalBarTurnOff(String name) {
    return 'Desligar $name';
  }

  @override
  String get signalBarDmTurnOn => 'Ligar barra de sinais';

  @override
  String get signalBarDmTurnOff => 'Desligar barra de sinais';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Use $domain para a instância padrão ou a URL exata de outra instância.';
  }

  @override
  String get instanceResetToDefault => 'Redefinir para a instância padrão';

  @override
  String get personaScopeTitle => 'A persona se aplica a';

  @override
  String get personaScopeGlobal => 'Em todo lugar';

  @override
  String get personaScopeGlobalDescription =>
      'Uma persona para todos os canais.';

  @override
  String get personaScopeChannel => 'Em cada canal';

  @override
  String get personaScopeChannelDescription =>
      'Cada canal mantém sua própria persona. Canais novos começam como sua conta.';

  @override
  String get personaActiveForChannel => 'Persona ativa para este canal';

  @override
  String get personaPickerChannelOnly => 'Somente para este canal';

  @override
  String get personaProfilePrivate => 'O perfil desta persona é privado.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'O arquivo de imagem é muito grande. Por favor, escolha um arquivo menor que $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Pesquisar KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Falha ao baixar a atualização';

  @override
  String get appUpdateInstallFailed => 'Falha ao instalar a atualização';

  @override
  String get personaChangeMessageFailed =>
      'Falha ao alterar a persona da mensagem';

  @override
  String get personaActiveCleared => 'Persona ativa removida';

  @override
  String get klipyPoweredBy => 'Com tecnologia KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Par de tags \'$pattern\' duplicado nesta persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Adicionar par de tags ($count/5)';
  }

  @override
  String get personaTagExampleText => 'texto';

  @override
  String get personaPreviewNameFallback => 'Usuário';

  @override
  String get crashReportingConsentSubtitle =>
      'O Tyne fechou inesperadamente. Compartilhar dados anônimos de falhas e erros nos ajuda a corrigir problemas mais rápido.';

  @override
  String get crashReportingSectionDescription =>
      'Ajude a corrigir bugs no Tyne compartilhando dados de falhas e desempenho. Isso fica desativado por padrão.';

  @override
  String get crashReportingDescription =>
      'Os relatórios vão para o rastreador de erros do próprio Tyne, mesmo quando você está conectado a outra instância. Eles não incluem nomes de instâncias, IDs nem o conteúdo das mensagens.';

  @override
  String get instanceStatusSignalLink =>
      'Entre no nosso chat do Signal para receber novidades';

  @override
  String get instanceOutageBody => 'Tentando reconectar…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain está em manutenção. O Tyne se reconecta sozinho assim que voltar.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Não foi possível executar /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'O script do comando tem um problema.';

  @override
  String guildCommandOneLine(String name) {
    return 'O que você digitar depois de /$name precisa caber em uma linha.';
  }

  @override
  String get permissionCreateCommands => 'Criar comandos';

  @override
  String get permissionManageCommands => 'Gerenciar comandos';

  @override
  String get permissionUseExternalCommands => 'Usar comandos externos';

  @override
  String get permissionCreateCommandsDescription =>
      'Criar comandos para esta comunidade e editar ou excluir os seus.';

  @override
  String get permissionManageCommandsDescription =>
      'Editar ou excluir os comandos de qualquer pessoa nesta comunidade.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Usar comandos de outras comunidades.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Usar comandos de outras comunidades neste canal.';

  @override
  String get guildSettingsCategoryMessageTools => 'Ferramentas de mensagem';

  @override
  String get guildSettingsCommands => 'Comandos';

  @override
  String get guildCommandsLoadFailed =>
      'Não foi possível carregar os comandos.';

  @override
  String get guildCommandsSubtitle =>
      'Mensagens que os membros podem publicar digitando /name.';

  @override
  String get guildCommandsSlots => 'Espaços para comandos';

  @override
  String get guildCommandsNew => 'Novo comando';

  @override
  String get guildCommandsSearch => 'Pesquisar comandos';

  @override
  String get guildCommandsEmptyTitle => 'Nenhum comando';

  @override
  String get guildCommandsEmptyBody =>
      'Esta comunidade ainda não tem comandos.';

  @override
  String get guildCommandsSaved => 'Comandos salvos';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Não foi possível salvar /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Editar /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Excluir /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Isso não pode ser desfeito. As mensagens feitas com ele continuam mostrando qual comando as fez.';

  @override
  String get guildCommandDelete => 'Excluir';

  @override
  String get guildCommandDeleteCommand => 'Excluir comando';

  @override
  String get guildCommandSectionCommand => 'Comando';

  @override
  String get guildCommandName => 'Nome';

  @override
  String get guildCommandNameInvalid =>
      'Use letras minúsculas, números, - e _, até 32 caracteres.';

  @override
  String get guildCommandNameTaken =>
      'Outro comando ou um comando integrado já tem esse nome.';

  @override
  String get guildCommandDescription => 'Descrição';

  @override
  String get guildCommandSectionInput => 'Entrada';

  @override
  String get guildCommandInputNone => 'Nenhum';

  @override
  String get guildCommandInputOptional => 'Opcional';

  @override
  String get guildCommandInputRequired => 'Obrigatório';

  @override
  String get guildCommandHint => 'Dica';

  @override
  String get guildCommandMessage => 'Mensagem';

  @override
  String get guildCommandInsert => 'Inserir:';

  @override
  String get guildCommandInsertPerson => 'Quem usa';

  @override
  String get guildCommandInsertInput => 'O que digitam';

  @override
  String get guildCommandPreview => 'Prévia';

  @override
  String get guildCommandSampleInput => 'Texto de exemplo';

  @override
  String guildCommandMadeWith(String name) {
    return 'Feito com /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Esvazie a caixa de mensagem para usar /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Isso não publicaria nada, então o comando falharia.';

  @override
  String get guildCommandUseScriptEditor => 'Usar o editor de scripts';

  @override
  String get guildCommandUseBasicEditor => 'Usar o editor básico';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Executar novamente';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Não existe nenhuma tag chamada $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Não existe nenhum filtro chamado $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name nunca é fechado.';
  }

  @override
  String get guildCommandIssueTooLong => 'O script é longo demais.';

  @override
  String get guildCommandIssueTooLarge => 'O script gera texto demais.';

  @override
  String get guildCommandIssueTooSlow =>
      'O script demorou demais para ser executado.';

  @override
  String get guildCommandIssueInvalid => 'Não é possível ler esta parte.';

  @override
  String get guildCommandIssueFailed => 'Esta parte parou com um erro.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Linha $line, coluna $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Referência de scripts';

  @override
  String get guildCommandReferencePerson => 'Quem usa, como menção';

  @override
  String get guildCommandReferencePersonName => 'O nome de quem usa';

  @override
  String get guildCommandReferenceTarget =>
      'A primeira pessoa mencionada, se houver';

  @override
  String get guildCommandReferenceTargetName => 'O nome dessa pessoa';

  @override
  String get guildCommandReferenceChannel => 'O canal, como menção';

  @override
  String get guildCommandReferenceCommunity => 'O nome desta comunidade';

  @override
  String get guildCommandExampleRandom => 'Escolher uma opção ao acaso';

  @override
  String get guildCommandExampleDepends =>
      'Mudar a mensagem conforme o que digitaram';

  @override
  String get guildCommandExampleOneWord => 'Escolher uma palavra ao acaso';

  @override
  String get guildCommandExampleWordForNumber =>
      'Escolher a palavra de acordo com um número';

  @override
  String get guildCommandExampleOrdinal =>
      'Escrever um número como 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Guia completo de scripts';

  @override
  String get guildCommandCounters => 'Contadores';

  @override
  String get guildCommandCounterAdd => 'Adicionar contador';

  @override
  String get guildCommandCounterSeparately => 'Contar separadamente para cada:';

  @override
  String get guildCommandCounterPersonMentioned => 'Pessoa mencionada';

  @override
  String get guildCommandCounterChannel => 'Canal';

  @override
  String get guildCommandCounterPersonas => 'Contar personas separadamente';

  @override
  String get guildCommandCounterRemove => 'Remover contador';

  @override
  String get guildCommandCounterReset => 'Redefinir contagens';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Redefinir as contagens de $name? Isso não pode ser desfeito.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Use letras minúsculas, números e _, comece com uma letra e não use um nome que os scripts já usam.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Use em um script como $variable. Cada execução soma um primeiro, então a primeira lê 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Alertar a cada mensagem';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Quando desativado, uma conversa movimentada alerta só uma vez e depois é atualizada em silêncio até ser lida ou dispensada.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Pesquisar nas personas de $name';
  }

  @override
  String get personaGallerySearchOwn => 'Pesquisar nas suas personas';

  @override
  String get personaGallerySortBy => 'Ordenar por';

  @override
  String get personaGallerySortName => 'Nome (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Mais usadas';

  @override
  String get personaGallerySortRecentlyUsed => 'Usadas recentemente';

  @override
  String get personaGalleryViewGallery => 'Galeria';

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
      'Nenhuma persona corresponde à sua pesquisa.';

  @override
  String get personaGalleryLoadFailed =>
      'Não foi possível carregar as personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas públicas',
      one: '$count persona pública',
    );
    return 'Os outros veem $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Mostrar não listadas e privadas';

  @override
  String get personaGalleryManage => 'Gerenciar personas';

  @override
  String get personaGalleryNonePublic =>
      'Nenhuma das suas personas é pública ainda. Os outros veem uma persona aqui quando você muda a visibilidade dela para Pública.';

  @override
  String get personaGalleryNoBio => 'Ainda sem bio.';

  @override
  String personaGalleryCreated(String date) {
    return 'Criada em $date';
  }

  @override
  String get personaBulkSelect => 'Selecionar';

  @override
  String get personaBulkSelectAll => 'Selecionar todas';

  @override
  String personaBulkSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selecionadas',
      one: '$count selecionada',
    );
    return '$_temp0';
  }

  @override
  String get personaFilterAll => 'Todas';

  @override
  String get personaBulkMakePublic => 'Tornar públicas';

  @override
  String get personaBulkMakeUnlisted => 'Tornar não listadas';

  @override
  String get personaBulkMakePrivate => 'Tornar privadas';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas públicas',
      one: '$count persona pública',
    );
    return 'Tornar $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas privadas',
      one: '$count persona privada',
    );
    return 'Tornar $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Excluir $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Os outros vão vê-las na sua lista de personas e poderão abrir os perfis delas. Você pode mudar isso a qualquer momento.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Os perfis delas ficarão ocultos para os outros. Os nomes e avatares delas continuam aparecendo nas mensagens e reações.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Você pode restaurar personas excluídas depois em Configurações › Personas, em Personas excluídas.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas agora são públicas',
      one: '$count persona agora é pública',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas agora não estão listadas',
      one: '$count persona agora não está listada',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas agora são privadas',
      one: '$count persona agora é privada',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas excluídas',
      one: '$count persona excluída',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Não foi possível alterar as personas. Tente novamente.';

  @override
  String get personaFilterEmpty => 'Nenhuma persona aqui.';

  @override
  String get personaGalleryChooseFeatured => 'Escolher personas para destacar';

  @override
  String get personaUndo => 'Desfazer';

  @override
  String get personaReactionsTitle => 'Suas reações';

  @override
  String get personaReactionsEveryoneElse => 'TODOS OS OUTROS';

  @override
  String get personaReactionsCurrent => 'ATUAL';

  @override
  String get personaReactionsAccount => 'Conta';

  @override
  String get personaReactionsSomeoneElse => 'Reagir como outra pessoa...';

  @override
  String get personaReactionsDone => 'Concluído';

  @override
  String get personaSettingsReactionsHeader => 'Reações';

  @override
  String get personaSettingsMultiReactions =>
      'Reagir como várias personas ao mesmo tempo';

  @override
  String get personaDuplicateButton => 'Duplicar persona';

  @override
  String personaCopyOf(String name) {
    return 'Cópia de $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversas',
      one: '$count conversa',
    );
    return 'Seus sinais em todo lugar · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversas',
      one: '$count conversa',
    );
    return 'Definir em todo lugar ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Definir $label em todo lugar';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Desligar todos';

  @override
  String get signalsEverywhereRestore => 'Restaurar…';

  @override
  String get signalsEverywhereNone =>
      'Nenhum dos seus sinais está ligado em lugar nenhum.';

  @override
  String get signalsRestoreTitle => 'Restaurar seus sinais?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Traz de volta o que você tinha ligado antes de definir $label em todo lugar ($time). O que você tem ligado lá agora será desligado.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Traz de volta o que você tinha ligado antes de desligar tudo ($time). O que você tem ligado lá agora será desligado.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Traz de volta o que você tinha ligado antes da sua última restauração ($time). O que você tem ligado lá agora será desligado.';
  }

  @override
  String get signalsRestoreNow => 'Agora';

  @override
  String get signalsRestoreAfter => 'Depois';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Deixadas de fora porque você não pode mais postar nelas: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Restaurar';

  @override
  String get signalsRestoreUnavailable =>
      'Não foi possível carregar o que “Restaurar” mudaria. Tente novamente.';

  @override
  String get signalsRestoreNothing => 'Não há nada para restaurar.';

  @override
  String get signalsProfileMenu => 'Sinais';

  @override
  String get signalsEverywhereTurnOffChat => 'Desligar sinais';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Traz de volta o que você tinha ligado antes da sua última alteração em todo lugar ($time). O que você tem ligado lá agora será desligado.';
  }

  @override
  String get personaCopyBadge => 'Nova persona';

  @override
  String get deletedPersonasTitle => 'Personas excluídas';

  @override
  String get deletedPersonasDescription =>
      'Personas excluídas continuam aparecendo nas mensagens antigas, mas ninguém pode escolhê-las e elas não contam para o seu limite. Restaurar uma traz de volta a mesma persona, com o histórico dela.';

  @override
  String get deletedPersonasShow => 'Mostrar personas excluídas';

  @override
  String get deletedPersonasLoadFailed =>
      'Não foi possível carregar as personas excluídas.';

  @override
  String get deletedPersonasEmpty => 'Nenhuma persona excluída.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Excluída em $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usada $count vezes',
      one: 'Usada uma vez',
      zero: 'Nunca usada',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Restaurar';

  @override
  String personaRestored(String name) {
    return '$name está de volta.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Voltou sem $items: agora pertencem a outra persona.';
  }

  @override
  String get personaRestoreFailed => 'Não foi possível restaurar a persona.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Restaurar $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'As figurinhas mantêm o próprio tamanho, até 2048 pixels em cada lado, e devem ter menos de $maxSize. Imagens estáticas maiores são reduzidas e compactadas automaticamente. Figurinhas animadas e SVGs já devem estar dentro do limite.';
  }

  @override
  String get importedUserTag => 'Importado';

  @override
  String get importedUserTooltip =>
      'Conta provisória de alguém que não está no Tyne: estas mensagens foram importadas do Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name não está no Tyne: esta conversa foi importada do Discord, e novas mensagens não chegarão até essa pessoa.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Ordenar e agrupar';

  @override
  String get guildEmojiSortName => 'Nome (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Adicionados recentemente';

  @override
  String get guildEmojiGroupSplit => 'Não animados e animados separados';

  @override
  String get guildEmojiGroupTogether => 'Todos em uma lista';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojis ($count)';
  }

  @override
  String get forwardAs => 'Encaminhar como';

  @override
  String forwardAsName(String name) {
    return 'Encaminhar como $name';
  }

  @override
  String get personaGroupNew => 'Novo grupo';

  @override
  String get personaGroupNameLabel => 'Nome do grupo';

  @override
  String get personaGroupCreate => 'Criar grupo';

  @override
  String get personaGroupRename => 'Renomear grupo';

  @override
  String get personaGroupDelete => 'Excluir grupo';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Excluir o grupo \"$name\"? As personas nele são mantidas.';
  }

  @override
  String get personaGroupNone => 'Sem grupo';

  @override
  String get personaGroups => 'Grupos';

  @override
  String get personaGroupAddTo => 'Adicionar ao grupo';

  @override
  String get personaGroupNewEllipsis => 'Novo grupo…';

  @override
  String get personaGroupSelectMembers => 'Selecionar as personas nele';

  @override
  String get personaGroupsDone => 'Concluído';

  @override
  String personaGroupOptions(String name) {
    return 'Opções de $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Remover de “$name”';
  }

  @override
  String get personaGroupFailed =>
      'Não foi possível alterar os grupos. Tente novamente.';

  @override
  String get personaMentionableByLabel => 'Permitir menções de';

  @override
  String get personaMentionableByEveryone => 'Todos';

  @override
  String get personaMentionableBySelf => 'Só você';

  @override
  String get personaMentionableByNobody => 'Ninguém';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Qualquer pessoa pode encontrar esta persona ao digitar @ ou pesquisar.';

  @override
  String get personaMentionableBySelfDescription =>
      'Só a sua conta a encontra ao digitar @ ou pesquisar.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Fica fora das sugestões de @ e dos filtros de pesquisa, inclusive os seus. Ela ainda pode falar, e o perfil segue Visibilidade.';

  @override
  String get personaMentionableByFollows =>
      'Segue Visibilidade até você escolher.';

  @override
  String get personaMentionableByFollowVisibility => 'Seguir Visibilidade';

  @override
  String get personaBulkMentions => 'Menções';

  @override
  String get personaBulkMentionsEveryone => 'Permitir menções de todos';

  @override
  String get personaBulkMentionsSelf => 'Permitir menções só de você';

  @override
  String get personaBulkMentionsNobody => 'Não permitir menções de ninguém';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas agora podem ser mencionadas por todos',
      one: '$count persona agora pode ser mencionada por todos',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas agora podem ser mencionadas só por você',
      one: '$count persona agora pode ser mencionada só por você',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas agora não podem ser mencionadas por ninguém',
      one: '$count persona agora não pode ser mencionada por ninguém',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Menções de $count personas agora seguem Visibilidade',
      one: 'Menções de $count persona agora seguem Visibilidade',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Ninguém recebe esta persona nas sugestões de menção';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Remover esta mensagem das mensagens salvas?';

  @override
  String get chatAudioViewCover => 'Ver capa';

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
    return 'Bloquear $personaName? As mensagens dela vão ficar recolhidas, como as de um usuário bloqueado. As outras personas de $ownerName não serão afetadas.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Desbloquear persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Desbloquear $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Não foi possível bloquear a persona. Tente de novo.';

  @override
  String get personaUnblockFailed =>
      'Não foi possível desbloquear a persona. Tente de novo.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Adicionar um espaço depois do emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Desative para colocar emojis grudados um no outro, para imagens formadas por vários emojis.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'espaço depois do emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Política de privacidade do app Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Você está offline. O Tyne se reconecta quando você voltar a ficar online.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'O conteúdo 18+ está desativado no iPhone e iPad. Para ver aqui comunidades e canais marcados como 18+, abra o Tyne na web ou no desktop, vá em \"Privacidade\" nas suas configurações e ative \"Permitir conteúdo 18+ no iPhone e iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Para escolher \"Mostrar\" aqui, abra o Tyne na web ou no desktop, vá em \"Privacidade\" nas suas configurações e ative \"Permitir conteúdo 18+ no iPhone e iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Parece que você está usando $processor. Somar o processamento do Tyne por cima pode causar bombeamento ou distorção. A entrada direta passa seu áudio sem alterações.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Entrega em segundo plano restrita. Permita que o Tyne seja executado em segundo plano para que as notificações cheguem na hora';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Os relatórios incluem registros de falhas, erros, dados de desempenho, tempos de solicitações de rede e as telas e toques que levaram ao problema, vinculados a um ID aleatório desta instalação. Eles nunca incluem o conteúdo das mensagens e vão apenas para o rastreador de erros do próprio Tyne. Você pode desativar isso a qualquer momento.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Esta instância está desatualizada para este app. Peça a quem administra $domain que a atualize.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain usa uma versão do servidor mais nova do que este app suporta. Atualize o app e tente novamente.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain não usa uma conexão segura (https). O Tyne só se conecta por http a instâncias na sua rede local.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Abra o Tyne e faça login primeiro.';

  @override
  String get assistantNotFoundTyne => 'O Tyne não conseguiu encontrar isso.';

  @override
  String get assistantFailedTyne => 'O Tyne não conseguiu concluir isso.';

  @override
  String get assistantOkOpenedTyne => 'Abrindo o Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'O Tyne pede seu PIN depois de ficar em segundo plano pelo tempo que você escolher. O bloqueio do app vale para todas as contas neste dispositivo.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'O Tyne vai abrir sem pedir seu PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Desbloquear o Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Desbloquear o Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Exigir um PIN para abrir o Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Ativado. Bloqueia assim que você sai do Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Exigir um PIN ou $method para abrir o Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Ainda não é possível entrar neste palco por esta conexão. Reinicie o Tyne e tente novamente.';

  @override
  String messageA11yAccount(String name) {
    return 'Conta: $name';
  }

  @override
  String get personaRemoveTagPair => 'Remover par de tags';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'O Tyne salva cada favorito como um arquivo neste celular e atualiza as cópias quando você adiciona ou remove favoritos. Se o arquivo original de um favorito não estiver mais disponível, você pode restaurá-lo a partir desta cópia.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'O Tyne salva cada favorito como um arquivo em uma pasta que você escolher e atualiza a pasta quando você adiciona ou remove favoritos. Se o arquivo original de um favorito não estiver mais disponível, você pode restaurá-lo a partir desta cópia.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Este arquivo compactado foi criado por uma versão mais nova do Tyne. Atualize o app e tente novamente.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Não foi possível ler esse arquivo. Escolha um arquivo compactado de favoritos do Tyne (.zip) ou uma lista de links (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'O Tyne não conseguiu salvar as cópias neste celular. Tente novamente.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'O Tyne não encontra a pasta. Reconecte a unidade ou escolha outra pasta.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'O Tyne não tem permissão para gravar nesta pasta. Escolha outra pasta ou altere as permissões dela.';

  @override
  String get backupCodesGenerateNew => 'Gerar novos códigos';

  @override
  String get backupCodesGenerateNewDescription =>
      'Receba um novo conjunto de códigos de recuperação para recuperar sua conta. Seus códigos antigos deixarão de funcionar.';

  @override
  String get backupCodesRegenerateTitle => 'Gerar novos códigos de recuperação';

  @override
  String get backupCodesRegenerateDescription =>
      'Isso invalidará seus códigos de recuperação atuais e gerará novos.';

  @override
  String get discardChangesTitle => 'Descartar alterações não salvas?';

  @override
  String get discardChangesDescription =>
      'Suas alterações não foram salvas. Depois de descartadas, não será possível recuperá-las.';

  @override
  String get discardChangesKeepEditing => 'Continuar editando';

  @override
  String get discardChangesConfirm => 'Descartar alterações';

  @override
  String personaDraftRestored(String time) {
    return 'Alterações não salvas restauradas ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Alterações não salvas restauradas ($time), sem as novas imagens.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Mantenha várias contas conectadas ao mesmo tempo, no Tyne e em outras instâncias, com uma barra de contas, um seletor de contas e uma única caixa de entrada para todas.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'O Tyne está se reconectando. Tente de novo quando você voltar a ficar online.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'A conexão caiu por um momento. O Tyne está reconectando você.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'O Tyne não respondeu a tempo ao pedido para entrar.';

  @override
  String get voicePanelReasonTransportTyne =>
      'O Tyne não conseguiu acessar o servidor de voz.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'O canal pode estar cheio ou precisar de uma versão mais nova do Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'O Tyne está ocupado e não conseguiu preparar $filename. Tente novamente em instantes.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Não foi possível enviar $filename. O Tyne remove detalhes ocultos, como a localização, de fotos e vídeos, e não conseguiu fazer isso com este arquivo. Tente salvar uma nova cópia como PNG ou JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Não foi possível enviar $filename. O Tyne remove detalhes ocultos, como a localização, de fotos e vídeos, e não conseguiu fazer isso com este arquivo. Tente convertê-lo para outro formato.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Manter emojis e avatares não usados por';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Inclui os ícones de comunidades.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 ano';

  @override
  String get voiceMinimizeOwnPicture => 'Minimizar minha imagem';

  @override
  String get voiceShowOwnPicture => 'Mostrar minha imagem';
}
