// Fork: tyne-chat/tyne#1254. ComposerAttachmentFlow.pickAttachments passed
// what the file picker returned to _addPickedFiles, which reads the composer's
// WidgetRef: a composer that closed while the picker was open threw when the
// picker returned.

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/menus/composer_attach_source_menu.dart';
import 'package:fluxer_app/features/chat/services/composer_attachment_flow.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';
import 'package:fluxer_app/material_ui.dart';

class _SuspendingFilePicker extends FilePickerPlatform {
  final Completer<List<PlatformFile>> result = Completer<List<PlatformFile>>();
  int calls = 0;

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) {
    calls++;
    return result.future;
  }
}

class _ComposerHost extends ConsumerStatefulWidget {
  const _ComposerHost({required this.onFlow});

  final void Function(ComposerAttachmentFlow flow) onFlow;

  @override
  ConsumerState<_ComposerHost> createState() => _ComposerHostState();
}

class _ComposerHostState extends ConsumerState<_ComposerHost> {
  @override
  void initState() {
    super.initState();
    widget.onFlow(
      ComposerAttachmentFlow(
        ComposerContext(
          context: () => context,
          ref: () => ref,
          widget: () => throw UnimplementedError('not used by the file path'),
          mounted: () => mounted,
          setState: setState,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  testWidgets(
    'files picked after the composer closed are dropped quietly (tyne-chat/tyne#1254)',
    (WidgetTester tester) async {
      final FilePickerPlatform priorPicker = FilePickerPlatform.instance;
      final _SuspendingFilePicker picker = _SuspendingFilePicker();
      FilePickerPlatform.instance = picker;
      addTearDown(() => FilePickerPlatform.instance = priorPicker);
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final ValueNotifier<bool> mountComposer = ValueNotifier<bool>(true);
      addTearDown(mountComposer.dispose);
      ComposerAttachmentFlow? flow;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ValueListenableBuilder<bool>(
              valueListenable: mountComposer,
              builder: (_, bool mounted, _) => mounted
                  ? _ComposerHost(onFlow: (f) => flow = f)
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      );

      Object? error;
      bool done = false;
      unawaited(
        flow!
            .pickAttachments(source: ComposerAttachSource.files)
            .then((_) => done = true, onError: (Object e) => error = e),
      );
      await tester.pump();
      expect(picker.calls, 1);

      mountComposer.value = false;
      await tester.pump();
      picker.result.complete(const <PlatformFile>[]);
      await tester.pump();

      expect(error, isNull);
      expect(done, isTrue);
    },
  );
}
