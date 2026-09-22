import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/quick_switcher/domain/quick_switcher_state.dart';
import 'package:fluxer_app/features/quick_switcher/domain/sheet_tab.dart';
import 'package:fluxer_app/features/quick_switcher/providers/quick_switcher_provider.dart';

/// Fork: focuses the quick switcher sheet's search field as soon as it opens,
/// again once the sheet's route finishes animating in, and the active tab's
/// field whenever the tab changes.
///
/// The sheet body calls [initState], [didChangeDependencies] and [dispose]
/// from its own lifecycle methods.
class ForkQuickSwitcherAutofocus {
  ForkQuickSwitcherAutofocus(this._state, this._searchFocusNode);

  final ConsumerState<ConsumerStatefulWidget> _state;

  /// The search tab's focus node, owned and disposed by the sheet body.
  final FocusNode _searchFocusNode;

  final FocusNode friendsFocusNode = FocusNode();
  Animation<double>? _routeAnimation;

  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_state.mounted) {
        _searchFocusNode.requestFocus();
      }
    });
    _state.ref.listenManual<QuickSwitcherSheetTab>(
      quickSwitcherProvider.select((QuickSwitcherState s) => s.activeTab),
      (_, QuickSwitcherSheetTab tab) => _focusTab(tab),
    );
  }

  void didChangeDependencies() {
    final ModalRoute<Object?>? route = ModalRoute.of(_state.context);
    final Animation<double>? animation = route?.animation;
    if (animation != _routeAnimation) {
      _routeAnimation?.removeStatusListener(_handleAnimationStatus);
      _routeAnimation = animation;
      _routeAnimation?.addStatusListener(_handleAnimationStatus);
    }
  }

  void dispose() {
    _routeAnimation?.removeStatusListener(_handleAnimationStatus);
    friendsFocusNode.dispose();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_state.mounted) {
      return;
    }
    final QuickSwitcherState state = _state.ref.read(quickSwitcherProvider);
    final QuickSwitcherSheetTab tab = state.activeTab;
    if (tab == QuickSwitcherSheetTab.search && !_searchFocusNode.hasFocus) {
      _searchFocusNode.requestFocus();
    }
  }

  void _focusTab(QuickSwitcherSheetTab tab) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_state.mounted) {
        return;
      }
      if (tab == QuickSwitcherSheetTab.search) {
        _searchFocusNode.requestFocus();
      } else {
        friendsFocusNode.requestFocus();
      }
    });
  }
}
