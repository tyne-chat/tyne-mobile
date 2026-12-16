// Fork: CFG-aware WidgetRef async-gap pass over resolved (or fallback parsed) IR.
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';

const String _kLinter = 'async-ref';
const String _kRule = 'async-ref';
const List<String> _kIgnoreKinds = <String>[
  'async-ref-ignore',
  'safety-lint-ignore',
];

typedef AsyncRefEmit =
    bool Function({
      required String linter,
      required String rule,
      required int line,
      required int col,
      required String message,
      required String formatted,
      required List<String> ignoreKinds,
      String enclosing,
      String? symbol,
      String? target,
      List<int>? ignoreLines,
    });

/// Runs the CFG-aware WidgetRef async-gap pass over [ir].
///
/// Tracks resolved `WidgetRef` references (with syntax fallback for standalone
/// snippets lacking package resolution) across `await` boundaries, including
/// `try`/`catch`/`finally`, 2-pass loops, `switch` statements/expressions,
/// boolean condition polarity (`&&`, `||`, `?:`, `!`, `==`/`!=`), `mounted`
/// guards (`mounted`, `context.mounted`, `<ref>.mounted`, `<ref>.context.mounted`),
/// synchronous immediate HOF closures (`forEach`, `map`, `where`, `any`, `every`,
/// `fold`, `reduce`, `expand`), `Element`-keyed aliases, `_ref`/`this.ref` fields,
/// `extension on ConsumerState`, and `part of` units. A plain class whose `ref`,
/// `mounted` and `context` getters forward one final field (and an extension
/// on it in the same file) links them like a `ConsumerState`, and so does a
/// final local copy of the host's own context (tyne-chat/tyne#1229). That
/// trusts the forwarded object's `mounted` to guard its `ref`. A handle holder,
/// whose getters call closures named constructor parameters set (`ref:`,
/// `mounted:`, `context:`), links them too, and every construction must pass
/// closures returning one owner's handles, or it is reported. Known gap: an
/// extension in another file on a forwarder or holder is not linked.
///
/// A call after an `await` to a getter or method of the same class, mixin or
/// extension whose body reads a tracked ref before its own first await
/// (directly or through another such member) counts as a read of that ref at
/// the call site, unless a `mounted` guard of the same owner dominates the
/// call; a tear-off is not a call (tyne-chat/tyne#1254). Known gaps: members
/// of other classes, inherited members, calls between a class and its
/// extensions, setters, and classes that hold no ref of their own are not
/// followed.
void runAsyncRefPass(DartFileIR ir, AsyncRefEmit emit) {
  final CompilationUnit? unit = ir.activeUnit;
  final LineInfo? lineInfo = ir.activeLineInfo;
  if (unit == null || lineInfo == null) {
    return;
  }
  _AsyncRefPassRunner(ir, lineInfo, emit).visitCompilationUnit(unit);
}

class _FlowState {
  const _FlowState({
    required this.sawAwait,
    this.guardedOwners = const <String>{},
    this.immuneUntilAwaitOwners = const <String>{},
    this.aliases = const <String, String>{},
  });

  static const _FlowState clean = _FlowState(sawAwait: false);

  final bool sawAwait;
  final Set<String> guardedOwners;
  final Set<String> immuneUntilAwaitOwners;
  final Map<String, String> aliases;

  String resolveOwner(String ownerKey) {
    String cur = ownerKey;
    final Set<String> seen = <String>{};
    while (seen.add(cur)) {
      final String? next = aliases[cur];
      if (next == null || next == cur) {
        break;
      }
      cur = next;
    }
    return cur;
  }

  bool isOwnerGuarded(String? ownerKey) {
    if (!sawAwait) {
      return true;
    }
    if (ownerKey == null) {
      return false;
    }
    final String resolved = resolveOwner(ownerKey);
    return immuneUntilAwaitOwners.contains(resolved) ||
        guardedOwners.contains(resolved);
  }

  _FlowState afterAwait() => _FlowState(sawAwait: true, aliases: aliases);

  _FlowState withGuardedOwner(String? ownerKey) {
    if (ownerKey == null) {
      return this;
    }
    final String canonical = resolveOwner(ownerKey);
    if (guardedOwners.contains(canonical)) {
      return this;
    }
    return _FlowState(
      sawAwait: sawAwait,
      guardedOwners: <String>{...guardedOwners, canonical},
      immuneUntilAwaitOwners: immuneUntilAwaitOwners,
      aliases: aliases,
    );
  }

  _FlowState reassign(
    String? lhsKey,
    String? rhsOwnerKey, {
    bool rhsIsNull = false,
  }) {
    if (lhsKey == null || rhsIsNull) {
      return this;
    }
    final Map<String, String> nextAliases = Map<String, String>.of(aliases);
    final Set<String> nextGuarded = Set<String>.of(guardedOwners);
    final Set<String> nextImmune = Set<String>.of(immuneUntilAwaitOwners);
    if (rhsOwnerKey != null) {
      final String resolvedRhs = resolveOwner(rhsOwnerKey);
      if (resolvedRhs == lhsKey) {
        nextAliases.remove(lhsKey);
      } else {
        nextAliases[lhsKey] = resolvedRhs;
      }
    } else {
      nextAliases.remove(lhsKey);
      nextGuarded.remove(lhsKey);
      nextImmune.remove(lhsKey);
    }
    return _FlowState(
      sawAwait: sawAwait,
      guardedOwners: nextGuarded,
      immuneUntilAwaitOwners: nextImmune,
      aliases: nextAliases,
    );
  }

  _FlowState join(_FlowState other) {
    final bool mergedSawAwait = sawAwait || other.sawAwait;
    final Set<String> mergedGuarded;
    final Set<String> mergedImmune;
    if (!sawAwait && !other.sawAwait) {
      mergedGuarded = guardedOwners.intersection(other.guardedOwners);
      mergedImmune = immuneUntilAwaitOwners.intersection(
        other.immuneUntilAwaitOwners,
      );
    } else if (!sawAwait) {
      mergedGuarded = other.guardedOwners;
      mergedImmune = other.immuneUntilAwaitOwners;
    } else if (!other.sawAwait) {
      mergedGuarded = guardedOwners;
      mergedImmune = immuneUntilAwaitOwners;
    } else {
      mergedGuarded = guardedOwners.intersection(other.guardedOwners);
      mergedImmune = immuneUntilAwaitOwners.intersection(
        other.immuneUntilAwaitOwners,
      );
    }
    final Map<String, String> mergedAliases = <String, String>{};
    for (final MapEntry<String, String> e in aliases.entries) {
      if (other.aliases[e.key] == e.value) {
        mergedAliases[e.key] = e.value;
      }
    }
    return _FlowState(
      sawAwait: mergedSawAwait,
      guardedOwners: mergedGuarded,
      immuneUntilAwaitOwners: mergedImmune,
      aliases: mergedAliases,
    );
  }
}

class _FlowOutcome {
  const _FlowOutcome({
    this.normal,
    this.breaks = const <String?, _FlowState>{},
    this.continues = const <String?, _FlowState>{},
  });

  factory _FlowOutcome.normalOnly(_FlowState? state) =>
      _FlowOutcome(normal: state);

  final _FlowState? normal;
  final Map<String?, _FlowState> breaks;
  final Map<String?, _FlowState> continues;
}

_FlowState? _joinNullable(_FlowState? a, _FlowState? b) {
  if (a == null) {
    return b;
  }
  if (b == null) {
    return a;
  }
  return a.join(b);
}

_FlowState? _joinAllNullable(Iterable<_FlowState?> states) {
  _FlowState? acc;
  for (final _FlowState? s in states) {
    acc = _joinNullable(acc, s);
  }
  return acc;
}

Map<String?, _FlowState> _mergeLabelMaps(
  Map<String?, _FlowState> a,
  Map<String?, _FlowState> b,
) {
  if (a.isEmpty) {
    return b;
  }
  if (b.isEmpty) {
    return a;
  }
  final Map<String?, _FlowState> result = Map<String?, _FlowState>.from(a);
  for (final MapEntry<String?, _FlowState> entry in b.entries) {
    result[entry.key] = _joinNullable(result[entry.key], entry.value)!;
  }
  return result;
}

class _TryScope {
  _TryScope(this.entryState);

  final _FlowState entryState;
  _FlowState? catchEntry;
  _FlowState? abruptExitState;
  bool insideCatch = false;
  _FlowState? uncaughtCatchExit;

  void recordPostAwait(_FlowState current) {
    final _FlowState next = _FlowState(
      sawAwait: true,
      aliases: current.aliases,
    );
    if (insideCatch) {
      uncaughtCatchExit = _joinNullable(uncaughtCatchExit, next);
    } else {
      catchEntry = _joinNullable(catchEntry, next);
    }
  }

  void recordAbrupt(_FlowState state) {
    abruptExitState = _joinNullable(abruptExitState, state);
  }
}

class _OwnerRegistry {
  final Map<Element, String> _elementIds = Map<Element, String>.identity();
  int _nextElementId = 0;
  int _nextScopeId = 0;

  String elementKey(Element el) =>
      _elementIds.putIfAbsent(el, () => 'el#${++_nextElementId}');

  String nextScopeId() => 's#${++_nextScopeId}';
}

String _contextRolePrefix(String raw) {
  final String s = raw.startsWith('_') ? raw.substring(1) : raw;
  final String lower = s.toLowerCase();
  if (lower == 'context' || lower == 'ctx') {
    return '';
  }
  if (lower.endsWith('context') && lower.length > 7) {
    return lower.substring(0, lower.length - 7);
  }
  if (lower.endsWith('ctx') && lower.length > 3) {
    return lower.substring(0, lower.length - 3);
  }
  if (lower.startsWith('context') && lower.length > 7) {
    return lower.substring(7);
  }
  return lower;
}

String _refRolePrefix(String raw) {
  final String s = raw.startsWith('_') ? raw.substring(1) : raw;
  final String lower = s.toLowerCase();
  if (lower == 'ref' || lower == 'widgetref') {
    return '';
  }
  if (lower.endsWith('ref') && lower.length > 3) {
    return lower.substring(0, lower.length - 3);
  }
  if (lower.startsWith('ref') && lower.length > 3) {
    return lower.substring(3);
  }
  return lower;
}

bool _looksLikeBuildContextParam(FormalParameter param) =>
    _isBuildContextTypeAnnotation(param.type);

bool _isBuildContextTypeAnnotation(TypeAnnotation? type) {
  if (type is NamedType) {
    return type.name.lexeme == 'BuildContext';
  }
  return false;
}

class _RefScope {
  _RefScope({
    this.parent,
    this.isConsumerStateHost = false,
    Set<String>? instanceRefFields,
    Set<String>? forwardedHandles,
    _OwnerRegistry? registry,
  }) : registry = registry ?? parent?.registry ?? _OwnerRegistry(),
       scopeId = (registry ?? parent?.registry ?? _OwnerRegistry())
           .nextScopeId(),
       instanceRefFields =
           instanceRefFields ?? parent?.instanceRefFields ?? const <String>{},
       forwardedHandles =
           forwardedHandles ?? parent?.forwardedHandles ?? const <String>{};

  final _RefScope? parent;
  final _OwnerRegistry registry;
  final String scopeId;
  final bool isConsumerStateHost;
  final Set<String> instanceRefFields;

  /// The getters among `ref`, `mounted` and `context` that forward one final
  /// field's handles, so they share [_forwardOwner] (tyne-chat/tyne#1229).
  final Set<String> forwardedHandles;

  /// Getters and methods of the class this scope belongs to whose body reads
  /// one of its refs, directly or through another such member, by name
  /// (tyne-chat/tyne#1254). Filled when the class is entered; see
  /// [lookupRefMember].
  final Map<String, _RefMember> refMembers = <String, _RefMember>{};

  final Set<Element> _trackedElements = <Element>{};
  final Set<Element> _blockedElements = <Element>{};
  final Set<String> _trackedNames = <String>{};
  final Set<String> _blockedNames = <String>{};
  final Map<Element, String> _elementOwners = Map<Element, String>.identity();
  final Map<String, String> _nameOwners = <String, String>{};

  _RefScope child({
    bool? isConsumerStateHost,
    Set<String>? instanceRefFields,
    Set<String>? forwardedHandles,
  }) => _RefScope(
    parent: this,
    isConsumerStateHost: isConsumerStateHost ?? this.isConsumerStateHost,
    instanceRefFields: instanceRefFields ?? this.instanceRefFields,
    forwardedHandles: forwardedHandles ?? this.forwardedHandles,
    registry: registry,
  );

