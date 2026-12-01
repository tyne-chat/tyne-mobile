// Content hashes for reviewed-catalogue entries (tyne-chat/tyne#990): an
// entry records the hash of the code it was reviewed against, so a later change
// to that code un-suppresses the finding and `--check-reviewed` asks for it to
// be looked at again.
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// FNV-1a (64-bit) of [text] with runs of whitespace collapsed, so
/// re-indenting or re-wrapping keeps it: 16 lowercase hex digits.
String contextHash(String text) {
  final String normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  // The 64-bit offset basis, built from halves (one literal would not fit a
  // JavaScript number; this tool only runs on the VM).
  int hash = (0xcbf29ce4 << 32) | 0x84222325;
  const int prime = 0x100000001b3;
  for (final int byte in utf8.encode(normalized)) {
    hash ^= byte;
    hash *= prime;
  }
  // Two 32-bit halves: on the VM an int at or above 2^63 is negative, so a
  // single toRadixString would print a sign.
  String half(int value) => value.toRadixString(16).padLeft(8, '0');
  return half((hash >> 32) & 0xffffffff) + half(hash & 0xffffffff);
}

/// Builds a lookup from a 1-based line to the hash of the code a finding on it
/// is reviewed against: the class member containing the line, else the
/// top-level declaration containing it, else the line itself.
String Function(int line) createContextHasher({
  required String source,
  required CompilationUnit? unit,
  required LineInfo? lineInfo,
}) {
  final List<String> lines = source.split('\n');
  final List<({int start, int end, int from, int to})> members =
      <({int start, int end, int from, int to})>[];
  final List<({int start, int end, int from, int to})> declarations =
      <({int start, int end, int from, int to})>[];
  if (unit != null && lineInfo != null) {
    ({int start, int end, int from, int to}) spanOf(AstNode node) => (
      start: lineInfo.getLocation(node.offset).lineNumber,
      end: lineInfo.getLocation(node.end).lineNumber,
      from: node.offset,
      to: node.end,
    );
    final _ClassMemberCollector collector = _ClassMemberCollector();
    for (final CompilationUnitMember declaration in unit.declarations) {
      declarations.add(spanOf(declaration));
      declaration.accept(collector);
    }
    members.addAll(collector.members.map(spanOf));
  }

  final Map<int, String> cache = <int, String>{};
  return (int line) => cache.putIfAbsent(line, () {
    bool contains(({int start, int end, int from, int to}) span) =>
        span.start <= line && line <= span.end;
    final ({int start, int end, int from, int to})? span =
        members.where(contains).firstOrNull ??
        declarations.where(contains).firstOrNull;
    if (span != null) {
      return contextHash(source.substring(span.from, span.to));
    }
    return contextHash(
      line >= 1 && line <= lines.length ? lines[line - 1] : '',
    );
  });
}

class _ClassMemberCollector extends GeneralizingAstVisitor<void> {
  final List<ClassMember> members = <ClassMember>[];

  @override
  void visitClassMember(ClassMember node) {
    // Members do not nest; record this one and stop.
    members.add(node);
  }
}