  List<String> trackParameters(FormalParameterList? paramList) {
    final NodeList<FormalParameter>? params = paramList?.parameters;
    if (params == null || params.isEmpty) {
      return const <String>[];
    }
    final List<({FormalParameter param, String name, String ownerKey})>
    refInfos = <({FormalParameter param, String name, String ownerKey})>[];
    final List<
      ({FormalParameter param, String name, FormalParameterElement? el})
    >
    ctxInfos =
        <({FormalParameter param, String name, FormalParameterElement? el})>[];

    for (final FormalParameter param in params) {
      final String? name = param.name?.lexeme;
      if (name == null) {
        continue;
      }
      final FormalParameterElement? el = param.declaredFragment?.element;
      bool trackedAsRef = false;
      if (el != null) {
        if (isResolvedWidgetRefType(el.type)) {
          _trackedElements.add(el);
          final String key = registry.elementKey(el);
          _elementOwners[el] = key;
          refInfos.add((param: param, name: name, ownerKey: key));
          trackedAsRef = true;
        } else if (isResolvedBuildContextType(el.type)) {
          _blockedElements.add(el);
          ctxInfos.add((param: param, name: name, el: el));
          continue;
        } else if (el.type is! DynamicType && el.type is! InvalidType) {
          _blockedElements.add(el);
          _blockedNames.add(name);
          continue;
        }
      }
      if (!trackedAsRef) {
        if (_looksLikeWidgetRefParam(param)) {
          _trackedNames.add(name);
          final String key = '$scopeId:$name';
          _nameOwners[name] = key;
          refInfos.add((param: param, name: name, ownerKey: key));
        } else if (_looksLikeBuildContextParam(param)) {
          _blockedNames.add(name);
          ctxInfos.add((param: param, name: name, el: el));
        } else if (_hasExplicitNonWidgetRefAnnotation(param)) {
          _blockedNames.add(name);
        }
      }
    }

    for (final ctx in ctxInfos) {
      final String cp = _contextRolePrefix(ctx.name);
      String? linkedOwner;
      if (ctxInfos.length == 1 && refInfos.length == 1) {
        final refInfo = refInfos.single;
        final String rp = _refRolePrefix(refInfo.name);
        if (cp == rp) {
          linkedOwner = refInfo.ownerKey;
        }
      } else if (ctxInfos.length == 1 &&
          refInfos.isEmpty &&
          isConsumerStateHost &&
          cp.isEmpty) {
        linkedOwner = 'state:this';
      } else if (cp.isNotEmpty) {
        final List<String> matches = <String>[
          for (final r in refInfos)
            if (_refRolePrefix(r.name) == cp) r.ownerKey,
        ];
        if (matches.length == 1) {
          linkedOwner = matches.single;
        }
      }
      final String ctxKey =
          linkedOwner ??
          (ctx.el != null
              ? 'ctx:${registry.elementKey(ctx.el!)}'
              : 'ctx:$scopeId:${ctx.name}');
      if (ctx.el != null) {
        _elementOwners[ctx.el!] = ctxKey;
      }
      _nameOwners[ctx.name] = ctxKey;
    }

    return <String>[for (final r in refInfos) r.ownerKey];
  }

  String? trackVariable(
    VariableDeclaration decl, {
    required bool initializerIsRef,
    String? initializerOwner,
  }) {
    final String name = decl.name.lexeme;
    final Element? el = decl.declaredFragment?.element;
    // A final local copy of the host's own context (`final BuildContext
    // context = this.context;`) is the same element, so its `mounted` guards
    // the host's ref (tyne-chat/tyne#1229).
    final AstNode? declList = decl.parent;
    final String? hostContextOwner =
        declList is VariableDeclarationList &&
            declList.isFinal &&
            (initializerOwner == 'state:this' ||
                initializerOwner == _forwardOwner)
        ? initializerOwner
        : null;
    if (el is VariableElement) {
      if (isResolvedWidgetRefType(el.type)) {
        _trackedElements.add(el);
        final String key = registry.elementKey(el);
        _elementOwners[el] = key;
        return key;
      }
      if (el.type is! DynamicType && el.type is! InvalidType) {
        _blockedElements.add(el);
        _blockedNames.add(name);
        if (isResolvedBuildContextType(el.type)) {
          _elementOwners[el] =
              hostContextOwner ?? 'ctx:${registry.elementKey(el)}';
        }
        return null;
      }
    }
    final AstNode? list = decl.parent;
    final TypeAnnotation? typeAnn = list is VariableDeclarationList
        ? list.type
        : null;
    if (typeAnn != null) {
      if (_isWidgetRefTypeAnnotation(typeAnn)) {
        _trackedNames.add(name);
        final String key = '$scopeId:$name';
        _nameOwners[name] = key;
        return key;
      }
      _blockedNames.add(name);
      if (_isBuildContextTypeAnnotation(typeAnn)) {
        _nameOwners[name] = hostContextOwner ?? 'ctx:$scopeId:$name';
      }
      return null;
    }
    if (initializerIsRef) {
      _trackedNames.add(name);
      final String key = '$scopeId:$name';
      _nameOwners[name] = key;
      return key;
    }
    _blockedNames.add(name);
    return null;
  }

  /// The member [name] of the enclosing class that reads a ref, if any.
  _RefMember? lookupRefMember(String name) =>
      refMembers[name] ?? parent?.lookupRefMember(name);

  bool isTrackedElement(Element? el) {
    if (el == null) {
      return false;
    }
    if (_blockedElements.contains(el)) {
      return false;
    }
    if (_trackedElements.contains(el)) {
      return true;
    }
    return parent?.isTrackedElement(el) ?? false;
  }

  bool isBlockedName(String name) {
    if (_trackedNames.contains(name)) {
      return false;
    }
    if (_blockedNames.contains(name)) {
      return true;
    }
    return parent?.isBlockedName(name) ?? false;
  }

  String? lookupElementOwner(Element? el) {
    if (el == null) {
      return null;
    }
    return _elementOwners[el] ?? parent?.lookupElementOwner(el);
  }

  String? lookupNameOwner(String name) {
    final String? direct = _nameOwners[name];
    if (direct != null) {
      return direct;
    }
    if (_blockedNames.contains(name)) {
      return null;
    }
    return parent?.lookupNameOwner(name);
  }

  bool isTrackedName(String name) {
    if (_blockedNames.contains(name)) {
      return false;
    }
    if (_trackedNames.contains(name)) {
      return true;
    }
    if (instanceRefFields.contains(name) ||
        (isConsumerStateHost && name == 'ref')) {
      return true;
    }
    if (parent != null) {
      return parent!.isTrackedName(name);
    }
    return false;
  }

  bool isTrackedIdentifier(SimpleIdentifier id) {
    final DartType? type = id.staticType;
    if (type != null && type is! InvalidType && type is! DynamicType) {
      return isResolvedWidgetRefType(type);
    }
    final Element? el = id.element;
    if (el != null) {
      if (isTrackedElement(el)) {
        return true;
      }
      if (el is PropertyAccessorElement &&
          isResolvedWidgetRefType(el.returnType)) {
        return true;
      }
      if (el is VariableElement && isResolvedWidgetRefType(el.type)) {
        return true;
      }
      if (el is VariableElement &&
          el.type is! DynamicType &&
          el.type is! InvalidType) {
        return false;
      }
    }
    return isTrackedName(id.name);
  }

  String? ownerKeyForIdentifier(SimpleIdentifier id) {
    final Element? el = id.element;
    if (el != null) {
      final String? elOwner = lookupElementOwner(el);
      if (elOwner != null) {
        return elOwner;
      }
      if (_blockedElements.contains(el)) {
        return null;
      }
      if (el is PropertyAccessorElement &&
          el.enclosingElement is InterfaceElement) {
        final String n = id.name;
        if (isConsumerStateHost &&
            (n == 'ref' ||
                n == 'context' ||
                n == 'mounted' ||
                instanceRefFields.contains(n))) {
          return 'state:this';
        }
        if (forwardedHandles.contains(n)) {
          return _forwardOwner;
        }
        if (instanceRefFields.contains(n)) {
          return 'field:$n';
        }
        return 'el:${registry.elementKey(el)}';
      }
    }
    final String name = id.name;
    final String? nameOwner = lookupNameOwner(name);
    if (nameOwner != null) {
      return nameOwner;
    }
    if (!isBlockedName(name)) {
      if (isConsumerStateHost &&
          (name == 'ref' ||
              name == 'context' ||
              name == 'mounted' ||
              instanceRefFields.contains(name))) {
        return 'state:this';
      }
      if (forwardedHandles.contains(name)) {
        return _forwardOwner;
      }
      if (instanceRefFields.contains(name)) {
        return 'field:$name';
      }
    }
    if (isTrackedIdentifier(id)) {
      return el != null ? registry.elementKey(el) : '$scopeId:$name';
    }
    return null;
  }

  String? ownerKeyForExpression(Expression expr) {
    final Expression unwrapped = _unwrapValueExpression(expr);
    if (unwrapped is SimpleIdentifier) {
      return ownerKeyForIdentifier(unwrapped);
    }
    if (unwrapped is PrefixedIdentifier) {
      if (unwrapped.prefix.name == 'this' || unwrapped.prefix.name == 'self') {
        final String name = unwrapped.identifier.name;
        if (isConsumerStateHost &&
            (name == 'ref' ||
                name == 'context' ||
                name == 'mounted' ||
                instanceRefFields.contains(name))) {
          return 'state:this';
        }
        if (forwardedHandles.contains(name)) {
          return _forwardOwner;
        }
        if (instanceRefFields.contains(name)) {
          return 'field:$name';
        }
      }
      if (unwrapped.identifier.name == 'context') {
        final String? prefixOwner = ownerKeyForIdentifier(unwrapped.prefix);
        if (prefixOwner != null) {
          return prefixOwner;
        }
      }
      if (isWidgetRefExpression(unwrapped)) {
        final Element? el = unwrapped.identifier.element;
        return el != null
            ? registry.elementKey(el)
            : 'expr:${unwrapped.toSource()}';
      }
    }
    if (unwrapped is PropertyAccess) {
      final Expression? target = unwrapped.target;
      if (target == null || target is ThisExpression) {
        final String prop = unwrapped.propertyName.name;
        if (isConsumerStateHost &&
            (prop == 'ref' ||
                prop == 'context' ||
                prop == 'mounted' ||
                instanceRefFields.contains(prop))) {
          return 'state:this';
        }
        if (forwardedHandles.contains(prop)) {
          return _forwardOwner;
        }
        if (instanceRefFields.contains(prop)) {
          return 'field:$prop';
        }
      }
      if (unwrapped.propertyName.name == 'context' && target != null) {
        final String? targetOwner = ownerKeyForExpression(target);
        if (targetOwner != null) {
          return targetOwner;
        }
      }
      if (isWidgetRefExpression(unwrapped)) {
        final Element? el = unwrapped.propertyName.element;
        return el != null
            ? registry.elementKey(el)
            : 'expr:${unwrapped.toSource()}';
      }
    }
    return null;
  }

  bool isWidgetRefExpression(Expression expr) {
    final Expression unwrapped = _unwrapValueExpression(expr);
    final DartType? type = unwrapped.staticType;
    if (type != null && type is! InvalidType && type is! DynamicType) {
      return isResolvedWidgetRefType(type);
    }
    if (unwrapped is SimpleIdentifier) {
      return isTrackedIdentifier(unwrapped);
    }
    if (unwrapped is PrefixedIdentifier) {
      if (unwrapped.identifier.name == 'container' ||
          unwrapped.identifier.name == 'context' ||
          unwrapped.identifier.name == 'mounted') {
        return false;
      }
      if (instanceRefFields.contains(unwrapped.identifier.name) ||
          (isConsumerStateHost && unwrapped.identifier.name == 'ref')) {
        return unwrapped.prefix.name == 'this' ||
            unwrapped.prefix.name == 'self';
      }
    }
    if (unwrapped is PropertyAccess) {
      if (unwrapped.propertyName.name == 'container' ||
          unwrapped.propertyName.name == 'context' ||
          unwrapped.propertyName.name == 'mounted') {
        return false;
      }
      if (unwrapped.target is ThisExpression) {
        final String prop = unwrapped.propertyName.name;
        return instanceRefFields.contains(prop) ||
            (isConsumerStateHost && prop == 'ref');
      }
    }
    return false;
  }
}

/// A getter or method that reads a ref of its class when it runs: calling it
/// after an `await` reads that ref there (tyne-chat/tyne#1254).
class _RefMember {
  const _RefMember({
    required this.owner,
    required this.refName,
    required this.isGetter,
  });

  /// The owner key of the ref it reads, as a direct read would have.
  final String? owner;

  /// The ref's name as written in the member (`_ref`, `ref`).
  final String refName;
  final bool isGetter;
}

/// A read that the probe of a member body would have reported.
class _ProbeHit {
  const _ProbeHit(this.node, this.refName, this.owner);

  final AstNode node;
  final String refName;
  final String? owner;
}

bool _looksLikeWidgetRefParam(FormalParameter param) =>
    _isWidgetRefTypeAnnotation(param.type);

bool _hasExplicitNonWidgetRefAnnotation(FormalParameter param) =>
    param.type != null && !_isWidgetRefTypeAnnotation(param.type);

bool _isWidgetRefTypeAnnotation(TypeAnnotation? type) {
  if (type is NamedType) {
    return type.name.lexeme == 'WidgetRef';
  }
  return false;
}

Expression _unwrapParens(Expression expr) {
  Expression cur = expr;
  while (cur is ParenthesizedExpression) {
    cur = cur.expression;
  }
  return cur;
}

Expression _unwrapValueExpression(Expression expr) {
  Expression cur = expr;
  while (true) {
    if (cur is ParenthesizedExpression) {
      cur = cur.expression;
    } else if (cur is PostfixExpression &&
        cur.operator.type == TokenType.BANG) {
      cur = cur.operand;
    } else if (cur is AsExpression) {
      cur = cur.expression;
    } else {
      break;
    }
  }
  return cur;
}

class _AsyncRefPassRunner extends RecursiveAstVisitor<void> {
  _AsyncRefPassRunner(this.ir, this.lineInfo, this.emit);

  final DartFileIR ir;
  final LineInfo lineInfo;
  final AsyncRefEmit emit;

  final List<String> _enclosingStack = <String>[];
  final Set<String> _consumerStateClassNames = <String>{};
  final Map<String, Set<String>> _forwardingClassHandles =
      <String, Set<String>>{};
  _RefScope _scope = _RefScope();
  final Set<String> _reportedKeys = <String>{};

  /// While a member body is probed for ref reads ([_probeMember]), what it
  /// would report goes here instead of out.
  List<_ProbeHit>? _probeHits;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    _consumerStateClassNames.clear();
    _forwardingClassHandles.clear();
    for (final CompilationUnitMember member in node.declarations) {
      if (member is ClassDeclaration && member.body is BlockClassBody) {
        final Set<String> handles = _collectForwardedHandles(
          (member.body as BlockClassBody).members,
        );
        if (handles.isNotEmpty) {
          _forwardingClassHandles[member.namePart.typeName.lexeme] = handles;
        }
      }
      if (member is ClassDeclaration &&
          _extendsOrMixesConsumerState(
            extendsType: member.extendsClause?.superclass,
            withTypes: member.withClause?.mixinTypes,
            declaredType: member.declaredFragment?.element.thisType,
          )) {
        _consumerStateClassNames.add(member.namePart.typeName.lexeme);
      }
    }
    super.visitCompilationUnit(node);
  }

  String get _currentEnclosing =>
      _enclosingStack.isEmpty ? '<top-level>' : _enclosingStack.join('.');

  void _withContainerScope(
    String? name,
    bool isConsumerStateHost,
    Set<String> refFields,
    void Function() body, {
    Set<String> forwardedHandles = const <String>{},
    NodeList<ClassMember>? members,
  }) {
    final _RefScope prevScope = _scope;
    _scope = _scope.child(
      isConsumerStateHost: isConsumerStateHost,
      instanceRefFields: <String>{...prevScope.instanceRefFields, ...refFields},
      forwardedHandles: forwardedHandles,
    );
    if (name != null) {
      _enclosingStack.add(name);
    }
    try {
      if (members != null) {
        _collectRefMembers(members);
      }
      body();
    } finally {
      if (name != null) {
        _enclosingStack.removeLast();
      }
      _scope = prevScope;
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _checkHandleHolderConstruction(node);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _checkHandleHolderConstruction(node);
    super.visitMethodInvocation(node);
  }

  /// A handle holder ([_collectHolderHandles]) trusts its `mounted` to guard
  /// its `ref`, so the closures it is built with must return the `ref`,
  /// `mounted` and `context` (when given) of one owner (tyne-chat/tyne#1229).
  void _checkHandleHolderConstruction(Expression node) {
    if (_probeHits != null) {
      return;
    }
    final ArgumentList args;
    final String type;
    final ConstructorElement? ctor;
    if (node is InstanceCreationExpression) {
      args = node.argumentList;
      type = node.constructorName.type.name.lexeme;
      ctor = node.constructorName.element;
    } else if (node is MethodInvocation &&
        node.methodName.element == null &&
        node.methodName.name.startsWith(RegExp('[A-Z]'))) {
      // Unresolved, `Holder(...)` parses as a call: judge it by its arguments.
      args = node.argumentList;
      type = node.methodName.name;
      ctor = null;
    } else {
      return;
    }
    final Map<String, NamedArgument> handles = <String, NamedArgument>{
      for (final Argument arg in args.arguments)
        if (arg is NamedArgument &&
            (arg.name.lexeme == 'ref' ||
                arg.name.lexeme == 'mounted' ||
                arg.name.lexeme == 'context'))
          arg.name.lexeme: arg,
    };
    final NamedArgument? refArg = handles['ref'];
    final NamedArgument? mountedArg = handles['mounted'];
    if (refArg == null || mountedArg == null) {
      return;
    }
    final List<FormalParameterElement>? ctorParams = ctor?.formalParameters;
    if (ctorParams != null) {
      bool fieldFormal(String label) => ctorParams.any(
        (FormalParameterElement p) =>
            p is FieldFormalParameterElement &&
            p.isNamed &&
            (p.name == label || p.name == '_$label'),
      );
      if (!fieldFormal('ref') || !fieldFormal('mounted')) {
        return;
      }
    }
    final _CfgAsyncBodyAnalyzer probe = _CfgAsyncBodyAnalyzer(
      this,
      _scope,
      isAsyncStar: false,
    );
    final String? refOwner = _thunkOwner(
      refArg.argumentExpression,
      (Expression e) => _scope.isWidgetRefExpression(e)
          ? _scope.ownerKeyForExpression(e)
          : null,
    );
    final String? mountedOwner = _thunkOwner(
      mountedArg.argumentExpression,
      probe._mountedOwnerKey,
    );
    final NamedArgument? contextArg = handles['context'];
    final String? contextOwner = contextArg == null
        ? refOwner
        : _thunkOwner(
            contextArg.argumentExpression,
            _scope.ownerKeyForExpression,
          );
    if (refOwner != null &&
        mountedOwner == refOwner &&
        contextOwner == refOwner) {
      return;
    }
    final CharacterLocation loc = lineInfo.getLocation(mountedArg.offset);
    if (!_reportedKeys.add('${loc.lineNumber}:${loc.columnNumber}:holder')) {
      return;
    }
    final String msg =
        "'$type' gets its ref, mounted and context from different owners, "
        'so its mounted does not guard its ref';
    final String enclosing = _currentEnclosing;
    emit(
      linter: _kLinter,
      rule: _kRule,
      line: loc.lineNumber,
      col: loc.columnNumber,
      message: msg,
      formatted:
          '${ir.sourceUnit.file}:${loc.lineNumber}:${loc.columnNumber}: '
          '[$_kRule] $msg ($enclosing)',
      ignoreKinds: _kIgnoreKinds,
      enclosing: enclosing,
      symbol: type,
      target: type,
    );
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final ClassBody body = node.body;
    final Set<String> refFields = body is BlockClassBody
        ? _collectMemberRefFields(body.members)
        : <String>{};
    final bool isConsumer = _extendsOrMixesConsumerState(
      extendsType: node.extendsClause?.superclass,
      withTypes: node.withClause?.mixinTypes,
      declaredType: node.declaredFragment?.element.thisType,
    );
    _withContainerScope(
      node.namePart.typeName.lexeme,
      isConsumer,
      refFields,
      () => super.visitClassDeclaration(node),
      forwardedHandles: body is BlockClassBody && !isConsumer
          ? _collectForwardedHandles(body.members)
          : const <String>{},
      members: body is BlockClassBody ? body.members : null,
    );
  }

  @override
  void visitMixinDeclaration(MixinDeclaration node) {
    final ClassBody body = node.body;
    final Set<String> refFields = body is BlockClassBody
        ? _collectMemberRefFields(body.members)
        : <String>{};
    final bool isConsumer = _extendsOrMixesConsumerState(
      onTypes: node.onClause?.superclassConstraints,
      declaredType: node.declaredFragment?.element.thisType,
    );
    _withContainerScope(
      node.name.lexeme,
      isConsumer,
      refFields,
      () => super.visitMixinDeclaration(node),
      forwardedHandles: body is BlockClassBody && !isConsumer
          ? _collectForwardedHandles(body.members)
          : const <String>{},
      members: body is BlockClassBody ? body.members : null,
    );
  }

  @override
  void visitExtensionDeclaration(ExtensionDeclaration node) {
    final ClassBody body = node.body;
    final Set<String> refFields = body is BlockClassBody
        ? _collectMemberRefFields(body.members)
        : <String>{};
    final DartType? extendedType =
        node.declaredFragment?.element.extendedType ??
        node.onClause?.extendedType.type;
    final NamedType? onNamedType = node.onClause?.extendedType is NamedType
        ? node.onClause!.extendedType as NamedType
        : null;
    final bool isConsumer =
        _extendsOrMixesConsumerState(
          extendsType: onNamedType,
          declaredType: extendedType is InterfaceType ? extendedType : null,
        ) ||
        (onNamedType != null &&
            _consumerStateClassNames.contains(onNamedType.name.lexeme));
    _withContainerScope(
      node.name?.lexeme ?? '<extension>',
      isConsumer,
      refFields,
      () => super.visitExtensionDeclaration(node),
      forwardedHandles: !isConsumer && onNamedType != null
          ? _forwardingClassHandles[onNamedType.name.lexeme] ?? const <String>{}
          : const <String>{},
      members: body is BlockClassBody ? body.members : null,
    );
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    final String name = node.name.lexeme;
    _enclosingStack.add(name);
    final _RefScope prevScope = _scope;
    _scope = _scope.child();
    _scope.trackParameters(node.parameters);
    try {
      if (_isAsyncBody(node.body)) {
        _analyzeAsyncFunctionBody(node.body);
      } else {
        super.visitMethodDeclaration(node);
      }
    } finally {
      _scope = prevScope;
      _enclosingStack.removeLast();
    }
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    final String name = node.name.lexeme;
    _enclosingStack.add(name);
    final _RefScope prevScope = _scope;
    _scope = _scope.child();
    final FunctionExpression expr = node.functionExpression;
    _scope.trackParameters(expr.parameters);
    try {
      if (_isAsyncBody(expr.body)) {
        _analyzeAsyncFunctionBody(expr.body);
      } else {
        super.visitFunctionDeclaration(node);
      }
    } finally {
      _scope = prevScope;
      _enclosingStack.removeLast();
    }
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    if (node.parent is FunctionDeclaration) {
      super.visitFunctionExpression(node);
      return;
    }
    final _RefScope prevScope = _scope;
    _scope = _scope.child();
    _scope.trackParameters(node.parameters);
    try {
      if (_isAsyncBody(node.body)) {
        _analyzeAsyncFunctionBody(node.body);
      } else {
        super.visitFunctionExpression(node);
      }
    } finally {
      _scope = prevScope;
    }
  }

  void _analyzeAsyncFunctionBody(FunctionBody body) {
    body.accept(_HolderConstructionScan(this));
    _CfgAsyncBodyAnalyzer(
      this,
      _scope,
      isAsyncStar: body.star != null,
    ).runBody(body);
  }

  void _reportUnsafeRef(
    AstNode node,
    String refName, {
    String? owner,
    String? via,
  }) {
    final List<_ProbeHit>? probeHits = _probeHits;
    if (probeHits != null) {
      probeHits.add(_ProbeHit(node, refName, owner));
      return;
    }
    final CharacterLocation loc = lineInfo.getLocation(node.offset);
    final String key = '${loc.lineNumber}:${loc.columnNumber}:$refName';
    if (!_reportedKeys.add(key)) {
      return;
    }
    final String msg = via == null
        ? "WidgetRef '$refName' used across an async gap without a mounted check"
        : "WidgetRef '$refName' used across an async gap without a mounted "
              "check, through '$via'";
    final String enclosing = _currentEnclosing;
    final String formatted =
        '${ir.sourceUnit.file}:${loc.lineNumber}:${loc.columnNumber}: '
        '[$_kRule] $msg ($enclosing)';
    emit(
      linter: _kLinter,
      rule: _kRule,
      line: loc.lineNumber,
      col: loc.columnNumber,
      message: msg,
      formatted: formatted,
      ignoreKinds: _kIgnoreKinds,
      enclosing: enclosing,
      symbol: via ?? refName,
      target: refName,
    );
  }

  /// Finds the getters and methods of the class just entered whose body reads
  /// one of its refs when it runs, and records them in the class's scope
  /// (tyne-chat/tyne#1254). Each member body is probed as if it ran after an
  /// `await`; a read it would report there, of a ref that is not its own
  /// parameter or local, makes the member a ref reader. Members that call one
  /// count too, found again until nothing changes. Only classes with a ref of
  /// their own (a `ConsumerState`, a `WidgetRef` field or getter, forwarded
  /// handles) are probed.
  void _collectRefMembers(NodeList<ClassMember> members) {
    final _RefScope classScope = _scope;
    if (!classScope.isConsumerStateHost &&
        classScope.instanceRefFields.isEmpty &&
        classScope.forwardedHandles.isEmpty) {
      return;
    }
    final List<MethodDeclaration> candidates = <MethodDeclaration>[
      for (final ClassMember m in members)
        if (m is MethodDeclaration &&
            !m.isStatic &&
            !m.isSetter &&
            !m.isOperator &&
            m.body is! EmptyFunctionBody &&
            m.body is! NativeFunctionBody &&
            m.body.star == null &&
            !_kHandleNames.contains(m.name.lexeme) &&
            !classScope.instanceRefFields.contains(m.name.lexeme))
          m,
    ];
    bool changed = true;
    while (changed) {
      changed = false;
      for (final MethodDeclaration m in candidates) {
        final String name = m.name.lexeme;
        if (classScope.refMembers.containsKey(name)) {
          continue;
        }
        final _RefMember? found = _probeMember(m, classScope);
        if (found != null) {
          classScope.refMembers[name] = found;
          changed = true;
        }
      }
    }
  }

  _RefMember? _probeMember(MethodDeclaration m, _RefScope classScope) {
    final List<_ProbeHit> hits = <_ProbeHit>[];
    final List<_ProbeHit>? prevHits = _probeHits;
    final _RefScope prevScope = _scope;
    final _RefScope memberScope = classScope.child()
      ..trackParameters(m.parameters);
    _probeHits = hits;
    _scope = memberScope;
    try {
      _CfgAsyncBodyAnalyzer(
        this,
        memberScope,
        isAsyncStar: false,
      ).runBody(m.body, initialEntry: const _FlowState(sawAwait: true));
    } finally {
      _probeHits = prevHits;
      _scope = prevScope;
    }
    // An async member runs synchronously only up to its first `await`; a read
    // after that is its own gap, which the member's own analysis reports.
    final int limit = _isAsyncBody(m.body)
        ? _firstAwaitOffset(m.body)
        : m.body.end;
    final Set<String> locals = _declaredLocalNames(m);
    _ProbeHit? first;
    for (final _ProbeHit hit in hits) {
      if (hit.node.offset >= limit || _rootIsLocal(hit.node, locals)) {
        continue;
      }
      if (first == null || hit.node.offset < first.node.offset) {
        first = hit;
      }
    }
    if (first == null) {
      return null;
    }
    return _RefMember(
      owner: first.owner,
      refName: first.refName,
      isGetter: m.isGetter,
    );
  }
}

const Set<String> _kHandleNames = <String>{'ref', 'context', 'mounted'};

/// Where the first `await` (or `await for`) of [body] starts, outside nested
/// functions; the end of [body] when it has none.
int _firstAwaitOffset(FunctionBody body) {
  final _FirstAwaitFinder finder = _FirstAwaitFinder(body.end);
  body.visitChildren(finder);
  return finder.offset;
}

class _FirstAwaitFinder extends RecursiveAstVisitor<void> {
  _FirstAwaitFinder(this.offset);

  int offset;

  void _note(AstNode node) {
    if (node.offset < offset) {
      offset = node.offset;
    }
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitAwaitExpression(AwaitExpression node) {
    _note(node);
    super.visitAwaitExpression(node);
  }

  @override
  void visitForStatement(ForStatement node) {
    if (node.awaitKeyword != null) {
      _note(node);
    }
    super.visitForStatement(node);
  }

  @override
  void visitForElement(ForElement node) {
    if (node.awaitKeyword != null) {
      _note(node);
    }
    super.visitForElement(node);
  }
}

/// The names [m] declares for itself (parameters, locals, loop and catch
/// variables, local functions), for reads the analyzer could not resolve.
Set<String> _declaredLocalNames(MethodDeclaration m) {
  final _LocalNameCollector collector = _LocalNameCollector();
  m.parameters?.accept(collector);
  m.body.accept(collector);
  return collector.names;
}

class _LocalNameCollector extends RecursiveAstVisitor<void> {
  final Set<String> names = <String>{};

  @override
  void visitFormalParameterList(FormalParameterList node) {
    for (final FormalParameter p in node.parameters) {
      final Token? name = p.name;
      if (name != null) {
        names.add(name.lexeme);
      }
    }
    super.visitFormalParameterList(node);
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    names.add(node.name.lexeme);
    super.visitVariableDeclaration(node);
  }

  @override
  void visitDeclaredIdentifier(DeclaredIdentifier node) {
    names.add(node.name.lexeme);
    super.visitDeclaredIdentifier(node);
  }

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    names.add(node.name.lexeme);
    super.visitDeclaredVariablePattern(node);
  }

  @override
  void visitCatchClause(CatchClause node) {
    final CatchClauseParameter? e = node.exceptionParameter;
    final CatchClauseParameter? st = node.stackTraceParameter;
    if (e != null) {
      names.add(e.name.lexeme);
    }
    if (st != null) {
      names.add(st.name.lexeme);
    }
    super.visitCatchClause(node);
  }

  @override
  void visitFunctionDeclarationStatement(FunctionDeclarationStatement node) {
    names.add(node.functionDeclaration.name.lexeme);
    super.visitFunctionDeclarationStatement(node);
  }
}

/// Whether the read at [node] starts from a parameter or local of the member
/// being probed (`ref.read` with `ref` a parameter), not from the instance.
bool _rootIsLocal(AstNode node, Set<String> locals) {
  final SimpleIdentifier? root = _rootIdentifier(node);
  if (root == null) {
    return false;
  }
  final Element? el = root.element;
  if (el is LocalVariableElement ||
      el is FormalParameterElement ||
      el is LocalFunctionElement) {
    return true;
  }
  return el == null && locals.contains(root.name);
}

SimpleIdentifier? _rootIdentifier(AstNode node) {
  final AstNode n = node is Expression ? _unwrapParens(node) : node;
  if (n is SimpleIdentifier) {
    return n;
  }
  if (n is PrefixedIdentifier) {
    return n.prefix;
  }
  if (n is PropertyAccess) {
    final Expression? target = n.target;
    return target == null ? null : _rootIdentifier(target);
  }
  if (n is MethodInvocation) {
    final Expression? target = n.target;
    return target == null ? null : _rootIdentifier(target);
  }
  if (n is IndexExpression) {
    final Expression? target = n.target;
    return target == null ? null : _rootIdentifier(target);
  }
  return null;
}

/// Finds handle-holder constructions in an async body, which the runner's
/// own visitor does not walk (tyne-chat/tyne#1229).
class _HolderConstructionScan extends RecursiveAstVisitor<void> {
  _HolderConstructionScan(this.runner);

  final _AsyncRefPassRunner runner;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    runner._checkHandleHolderConstruction(node);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    runner._checkHandleHolderConstruction(node);
    super.visitMethodInvocation(node);
  }
}

class _CfgAsyncBodyAnalyzer {
  _CfgAsyncBodyAnalyzer(this.runner, this._scope, {required this.isAsyncStar});

  final _AsyncRefPassRunner runner;
  _RefScope _scope;
  final bool isAsyncStar;

  final List<_TryScope> _tryStack = <_TryScope>[];
  bool _suppressEmit = false;

  void runBody(
    FunctionBody body, {
    _FlowState initialEntry = _FlowState.clean,
  }) {
    if (body is BlockFunctionBody) {
      _execStatement(body.block, initialEntry);
    } else if (body is ExpressionFunctionBody) {
      _evalExpression(body.expression, initialEntry);
    }
  }

  void _notifyAwait(_FlowState current) {
    for (final _TryScope t in _tryStack) {
      t.recordPostAwait(current);
    }
  }

  void _notifyAbrupt(_FlowState state) {
    for (final _TryScope t in _tryStack) {
      t.recordAbrupt(state);
    }
  }

  T _withScope<T>(_RefScope newScope, T Function() fn) {
    final _RefScope prev = _scope;
    _scope = newScope;
    try {
      return fn();
    } finally {
      _scope = prev;
    }
  }

  T _withSuppress<T>(bool suppress, T Function() fn) {
    final bool prev = _suppressEmit;
    _suppressEmit = prev || suppress;
    try {
      return fn();
    } finally {
      _suppressEmit = prev;
    }
  }

  void _reportIfNeeded(
    AstNode node,
    String refName, {
    String? owner,
    String? via,
  }) {
    if (_suppressEmit) {
      return;
    }
    final String? probeOwner = runner._probeHits == null || owner != null
        ? owner
        : node is SimpleIdentifier
        ? _scope.ownerKeyForIdentifier(node)
        : node is Expression
        ? _scope.ownerKeyForExpression(node)
        : null;
    runner._reportUnsafeRef(node, refName, owner: probeOwner, via: via);
  }

  /// A read of a ref through a getter or method of the class that reads it
  /// ([_RefScope.refMembers], tyne-chat/tyne#1254): `_history` after an
  /// `await`, when its body reads `_ref`.
  void _checkRefMemberCall(
    SimpleIdentifier name,
    _FlowState entry, {
    required bool getter,
  }) {
    final _RefMember? member = _scope.lookupRefMember(name.name);
    if (member == null || member.isGetter != getter) {
      return;
    }
    final Element? el = name.element;
    if (el is LocalVariableElement ||
        el is FormalParameterElement ||
        el is LocalFunctionElement) {
      return;
    }
    if (!entry.isOwnerGuarded(member.owner)) {
      _reportIfNeeded(
        name,
        member.refName,
        owner: member.owner,
        via: name.name,
      );
    }
  }

  _FlowOutcome _execStatement(Statement stmt, _FlowState? entry) {
    if (entry == null) {
      return const _FlowOutcome();
    }

    if (stmt is Block) {
      return _withScope(_scope.child(), () {
        _FlowState? cur = entry;
        Map<String?, _FlowState> breaks = const <String?, _FlowState>{};
        Map<String?, _FlowState> continues = const <String?, _FlowState>{};
        for (final Statement s in stmt.statements) {
          if (cur == null) {
            break;
          }
          final _FlowOutcome out = _execStatement(s, cur);
          cur = out.normal;
          breaks = _mergeLabelMaps(breaks, out.breaks);
          continues = _mergeLabelMaps(continues, out.continues);
        }
        return _FlowOutcome(normal: cur, breaks: breaks, continues: continues);
      });
    }

    if (stmt is VariableDeclarationStatement) {
      _FlowState cur = entry;
      for (final VariableDeclaration v in stmt.variables.variables) {
        final Expression? init = v.initializer;
        bool initIsRef = false;
        String? rhsOwner;
        bool rhsIsNull = false;
        if (init != null) {
          cur = _evalExpression(init, cur) ?? _FlowState.clean;
          initIsRef = _scope.isWidgetRefExpression(init);
          final Expression unwrappedInit = _unwrapValueExpression(init);
          rhsIsNull = unwrappedInit is NullLiteral;
          if (unwrappedInit is SimpleIdentifier ||
              unwrappedInit is PrefixedIdentifier ||
              unwrappedInit is PropertyAccess) {
            rhsOwner = _scope.ownerKeyForExpression(unwrappedInit);
          }
        }
        final String? varOwner = _scope.trackVariable(
          v,
          initializerIsRef: initIsRef,
          initializerOwner: rhsOwner,
        );
        if (varOwner != null) {
          cur = cur.reassign(varOwner, rhsOwner, rhsIsNull: rhsIsNull);
        }
      }
      return _FlowOutcome.normalOnly(cur);
    }

    if (stmt is ExpressionStatement) {
      return _FlowOutcome.normalOnly(_evalExpression(stmt.expression, entry));
    }

    if (stmt is ReturnStatement) {
      final Expression? expr = stmt.expression;
      final _FlowState? after = expr != null
          ? _evalExpression(expr, entry)
          : entry;
      if (after != null) {
        _notifyAbrupt(after);
      }
      return const _FlowOutcome();
    }

    if (stmt is BreakStatement) {
      final String? label = stmt.label?.name.lexeme;
      return _FlowOutcome(breaks: <String?, _FlowState>{label: entry});
    }

    if (stmt is ContinueStatement) {
      final String? label = stmt.label?.name.lexeme;
      return _FlowOutcome(continues: <String?, _FlowState>{label: entry});
    }

    if (stmt is YieldStatement) {
      _FlowState cur = _evalExpression(stmt.expression, entry) ?? entry;
      if (isAsyncStar) {
        _notifyAwait(cur);
        cur = cur.afterAwait();
      }
      return _FlowOutcome.normalOnly(cur);
    }

    if (stmt is EmptyStatement) {
      return _FlowOutcome.normalOnly(entry);
    }

    if (stmt is AssertStatement) {
      final _FlowState afterCond =
          _evalExpression(stmt.condition, entry) ?? entry;
      final Expression? msg = stmt.message;
      final _FlowState afterMsg = msg != null
          ? (_evalExpression(msg, afterCond) ?? afterCond)
          : afterCond;
      return _FlowOutcome.normalOnly(afterMsg);
    }

    if (stmt is IfStatement) {
      final CaseClause? caseClause = stmt.caseClause;
      if (caseClause == null) {
        final ({_FlowState? ifFalse, _FlowState? ifTrue}) condRes =
            _evalCondition(stmt.expression, entry);
        final _FlowOutcome thenOut = _execStatement(
          stmt.thenStatement,
          condRes.ifTrue,
        );
        final Statement? elseStmt = stmt.elseStatement;
        final _FlowOutcome elseOut = elseStmt != null
            ? _execStatement(elseStmt, condRes.ifFalse)
            : _FlowOutcome.normalOnly(condRes.ifFalse);
        return _FlowOutcome(
          normal: _joinNullable(thenOut.normal, elseOut.normal),
          breaks: _mergeLabelMaps(thenOut.breaks, elseOut.breaks),
          continues: _mergeLabelMaps(thenOut.continues, elseOut.continues),
        );
      }
      final _FlowState cur = _evalExpression(stmt.expression, entry) ?? entry;
      final Expression? whenExpr =
          caseClause.guardedPattern.whenClause?.expression;
      _FlowState thenEntry = cur;
      _FlowState? elseEntry = cur;
      if (whenExpr != null) {
        final ({_FlowState? ifFalse, _FlowState? ifTrue}) condRes =
            _evalCondition(whenExpr, cur);
        thenEntry = condRes.ifTrue ?? cur;
        elseEntry = _joinNullable(cur, condRes.ifFalse);
      }
      final _FlowOutcome thenOut = _execStatement(
        stmt.thenStatement,
        thenEntry,
      );
      final Statement? elseStmt = stmt.elseStatement;
      final _FlowOutcome elseOut = elseStmt != null
          ? _execStatement(elseStmt, elseEntry)
          : _FlowOutcome.normalOnly(elseEntry);
      return _FlowOutcome(
        normal: _joinNullable(thenOut.normal, elseOut.normal),
        breaks: _mergeLabelMaps(thenOut.breaks, elseOut.breaks),
        continues: _mergeLabelMaps(thenOut.continues, elseOut.continues),
      );
    }

    if (stmt is WhileStatement) {
      return _execWhileLoop(stmt, entry);
    }

    if (stmt is DoStatement) {
      return _execDoLoop(stmt, entry);
    }

    if (stmt is ForStatement) {
      return _execForLoop(stmt, entry);
    }

    if (stmt is SwitchStatement) {
      return _execSwitchStatement(stmt, entry);
    }

    if (stmt is LabeledStatement) {
      final String label = stmt.labels.first.name.lexeme;
      final Statement inner = stmt.statement;
      if (inner is WhileStatement) {
        return _execWhileLoop(inner, entry, loopLabel: label);
      }
      if (inner is DoStatement) {
        return _execDoLoop(inner, entry, loopLabel: label);
      }
      if (inner is ForStatement) {
        return _execForLoop(inner, entry, loopLabel: label);
      }
      if (inner is SwitchStatement) {
        return _execSwitchStatement(inner, entry, switchLabel: label);
      }
      final _FlowOutcome out = _execStatement(inner, entry);
      final Map<String?, _FlowState> breaks = Map<String?, _FlowState>.from(
        out.breaks,
      );
      final _FlowState? labeledBreak = breaks.remove(label);
      return _FlowOutcome(
        normal: _joinNullable(out.normal, labeledBreak),
        breaks: breaks,
        continues: out.continues,
      );
    }

    if (stmt is TryStatement) {
      return _execTryStatement(stmt, entry);
    }

    if (stmt is FunctionDeclarationStatement) {
      _analyzeNestedFunctionDeclaration(stmt.functionDeclaration, entry);
      return _FlowOutcome.normalOnly(entry);
    }

    if (stmt is PatternVariableDeclarationStatement) {
      final _FlowState after =
          _evalExpression(stmt.declaration.expression, entry) ?? entry;
      return _FlowOutcome.normalOnly(after);
    }

    return _FlowOutcome.normalOnly(entry);
  }

  _FlowOutcome _execWhileLoop(
    WhileStatement stmt,
    _FlowState entry, {
    String? loopLabel,
  }) {
    // Pass 1 (silent): compute fixed-point header state across back-edge.
    _FlowState headerState = entry;
    _withSuppress(true, () {
      final ({_FlowState? ifFalse, _FlowState? ifTrue}) cond1 = _evalCondition(
        stmt.condition,
        headerState,
      );
      final _FlowOutcome body1 = _execStatement(stmt.body, cond1.ifTrue);
      final ({_FlowState? matched, Map<String?, _FlowState> remaining}) cont =
          _extractTarget(body1.continues, loopLabel);
      headerState = _joinAllNullable(<_FlowState?>[
        entry,
        body1.normal,
        cont.matched,
      ])!;
    });

    // Pass 2 (emitting): evaluate condition & body at converged header state.
    final ({_FlowState? ifFalse, _FlowState? ifTrue}) cond2 = _evalCondition(
      stmt.condition,
      headerState,
    );
    final _FlowOutcome body2 = _execStatement(stmt.body, cond2.ifTrue);
    final ({_FlowState? matched, Map<String?, _FlowState> remaining}) brk =
        _extractTarget(body2.breaks, loopLabel);
    final ({_FlowState? matched, Map<String?, _FlowState> remaining}) cont =
        _extractTarget(body2.continues, loopLabel);
    return _FlowOutcome(
      normal: _joinNullable(cond2.ifFalse, brk.matched),
      breaks: brk.remaining,
      continues: cont.remaining,
    );
  }

  _FlowOutcome _execDoLoop(
    DoStatement stmt,
    _FlowState entry, {
    String? loopLabel,
  }) {
    _FlowState loopStart = entry;
    _withSuppress(true, () {
      final _FlowOutcome body1 = _execStatement(stmt.body, loopStart);
      final ({_FlowState? matched, Map<String?, _FlowState> remaining}) cont =
          _extractTarget(body1.continues, loopLabel);
      final _FlowState? condEntry = _joinNullable(body1.normal, cont.matched);
      if (condEntry != null) {
        final ({_FlowState? ifFalse, _FlowState? ifTrue}) cond1 =
            _evalCondition(stmt.condition, condEntry);
        loopStart = _joinNullable(entry, cond1.ifTrue)!;
      }
    });

    final _FlowOutcome body2 = _execStatement(stmt.body, loopStart);
    final ({_FlowState? matched, Map<String?, _FlowState> remaining}) cont2 =
        _extractTarget(body2.continues, loopLabel);
    final ({_FlowState? matched, Map<String?, _FlowState> remaining}) brk2 =
        _extractTarget(body2.breaks, loopLabel);
    final _FlowState? condEntry2 = _joinNullable(body2.normal, cont2.matched);
    final _FlowState? falseExit = condEntry2 != null
        ? _evalCondition(stmt.condition, condEntry2).ifFalse
        : null;
    return _FlowOutcome(
      normal: _joinNullable(falseExit, brk2.matched),
      breaks: brk2.remaining,
      continues: cont2.remaining,
    );
  }

  _FlowOutcome _execForLoop(
    ForStatement stmt,
    _FlowState entry, {
    String? loopLabel,
  }) {
    return _withScope(_scope.child(), () {
      final ForLoopParts parts = stmt.forLoopParts;
      if (parts is ForParts) {
        _FlowState initState = entry;
        if (parts is ForPartsWithDeclarations) {
          for (final VariableDeclaration v in parts.variables.variables) {
            final Expression? init = v.initializer;
            bool initIsRef = false;
            String? rhsOwner;
            bool rhsIsNull = false;
            if (init != null) {
              initState = _evalExpression(init, initState) ?? initState;
              initIsRef = _scope.isWidgetRefExpression(init);
              final Expression unwrappedInit = _unwrapValueExpression(init);
              rhsIsNull = unwrappedInit is NullLiteral;
              if (unwrappedInit is SimpleIdentifier ||
                  unwrappedInit is PrefixedIdentifier ||
                  unwrappedInit is PropertyAccess) {
                rhsOwner = _scope.ownerKeyForExpression(unwrappedInit);
              }
            }
            final String? varOwner = _scope.trackVariable(
              v,
              initializerIsRef: initIsRef,
            );
            if (varOwner != null) {
              initState = initState.reassign(
                varOwner,
                rhsOwner,
                rhsIsNull: rhsIsNull,
              );
            }
          }
        } else if (parts is ForPartsWithExpression) {
          final Expression? initExpr = parts.initialization;
          if (initExpr != null) {
            initState = _evalExpression(initExpr, initState) ?? initState;
          }
        } else if (parts is ForPartsWithPattern) {
          initState =
              _evalExpression(parts.variables.expression, initState) ??
              initState;
        }

        _FlowState headerState = initState;
        _withSuppress(true, () {
          final ({_FlowState? ifFalse, _FlowState? ifTrue}) cond1 =
              parts.condition != null
              ? _evalCondition(parts.condition!, headerState)
              : (ifTrue: headerState, ifFalse: null);
          final _FlowOutcome body1 = _execStatement(stmt.body, cond1.ifTrue);
          final ({_FlowState? matched, Map<String?, _FlowState> remaining})
          cont = _extractTarget(body1.continues, loopLabel);
          _FlowState? updEntry = _joinNullable(body1.normal, cont.matched);
          if (updEntry != null) {
            for (final Expression u in parts.updaters) {
              updEntry = _evalExpression(u, updEntry) ?? updEntry;
            }
          }
          headerState = _joinNullable(initState, updEntry)!;
        });

        final ({_FlowState? ifFalse, _FlowState? ifTrue}) cond2 =
            parts.condition != null
            ? _evalCondition(parts.condition!, headerState)
            : (ifTrue: headerState, ifFalse: null);
        final _FlowOutcome body2 = _execStatement(stmt.body, cond2.ifTrue);
        final ({_FlowState? matched, Map<String?, _FlowState> remaining})
        cont2 = _extractTarget(body2.continues, loopLabel);
        final ({_FlowState? matched, Map<String?, _FlowState> remaining}) brk2 =
            _extractTarget(body2.breaks, loopLabel);
        _FlowState? updEntry2 = _joinNullable(body2.normal, cont2.matched);
        if (updEntry2 != null) {
          for (final Expression u in parts.updaters) {
            updEntry2 = _evalExpression(u, updEntry2) ?? updEntry2;
          }
        }
        return _FlowOutcome(
          normal: _joinNullable(cond2.ifFalse, brk2.matched),
          breaks: brk2.remaining,
          continues: cont2.remaining,
        );
      }

      if (parts is ForEachParts) {
        _FlowState iterState = _evalExpression(parts.iterable, entry) ?? entry;
        final bool isAwaitFor = stmt.awaitKeyword != null;
        if (isAwaitFor) {
          _notifyAwait(iterState);
          iterState = iterState.afterAwait();
        }
        if (parts is ForEachPartsWithDeclaration) {
          final TypeAnnotation? vType = parts.loopVariable.type;
          final LocalVariableElement? el =
              parts.loopVariable.declaredFragment?.element;
          if ((el != null && isResolvedWidgetRefType(el.type)) ||
              _isWidgetRefTypeAnnotation(vType)) {
            final String loopName = parts.loopVariable.name.lexeme;
            if (el != null) {
              _scope._trackedElements.add(el);
              _scope._elementOwners[el] = _scope.registry.elementKey(el);
            } else {
              _scope._trackedNames.add(loopName);
              _scope._nameOwners[loopName] = '${_scope.scopeId}:$loopName';
            }
          }
        }

        _FlowState loopHeader = iterState;
        _withSuppress(true, () {
          final _FlowOutcome body1 = _execStatement(stmt.body, loopHeader);
          final ({_FlowState? matched, Map<String?, _FlowState> remaining})
          cont = _extractTarget(body1.continues, loopLabel);
          loopHeader = isAwaitFor
              ? iterState
              : _joinAllNullable(<_FlowState?>[
                  iterState,
                  body1.normal,
                  cont.matched,
                ])!;
        });

        final _FlowOutcome body2 = _execStatement(stmt.body, loopHeader);
        final ({_FlowState? matched, Map<String?, _FlowState> remaining})
        cont2 = _extractTarget(body2.continues, loopLabel);
        final ({_FlowState? matched, Map<String?, _FlowState> remaining}) brk2 =
            _extractTarget(body2.breaks, loopLabel);
        final _FlowState exitState = isAwaitFor
            ? (_joinNullable(iterState, brk2.matched) ?? iterState)
            : (_joinNullable(loopHeader, brk2.matched) ?? loopHeader);
        return _FlowOutcome(
          normal: exitState,
          breaks: brk2.remaining,
          continues: cont2.remaining,
        );
      }

      return _FlowOutcome.normalOnly(entry);
    });
  }

  _FlowOutcome _execSwitchStatement(
    SwitchStatement stmt,
    _FlowState entry, {
    String? switchLabel,
  }) {
    final _FlowState scrutineeState =
        _evalExpression(stmt.expression, entry) ?? entry;
    bool hasDefaultOrWildcard = false;
    final List<_FlowState?> exitNormals = <_FlowState?>[];
    Map<String?, _FlowState> breaks = const <String?, _FlowState>{};
    Map<String?, _FlowState> continues = const <String?, _FlowState>{};

    final NodeList<SwitchMember> members = stmt.members;
    final List<Expression> pendingWhenGuards = <Expression>[];
    bool groupContainsDefault = false;
    bool groupHasUnguardedCase = false;

    for (final SwitchMember m in members) {
      if (m is SwitchDefault) {
        groupContainsDefault = true;
        groupHasUnguardedCase = true;
      } else if (m is SwitchCase) {
        groupHasUnguardedCase = true;
      } else if (m is SwitchPatternCase) {
        final DartPattern pattern = m.guardedPattern.pattern;
        final Expression? whenExpr = m.guardedPattern.whenClause?.expression;
        if (whenExpr != null) {
          pendingWhenGuards.add(whenExpr);
        } else {
          groupHasUnguardedCase = true;
          if (pattern is WildcardPattern && pattern.type == null) {
            groupContainsDefault = true;
          }
        }
      }

      if (m.statements.isEmpty) {
        continue;
      }
      if (groupContainsDefault) {
        hasDefaultOrWildcard = true;
      }

      _FlowState armEntry = scrutineeState;
      if (pendingWhenGuards.isNotEmpty) {
        final List<_FlowState?> armEntries = <_FlowState?>[];
        for (final Expression w in pendingWhenGuards) {
          final ({_FlowState? ifFalse, _FlowState? ifTrue}) condRes =
              _evalCondition(w, scrutineeState);
          armEntries.add(condRes.ifTrue);
        }
        armEntry =
            ((groupContainsDefault || groupHasUnguardedCase)
                ? _joinNullable(scrutineeState, _joinAllNullable(armEntries))
                : _joinAllNullable(armEntries)) ??
            scrutineeState;
      }
      pendingWhenGuards.clear();
      groupContainsDefault = false;
      groupHasUnguardedCase = false;

      _FlowState? cur = armEntry;
      for (final Statement s in m.statements) {
        if (cur == null) {
          break;
        }
        final _FlowOutcome out = _execStatement(s, cur);
        cur = out.normal;
        breaks = _mergeLabelMaps(breaks, out.breaks);
        continues = _mergeLabelMaps(continues, out.continues);
      }
      // In Dart 3, completing a non-empty switch case implicitly exits the switch.
      exitNormals.add(cur);
    }

    final ({_FlowState? matched, Map<String?, _FlowState> remaining}) brk =
        _extractTarget(breaks, switchLabel);
    exitNormals.add(brk.matched);
    if (!hasDefaultOrWildcard) {
      exitNormals.add(scrutineeState);
    }

    return _FlowOutcome(
      normal: _joinAllNullable(exitNormals),
      breaks: brk.remaining,
      continues: continues,
    );
  }

  _FlowOutcome _execTryStatement(TryStatement stmt, _FlowState entry) {
    final _TryScope tryScope = _TryScope(entry);
    _tryStack.add(tryScope);
    late _FlowOutcome tryOutcome;
    late _FlowState catchEntry;
    final List<_FlowState?> catchNormals = <_FlowState?>[];
    Map<String?, _FlowState> breaks = const <String?, _FlowState>{};
    Map<String?, _FlowState> continues = const <String?, _FlowState>{};
    try {
      tryOutcome = _execStatement(stmt.body, entry);
      catchEntry = _joinNullable(entry, tryScope.catchEntry) ?? entry;
      tryScope.insideCatch = true;
      if (stmt.catchClauses.isNotEmpty && catchEntry.sawAwait) {
        tryScope.uncaughtCatchExit = catchEntry;
      }
      breaks = tryOutcome.breaks;
      continues = tryOutcome.continues;

      for (final CatchClause c in stmt.catchClauses) {
        final _FlowOutcome cOut = _execStatement(c.body, catchEntry);
        catchNormals.add(cOut.normal);
        breaks = _mergeLabelMaps(breaks, cOut.breaks);
        continues = _mergeLabelMaps(continues, cOut.continues);
      }
    } finally {
      _tryStack.removeLast();
    }

    final _FlowState? postTryNormal = stmt.catchClauses.isEmpty
        ? tryOutcome.normal
        : _joinNullable(tryOutcome.normal, _joinAllNullable(catchNormals));

    final Block? finallyBlock = stmt.finallyBlock;
    if (finallyBlock == null) {
      return _FlowOutcome(
        normal: postTryNormal,
        breaks: breaks,
        continues: continues,
      );
    }

    // Finally runs after normal exit, abrupt returns/throws, or uncaught exceptions.
    final List<_FlowState?> abruptStates = <_FlowState?>[
      postTryNormal,
      tryScope.abruptExitState,
      ...breaks.values,
      ...continues.values,
      if (stmt.catchClauses.isEmpty) catchEntry,
      tryScope.uncaughtCatchExit,
    ];
    final _FlowState finallyEntry = _joinAllNullable(abruptStates) ?? entry;
    final _FlowOutcome finallyOut = _execStatement(finallyBlock, finallyEntry);

    Map<String?, _FlowState> transferredBreaks = const <String?, _FlowState>{};
    Map<String?, _FlowState> transferredContinues =
        const <String?, _FlowState>{};
    if (finallyOut.normal != null) {
      for (final MapEntry<String?, _FlowState> b in breaks.entries) {
        late _FlowOutcome bOut;
        _withSuppress(true, () {
          bOut = _execStatement(finallyBlock, b.value);
        });
        if (bOut.normal != null) {
          transferredBreaks = _mergeLabelMaps(
            transferredBreaks,
            <String?, _FlowState>{b.key: bOut.normal!},
          );
        }
        transferredBreaks = _mergeLabelMaps(transferredBreaks, bOut.breaks);
        transferredContinues = _mergeLabelMaps(
          transferredContinues,
          bOut.continues,
        );
      }
      for (final MapEntry<String?, _FlowState> c in continues.entries) {
        late _FlowOutcome cOut;
        _withSuppress(true, () {
          cOut = _execStatement(finallyBlock, c.value);
        });
        if (cOut.normal != null) {
          transferredContinues = _mergeLabelMaps(
            transferredContinues,
            <String?, _FlowState>{c.key: cOut.normal!},
          );
        }
        transferredBreaks = _mergeLabelMaps(transferredBreaks, cOut.breaks);
        transferredContinues = _mergeLabelMaps(
          transferredContinues,
          cOut.continues,
        );
      }
    }
    breaks = _mergeLabelMaps(transferredBreaks, finallyOut.breaks);
    continues = _mergeLabelMaps(transferredContinues, finallyOut.continues);

    if (postTryNormal == null || finallyOut.normal == null) {
      return _FlowOutcome(breaks: breaks, continues: continues);
    }

    late _FlowOutcome normalThroughFinally;
    _withSuppress(true, () {
      normalThroughFinally = _execStatement(finallyBlock, postTryNormal);
    });
    return _FlowOutcome(
      normal: normalThroughFinally.normal,
      breaks: breaks,
      continues: continues,
    );
  }

  ({_FlowState? matched, Map<String?, _FlowState> remaining}) _extractTarget(
    Map<String?, _FlowState> map,
    String? label,
  ) {
    if (map.isEmpty) {
      return (matched: null, remaining: map);
    }
    final Map<String?, _FlowState> copy = Map<String?, _FlowState>.from(map);
    final _FlowState? unlabeled = copy.remove(null);
    final _FlowState? labeled = label != null ? copy.remove(label) : null;
    return (matched: _joinNullable(unlabeled, labeled), remaining: copy);
  }

  bool _isWidgetRefNotNullCheck(Expression expr) {
    final Expression u = _unwrapParens(expr);
    if (u is! BinaryExpression || u.operator.type != TokenType.BANG_EQ) {
      return false;
    }
    final Expression l = _unwrapParens(u.leftOperand);
    final Expression r = _unwrapParens(u.rightOperand);
    return (l is NullLiteral && _scope.isWidgetRefExpression(r)) ||
        (r is NullLiteral && _scope.isWidgetRefExpression(l));
  }

  ({_FlowState? ifTrue, _FlowState? ifFalse}) _evalCondition(
    Expression expr,
    _FlowState? entry,
  ) {
    if (entry == null) {
      return (ifTrue: null, ifFalse: null);
    }
    final Expression unwrapped = _unwrapParens(expr);

    if (unwrapped is BooleanLiteral) {
      return unwrapped.value
          ? (ifTrue: entry, ifFalse: null)
          : (ifTrue: null, ifFalse: entry);
    }

    if (unwrapped is PrefixExpression &&
        unwrapped.operator.type == TokenType.BANG) {
      final ({_FlowState? ifFalse, _FlowState? ifTrue}) inner = _evalCondition(
        unwrapped.operand,
        entry,
      );
      return (ifTrue: inner.ifFalse, ifFalse: inner.ifTrue);
    }

    if (unwrapped is BinaryExpression) {
      final TokenType opType = unwrapped.operator.type;
      if (opType == TokenType.AMPERSAND_AMPERSAND) {
        final ({_FlowState? ifFalse, _FlowState? ifTrue}) left = _evalCondition(
          unwrapped.leftOperand,
          entry,
        );
        final ({_FlowState? ifFalse, _FlowState? ifTrue}) right =
            left.ifTrue != null
            ? _evalCondition(unwrapped.rightOperand, left.ifTrue)
            : (ifTrue: null, ifFalse: null);
        return (
          ifTrue: right.ifTrue,
          ifFalse: _isWidgetRefNotNullCheck(unwrapped.leftOperand)
              ? (right.ifFalse ?? left.ifFalse)
              : _joinNullable(left.ifFalse, right.ifFalse),
        );
      }
      if (opType == TokenType.BAR_BAR) {
        final ({_FlowState? ifFalse, _FlowState? ifTrue}) left = _evalCondition(
          unwrapped.leftOperand,
          entry,
        );
        final ({_FlowState? ifFalse, _FlowState? ifTrue}) right =
            left.ifFalse != null
            ? _evalCondition(unwrapped.rightOperand, left.ifFalse)
            : (ifTrue: null, ifFalse: null);
        return (
          ifTrue: _joinNullable(left.ifTrue, right.ifTrue),
          ifFalse: right.ifFalse,
        );
      }
      if (opType == TokenType.EQ_EQ || opType == TokenType.BANG_EQ) {
        final Expression leftUnwrapped = _unwrapParens(unwrapped.leftOperand);
        final Expression rightUnwrapped = _unwrapParens(unwrapped.rightOperand);
        if (rightUnwrapped is BooleanLiteral) {
          final ({_FlowState? ifFalse, _FlowState? ifTrue}) inner =
              _evalCondition(leftUnwrapped, entry);
          final bool wantTrue =
              (opType == TokenType.EQ_EQ) == rightUnwrapped.value;
          return wantTrue
              ? inner
              : (ifTrue: inner.ifFalse, ifFalse: inner.ifTrue);
        }
        if (leftUnwrapped is BooleanLiteral) {
          final ({_FlowState? ifFalse, _FlowState? ifTrue}) inner =
              _evalCondition(rightUnwrapped, entry);
          final bool wantTrue =
              (opType == TokenType.EQ_EQ) == leftUnwrapped.value;
          return wantTrue
              ? inner
              : (ifTrue: inner.ifFalse, ifFalse: inner.ifTrue);
        }
        if ((leftUnwrapped is NullLiteral &&
                _scope.isWidgetRefExpression(rightUnwrapped)) ||
            (rightUnwrapped is NullLiteral &&
                _scope.isWidgetRefExpression(leftUnwrapped))) {
          return (ifTrue: entry, ifFalse: entry);
        }
      }
    }

    if (unwrapped is ConditionalExpression) {
      final ({_FlowState? ifFalse, _FlowState? ifTrue}) c = _evalCondition(
        unwrapped.condition,
        entry,
      );
      final ({_FlowState? ifFalse, _FlowState? ifTrue}) t = _evalCondition(
        unwrapped.thenExpression,
        c.ifTrue,
      );
      final ({_FlowState? ifFalse, _FlowState? ifTrue}) e = _evalCondition(
        unwrapped.elseExpression,
        c.ifFalse,
      );
      return (
        ifTrue: _joinNullable(t.ifTrue, e.ifTrue),
        ifFalse: _joinNullable(t.ifFalse, e.ifFalse),
      );
    }

    final String? mountedOwner = _mountedOwnerKey(unwrapped);
    if (mountedOwner != null) {
      return (ifTrue: entry.withGuardedOwner(mountedOwner), ifFalse: entry);
    }

    final _FlowState? after = _evalExpression(unwrapped, entry);
    return (ifTrue: after, ifFalse: after);
  }

  String? _mountedOwnerKey(Expression expr) {
    final Expression e = _unwrapParens(expr);
    if (e is SimpleIdentifier && e.name == 'mounted') {
      if (_scope.isBlockedName('mounted')) {
        return null;
      }
      if (_scope.isConsumerStateHost) {
        return 'state:this';
      }
      final Element? el = e.element;
      if (_scope.forwardedHandles.contains('mounted') &&
          el is! LocalVariableElement &&
          el is! FormalParameterElement) {
        return _forwardOwner;
      }
      return null;
    }
    if (e is PrefixedIdentifier && e.identifier.name == 'mounted') {
      final String p = e.prefix.name;
      if (p == 'this') {
        return _thisMountedOwner();
      }
      return _scope.ownerKeyForIdentifier(e.prefix);
    }
    if (e is PropertyAccess && e.propertyName.name == 'mounted') {
      final Expression? target = e.target;
      if (target == null || target is ThisExpression) {
        return _thisMountedOwner();
      }
      return _scope.ownerKeyForExpression(target);
    }
    return null;
  }

  String? _thisMountedOwner() {
    if (_scope.isConsumerStateHost) {
      return 'state:this';
    }
    return _scope.forwardedHandles.contains('mounted') ? _forwardOwner : null;
  }

  _FlowState? _evalExpression(Expression expr, _FlowState? entry) {
    if (entry == null) {
      return null;
    }
    final Expression e = _unwrapParens(expr);

    if (e is AwaitExpression) {
      final _FlowState afterExpr =
          _evalExpression(e.expression, entry) ?? entry;
      _notifyAwait(afterExpr);
      return afterExpr.afterAwait();
    }

    if (e is ThrowExpression) {
      final _FlowState? after = _evalExpression(e.expression, entry);
      if (after != null) {
        _notifyAbrupt(after);
      }
      return null;
    }

    if (e is RethrowExpression) {
      _notifyAbrupt(entry);
      return null;
    }

    if (e is FunctionExpression) {
      _analyzeNestedFunctionExpression(e, entry);
      return entry;
    }

    if (e is SimpleIdentifier) {
      if (_scope.isTrackedIdentifier(e)) {
        if (!entry.isOwnerGuarded(_scope.ownerKeyForIdentifier(e))) {
          _reportIfNeeded(e, e.name);
        }
      } else {
        _checkRefMemberCall(e, entry, getter: true);
      }
      return entry;
    }

    if (e is PrefixedIdentifier) {
      if (e.identifier.name == 'mounted' && _mountedOwnerKey(e) != null) {
        return entry;
      }
      if (_scope.isWidgetRefExpression(e)) {
        if (!entry.isOwnerGuarded(_scope.ownerKeyForExpression(e))) {
          _reportIfNeeded(e, e.name);
        }
        return entry;
      }
      // Check if prefix itself is a WidgetRef (e.g. `ref.container`, `ref.context`).
      if (_scope.isTrackedIdentifier(e.prefix)) {
        if (!entry.isOwnerGuarded(_scope.ownerKeyForIdentifier(e.prefix))) {
          _reportIfNeeded(e.prefix, e.prefix.name);
        }
        return entry;
      }
      return _evalExpression(e.prefix, entry);
    }

    if (e is PropertyAccess) {
      if (e.propertyName.name == 'mounted' && _mountedOwnerKey(e) != null) {
        return entry;
      }
      final Expression? target = e.target;
      if (_scope.isWidgetRefExpression(e)) {
        final String? ownerKey = _scope.ownerKeyForExpression(e);
        _FlowState? cur = entry;
        if (target != null && target is! ThisExpression) {
          cur = _evalExpression(target, cur);
        }
        if (cur != null && !cur.isOwnerGuarded(ownerKey)) {
          _reportIfNeeded(e, e.propertyName.name);
        }
        return cur;
      }
      if (target is ThisExpression) {
        _checkRefMemberCall(e.propertyName, entry, getter: true);
        return entry;
      }
      if (target != null) {
        return _evalExpression(target, entry);
      }
      return entry;
    }

    if (e is MethodInvocation) {
      _FlowState cur = entry;
      final Expression? target = e.target;
      if (target != null) {
        final bool targetIsRef = _scope.isWidgetRefExpression(target);
        final String? targetOwner = targetIsRef
            ? _scope.ownerKeyForExpression(target)
            : null;
        final bool wasGuardedBeforeArgs = cur.isOwnerGuarded(targetOwner);
        cur = _evalExpression(target, cur) ?? cur;
        final bool isSyncHof = DartFileIR.isSynchronousHofInvocation(e);
        for (final Argument arg in e.argumentList.arguments) {
          final Expression argExpr = arg is NamedArgument
              ? arg.argumentExpression
              : arg as Expression;
          final Expression unwrappedArg = _unwrapParens(argExpr);
          if (isSyncHof &&
              unwrappedArg is FunctionExpression &&
              !_isAsyncBody(unwrappedArg.body)) {
            cur = cur.join(_evalSyncClosure(unwrappedArg, cur));
          } else {
            cur = _evalExpression(argExpr, cur) ?? cur;
          }
        }
        if (targetIsRef &&
            wasGuardedBeforeArgs &&
            !cur.isOwnerGuarded(targetOwner)) {
          _reportIfNeeded(target, target.toSource());
        }
        if (target is ThisExpression) {
          _checkRefMemberCall(e.methodName, cur, getter: false);
        }
        return cur;
      }
      for (final Argument arg in e.argumentList.arguments) {
        final Expression argExpr = arg is NamedArgument
            ? arg.argumentExpression
            : arg as Expression;
        cur = _evalExpression(argExpr, cur) ?? cur;
      }
      if (!e.isCascaded) {
        _checkRefMemberCall(e.methodName, cur, getter: false);
      }
      return cur;
    }

    if (e is FunctionExpressionInvocation) {
      _FlowState cur = entry;
      final Expression fn = _unwrapParens(e.function);
      if (fn is FunctionExpression) {
        for (final Argument arg in e.argumentList.arguments) {
          final Expression argExpr = arg is NamedArgument
              ? arg.argumentExpression
              : arg as Expression;
          cur = _evalExpression(argExpr, cur) ?? cur;
        }
        if (!_isAsyncBody(fn.body)) {
          return _evalSyncClosure(fn, cur);
        }
        _analyzeNestedCallable(fn, cur, isImmediatelyInvoked: true);
        return cur;
      }
      cur = _evalExpression(e.function, cur) ?? cur;
      for (final Argument arg in e.argumentList.arguments) {
        final Expression argExpr = arg is NamedArgument
            ? arg.argumentExpression
            : arg as Expression;
        cur = _evalExpression(argExpr, cur) ?? cur;
      }
      return cur;
    }

    if (e is InstanceCreationExpression) {
      _FlowState cur = entry;
      for (final Argument arg in e.argumentList.arguments) {
        final Expression argExpr = arg is NamedArgument
            ? arg.argumentExpression
            : arg as Expression;
        cur = _evalExpression(argExpr, cur) ?? cur;
      }
      return cur;
    }

    if (e is BinaryExpression) {
      final TokenType opType = e.operator.type;
      if (opType == TokenType.AMPERSAND_AMPERSAND ||
          opType == TokenType.BAR_BAR) {
        final ({_FlowState? ifFalse, _FlowState? ifTrue}) condRes =
            _evalCondition(e, entry);
        return _joinNullable(condRes.ifTrue, condRes.ifFalse);
      }
      if (opType == TokenType.QUESTION_QUESTION) {
        final _FlowState left = _evalExpression(e.leftOperand, entry) ?? entry;
        final _FlowState right = _evalExpression(e.rightOperand, left) ?? left;
        return _joinNullable(left, right);
      }
      if ((opType == TokenType.EQ_EQ || opType == TokenType.BANG_EQ) &&
          ((_unwrapParens(e.leftOperand) is NullLiteral &&
                  _scope.isWidgetRefExpression(e.rightOperand)) ||
              (_unwrapParens(e.rightOperand) is NullLiteral &&
                  _scope.isWidgetRefExpression(e.leftOperand)))) {
        return entry;
      }
      final _FlowState left = _evalExpression(e.leftOperand, entry) ?? entry;
      return _evalExpression(e.rightOperand, left);
    }

    if (e is ConditionalExpression) {
      final ({_FlowState? ifFalse, _FlowState? ifTrue}) condRes =
          _evalCondition(e.condition, entry);
      final _FlowState? thenExit = _evalExpression(
        e.thenExpression,
        condRes.ifTrue,
      );
      final _FlowState? elseExit = _evalExpression(
        e.elseExpression,
        condRes.ifFalse,
      );
      return _joinNullable(thenExit, elseExit);
    }

    if (e is AssignmentExpression) {
      if (e.operator.type == TokenType.QUESTION_QUESTION_EQ) {
        final _FlowState left = _evalExpression(e.leftHandSide, entry) ?? entry;
        final _FlowState right = _evalExpression(e.rightHandSide, left) ?? left;
        final String? lhsOwner = _scope.isWidgetRefExpression(e.leftHandSide)
            ? _scope.ownerKeyForExpression(e.leftHandSide)
            : null;
        if (lhsOwner == null) {
          return _joinNullable(left, right);
        }
        final Expression rhsU = _unwrapValueExpression(e.rightHandSide);
        String? rhsOwner;
        if (rhsU is SimpleIdentifier ||
            rhsU is PrefixedIdentifier ||
            rhsU is PropertyAccess) {
          rhsOwner = _scope.ownerKeyForExpression(rhsU);
        }
        return _joinNullable(
          left,
          right.reassign(lhsOwner, rhsOwner, rhsIsNull: rhsU is NullLiteral),
        );
      }
      _FlowState cur = entry;
      final Expression lhs = e.leftHandSide;
      if (lhs is! SimpleIdentifier) {
        cur = _evalExpression(lhs, cur) ?? cur;
      }
      cur = _evalExpression(e.rightHandSide, cur) ?? cur;
      if (_scope.isWidgetRefExpression(lhs)) {
        final String? lhsOwner = _scope.ownerKeyForExpression(lhs);
        final Expression rhsUnwrapped = _unwrapValueExpression(e.rightHandSide);
        final bool rhsIsNull = rhsUnwrapped is NullLiteral;
        String? rhsOwner;
        if (rhsUnwrapped is SimpleIdentifier ||
            rhsUnwrapped is PrefixedIdentifier ||
            rhsUnwrapped is PropertyAccess) {
          rhsOwner = _scope.ownerKeyForExpression(rhsUnwrapped);
        }
        cur = cur.reassign(lhsOwner, rhsOwner, rhsIsNull: rhsIsNull);
      }
      return cur;
    }

    if (e is CascadeExpression) {
      final bool targetIsRef = _scope.isWidgetRefExpression(e.target);
      final String? targetOwner = targetIsRef
          ? _scope.ownerKeyForExpression(e.target)
          : null;
      _FlowState cur = _evalExpression(e.target, entry) ?? entry;
      bool sawAwaitInPriorSection = false;
      for (final Expression s in e.cascadeSections) {
        if (targetIsRef &&
            sawAwaitInPriorSection &&
            !cur.isOwnerGuarded(targetOwner)) {
          _reportIfNeeded(e.target, e.target.toSource());
          sawAwaitInPriorSection = false;
        }
        final bool beforeGuarded = cur.isOwnerGuarded(targetOwner);
        cur = _evalExpression(s, cur) ?? cur;
        if (beforeGuarded && !cur.isOwnerGuarded(targetOwner)) {
          sawAwaitInPriorSection = true;
        }
      }
      return cur;
    }

    if (e is SwitchExpression) {
      final _FlowState scrutinee =
          _evalExpression(e.expression, entry) ?? entry;
      final List<_FlowState?> exits = <_FlowState?>[];
      for (final SwitchExpressionCase arm in e.cases) {
        final Expression? whenExpr = arm.guardedPattern.whenClause?.expression;
        _FlowState armEntry = scrutinee;
        if (whenExpr != null) {
          armEntry = _evalCondition(whenExpr, scrutinee).ifTrue ?? scrutinee;
        }
        exits.add(_evalExpression(arm.expression, armEntry));
      }
      return _joinAllNullable(exits);
    }

    if (e is NamedArgument) {
      return _evalExpression(e.argumentExpression, entry);
    }

    if (e is PrefixExpression) {
      return _evalExpression(e.operand, entry);
    }

    if (e is PostfixExpression) {
      return _evalExpression(e.operand, entry);
    }

    if (e is AsExpression) {
      return _evalExpression(e.expression, entry);
    }

    if (e is IsExpression) {
      return _evalExpression(e.expression, entry);
    }

    if (e is IndexExpression) {
      _FlowState cur = entry;
      final Expression? target = e.target;
      if (target != null) {
        cur = _evalExpression(target, cur) ?? cur;
      }
      return _evalExpression(e.index, cur);
    }

    if (e is ListLiteral) {
      return _evalCollectionElements(e.elements, entry);
    }

    if (e is SetOrMapLiteral) {
      return _evalCollectionElements(e.elements, entry);
    }

    if (e is RecordLiteral) {
      _FlowState cur = entry;
      for (final RecordLiteralField f in e.fields) {
        final Expression fieldExpr = f is RecordLiteralNamedField
            ? f.fieldExpression
            : f as Expression;
        cur = _evalExpression(fieldExpr, cur) ?? cur;
      }
      return cur;
    }

    if (e is StringInterpolation) {
      _FlowState cur = entry;
      for (final InterpolationElement el in e.elements) {
        if (el is InterpolationExpression) {
          cur = _evalExpression(el.expression, cur) ?? cur;
        }
      }
      return cur;
    }

    return entry;
  }

  _FlowState? _evalCollectionElements(
    NodeList<CollectionElement> elements,
    _FlowState? entry,
  ) {
    _FlowState? cur = entry;
    for (final CollectionElement el in elements) {
      if (cur == null) {
        break;
      }
      if (el is Expression) {
        cur = _evalExpression(el, cur);
      } else if (el is MapLiteralEntry) {
        cur = _evalExpression(el.key, cur);
        if (cur != null) {
          cur = _evalExpression(el.value, cur);
        }
      } else if (el is SpreadElement) {
        cur = _evalExpression(el.expression, cur);
      } else if (el is IfElement) {
        final ({_FlowState? ifFalse, _FlowState? ifTrue}) c = _evalCondition(
          el.expression,
          cur,
        );
        final _FlowState? t = _evalCollectionElementsFromOne(
          el.thenElement,
          c.ifTrue,
        );
        final _FlowState? f = el.elseElement != null
            ? _evalCollectionElementsFromOne(el.elseElement!, c.ifFalse)
            : c.ifFalse;
        cur = _joinNullable(t, f);
      } else if (el is ForElement) {
        final ForLoopParts parts = el.forLoopParts;
        if (parts is ForEachParts) {
          cur = _evalExpression(parts.iterable, cur) ?? cur;
          if (el.awaitKeyword != null) {
            _notifyAwait(cur);
            cur = cur.afterAwait();
          }
        }
        final _FlowState? b = _evalCollectionElementsFromOne(el.body, cur);
        cur = _joinNullable(cur, b);
      }
    }
    return cur;
  }

  _FlowState? _evalCollectionElementsFromOne(
    CollectionElement el,
    _FlowState? entry,
  ) {
    if (entry == null) {
      return null;
    }
    if (el is Expression) {
      return _evalExpression(el, entry);
    }
    if (el is MapLiteralEntry) {
      final _FlowState? k = _evalExpression(el.key, entry);
      return k != null ? _evalExpression(el.value, k) : null;
    }
    if (el is SpreadElement) {
      return _evalExpression(el.expression, entry);
    }
    return entry;
  }

  _FlowState _evalSyncClosure(FunctionExpression fn, _FlowState entry) {
    final _RefScope childScope = _scope.child();
    final List<String> paramOwners = childScope.trackParameters(fn.parameters);
    final _FlowState closureEntry = paramOwners.isEmpty
        ? entry
        : _FlowState(
            sawAwait: entry.sawAwait,
            guardedOwners: entry.guardedOwners,
            immuneUntilAwaitOwners: <String>{
              ...entry.immuneUntilAwaitOwners,
              ...paramOwners,
            },
            aliases: entry.aliases,
          );
    return _withScope(childScope, () {
      final FunctionBody body = fn.body;
      if (body is BlockFunctionBody) {
        return _execStatement(body.block, closureEntry).normal ?? closureEntry;
      }
      if (body is ExpressionFunctionBody) {
        return _evalExpression(body.expression, closureEntry) ?? closureEntry;
      }
      return closureEntry;
    });
  }

  void _analyzeNestedCallable(
    FunctionExpression fn,
    _FlowState capturedEntry, {
    bool isImmediatelyInvoked = false,
  }) {
    final _RefScope childScope = _scope.child();
    final List<String> paramOwners = childScope.trackParameters(fn.parameters);
    _withScope(childScope, () {
      if (_isAsyncBody(fn.body) || capturedEntry.sawAwait) {
        final _FlowState initial = isImmediatelyInvoked
            ? _FlowState(
                sawAwait: capturedEntry.sawAwait,
                guardedOwners: capturedEntry.guardedOwners,
                immuneUntilAwaitOwners: <String>{
                  ...capturedEntry.immuneUntilAwaitOwners,
                  ...paramOwners,
                },
                aliases: capturedEntry.aliases,
              )
            : _FlowState(
                sawAwait: capturedEntry.sawAwait,
                immuneUntilAwaitOwners: paramOwners.toSet(),
                aliases: capturedEntry.aliases,
              );
        (_CfgAsyncBodyAnalyzer(
          runner,
          _scope,
          isAsyncStar: fn.body.star != null,
        ).._suppressEmit = _suppressEmit).runBody(
          fn.body,
          initialEntry: initial,
        );
      } else {
        fn.body.visitChildren(
          _NestedAsyncVisitor(runner, _scope, _suppressEmit),
        );
      }
    });
  }

  void _analyzeNestedFunctionExpression(
    FunctionExpression fn,
    _FlowState capturedEntry,
  ) => _analyzeNestedCallable(fn, capturedEntry);

  void _analyzeNestedFunctionDeclaration(
    FunctionDeclaration decl,
    _FlowState capturedEntry,
  ) => _analyzeNestedCallable(decl.functionExpression, capturedEntry);
}

class _NestedAsyncVisitor extends RecursiveAstVisitor<void> {
  _NestedAsyncVisitor(this.runner, this.baseScope, this.suppressEmit);

  final _AsyncRefPassRunner runner;
  final _RefScope baseScope;
  final bool suppressEmit;

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (suppressEmit) {
      return;
    }
    final _RefScope prevScope = runner._scope;
    runner._scope = baseScope;
    try {
      runner.visitFunctionDeclaration(node);
    } finally {
      runner._scope = prevScope;
    }
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    if (suppressEmit || node.parent is FunctionDeclaration) {
      return;
    }
    final _RefScope prevScope = runner._scope;
    runner._scope = baseScope;
    try {
      runner.visitFunctionExpression(node);
    } finally {
      runner._scope = prevScope;
    }
  }
}

bool _isAsyncBody(FunctionBody body) => body.keyword?.lexeme == 'async';

/// Owner key shared by a class's forwarded `ref`, `mounted` and `context`.
const String _forwardOwner = 'forward:this';

/// The handles a plain class forwards from one final field of its own
/// (tyne-chat/tyne#1229): getters `WidgetRef get ref => f.ref;` and
/// `bool get mounted => f.mounted;`, plus `BuildContext get context =>
/// f.context;` when it reads the same field. Then a guard on `mounted` or
/// `context.mounted` guards `ref`, as it does in the `ConsumerState` the
/// handles come from. Empty unless `ref` and `mounted` forward the same field.
Set<String> _collectForwardedHandles(NodeList<ClassMember> members) {
  final Set<String> finalFields = <String>{
    for (final ClassMember member in members)
      if (member is FieldDeclaration &&
          !member.isStatic &&
          member.fields.isFinal)
        for (final VariableDeclaration v in member.fields.variables)
          v.name.lexeme,
  };
  final Map<String, String> sources = <String, String>{};
  for (final ClassMember member in members) {
    if (member is! MethodDeclaration || !member.isGetter || member.isStatic) {
      continue;
    }
    final String name = member.name.lexeme;
    if (name != 'ref' && name != 'mounted' && name != 'context') {
      continue;
    }
    final FunctionBody body = member.body;
    if (body is! ExpressionFunctionBody) {
      continue;
    }
    final String? field = _forwardedFieldName(body.expression, name);
    if (field == null ||
        !finalFields.contains(field) ||
        !_forwardedGetterHasHandleType(member, name)) {
      continue;
    }
    sources[name] = field;
  }
  final String? refField = sources['ref'];
  if (refField == null || sources['mounted'] != refField) {
    return _collectHolderHandles(members);
  }
  return <String>{
    'ref',
    'mounted',
    if (sources['context'] == refField) 'context',
  };
}

/// The handles a class gets as closures from its constructor (a handle
/// holder, tyne-chat/tyne#1229): getters `ref => _ref()`, `mounted =>
/// _mounted()` and optionally `context => _context()`, each calling a final
/// field that every generative constructor sets from a named parameter of the
/// getter's name (`required this._ref`). The pass checks every construction
/// site passes them from one owner ([_AsyncRefPassRunner
/// ._checkHandleHolderConstruction]), so they share [_forwardOwner] here.
Set<String> _collectHolderHandles(NodeList<ClassMember> members) {
  final Set<String> thunkFields = <String>{
    for (final ClassMember member in members)
      if (member is FieldDeclaration &&
          !member.isStatic &&
          member.fields.isFinal)
        for (final VariableDeclaration v in member.fields.variables)
          if (v.initializer == null) v.name.lexeme,
  };
  final List<ConstructorDeclaration> constructors = <ConstructorDeclaration>[
    for (final ClassMember member in members)
      if (member is ConstructorDeclaration &&
          member.factoryKeyword == null &&
          !member.initializers.any(
            (ConstructorInitializer i) => i is RedirectingConstructorInvocation,
          ))
        member,
  ];
  if (constructors.isEmpty) {
    return const <String>{};
  }
  bool setByNamedParameter(String field, String label) {
    if ((field.startsWith('_') ? field.substring(1) : field) != label) {
      return false;
    }
    return constructors.every(
      (ConstructorDeclaration c) => c.parameters.parameters.any(
        (FormalParameter p) =>
            p is FieldFormalParameter && p.isNamed && p.name.lexeme == field,
      ),
    );
  }

  final Set<String> handles = <String>{};
  for (final ClassMember member in members) {
    if (member is! MethodDeclaration || !member.isGetter || member.isStatic) {
      continue;
    }
    final String name = member.name.lexeme;
    if (name != 'ref' && name != 'mounted' && name != 'context') {
      continue;
    }
    final FunctionBody body = member.body;
    if (body is! ExpressionFunctionBody) {
      continue;
    }
    // Resolved, `_ref()` is a function expression invocation; parsed only,
    // a method invocation without a target.
    final Expression e = _unwrapParens(body.expression);
    final String? field = switch (e) {
      FunctionExpressionInvocation(
        function: SimpleIdentifier(:final String name),
        :final ArgumentList argumentList,
      )
          when argumentList.arguments.isEmpty =>
        name,
      MethodInvocation(
        target: null,
        :final SimpleIdentifier methodName,
        :final ArgumentList argumentList,
      )
          when argumentList.arguments.isEmpty =>
        methodName.name,
      _ => null,
    };
    if (field != null &&
        thunkFields.contains(field) &&
        setByNamedParameter(field, name) &&
        _forwardedGetterHasHandleType(member, name)) {
      handles.add(name);
    }
  }
  if (!handles.contains('ref') || !handles.contains('mounted')) {
    return const <String>{};
  }
  return handles;
}

/// The value `() => value` returns, passed to [owner]; null for any other
/// argument.
String? _thunkOwner(Expression thunk, String? Function(Expression) owner) {
  final Expression e = _unwrapParens(thunk);
  if (e is! FunctionExpression ||
      (e.parameters?.parameters.isNotEmpty ?? false)) {
    return null;
  }
  final FunctionBody body = e.body;
  if (body is! ExpressionFunctionBody) {
    return null;
  }
  return owner(body.expression);
}

/// `f` for an expression `f.<name>` or `this.f.<name>`; otherwise null.
String? _forwardedFieldName(Expression expr, String name) {
  final Expression e = _unwrapParens(expr);
  if (e is PrefixedIdentifier && e.identifier.name == name) {
    return e.prefix.name;
  }
  if (e is PropertyAccess && e.propertyName.name == name) {
    final Expression? target = e.target;
    if (target is PropertyAccess && target.target is ThisExpression) {
      return target.propertyName.name;
    }
  }
  return null;
}

bool _forwardedGetterHasHandleType(MethodDeclaration getter, String name) {
  final ExecutableElement? el = getter.declaredFragment?.element;
  final DartType? resolved = el?.returnType;
  if (resolved != null &&
      resolved is! DynamicType &&
      resolved is! InvalidType) {
    return switch (name) {
      'ref' => isResolvedWidgetRefType(resolved),
      'context' => isResolvedBuildContextType(resolved),
      _ => resolved.isDartCoreBool,
    };
  }
  final TypeAnnotation? annotation = getter.returnType;
  if (annotation is! NamedType) {
    return false;
  }
  return annotation.name.lexeme ==
      switch (name) {
        'ref' => 'WidgetRef',
        'context' => 'BuildContext',
        _ => 'bool',
      };
}

Set<String> _collectMemberRefFields(NodeList<ClassMember> members) {
  final Set<String> fields = <String>{};
  for (final ClassMember member in members) {
    if (member is FieldDeclaration) {
      final TypeAnnotation? type = member.fields.type;
      for (final VariableDeclaration v in member.fields.variables) {
        final Element? el = v.declaredFragment?.element;
        if ((el is VariableElement && isResolvedWidgetRefType(el.type)) ||
            _isWidgetRefTypeAnnotation(type)) {
          fields.add(v.name.lexeme);
        }
      }
    } else if (member is MethodDeclaration && member.isGetter) {
      final ExecutableElement? el = member.declaredFragment?.element;
      if ((el is GetterElement && isResolvedWidgetRefType(el.returnType)) ||
          _isWidgetRefTypeAnnotation(member.returnType)) {
        fields.add(member.name.lexeme);
      }
    }
  }
  return fields;
}

bool _extendsOrMixesConsumerState({
  NamedType? extendsType,
  NodeList<NamedType>? withTypes,
  NodeList<NamedType>? onTypes,
  InterfaceType? declaredType,
}) {
  if (declaredType != null) {
    if (declaredType.element.name == 'ConsumerState') {
      return true;
    }
    for (final InterfaceType sup in declaredType.allSupertypes) {
      if (sup.element.name == 'ConsumerState') {
        return true;
      }
    }
  }
  if (_isConsumerStateType(extendsType)) {
    return true;
  }
  if (withTypes != null && withTypes.any(_isConsumerStateType)) {
    return true;
  }
  if (onTypes != null && onTypes.any(_isConsumerStateType)) {
    return true;
  }
  return false;
}

bool _isConsumerStateType(TypeAnnotation? type) {
  if (type is NamedType) {
    return type.name.lexeme == 'ConsumerState';
  }
  return false;
}
