import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/coverage.dart';

void main(List<String> args) {
  if (args.isEmpty ||
      args.length > 2 ||
      args.length == 2 && args.last != '--free-only') {
    stderr.writeln('Uso: dart tool/validate.dart arquivo.json [--free-only]');
    exitCode = 2;
    return;
  }
  try {
    final catalog = Catalog.parse(File(args.first).readAsStringSync());
    final freeOnly = args.length == 2;
    final report = auditCoverage(catalog, freeOnly: freeOnly);
    stdout.writeln('Simulação local. A auditoria não autoriza publicação.');
    for (final e in catalog.entries.where(
      (e) => !e.eligible && (!freeOnly || e.access == Access.free),
    )) {
      stdout.writeln(
        '#${e.id} v${e.version} · ${e.phaseKey} / ${e.access.name} / ${e.journey} / ${e.chapter} / ${e.group} · '
        '${e.state.name} · inelegível, confira o estado e os pareceres',
      );
    }
    for (final gap in rehearsalGaps(catalog, freeOnly: freeOnly)) {
      stdout.writeln(gap);
    }
    stdout.writeln('Gratuito · ${report.counts[Access.free]}/16');
    if (report.counts.containsKey(Access.subscription)) {
      stdout.writeln('Assinatura · ${report.counts[Access.subscription]}/16');
    }
    for (final gap in report.gaps) {
      stdout.writeln(gap);
    }
    if (report.gaps.isNotEmpty) exitCode = 1;
  } on FormatException catch (error) {
    stderr.writeln('Catálogo inválido · ${error.message}');
    exitCode = 2;
  } on FileSystemException {
    stderr.writeln('Não foi possível ler o catálogo.');
    exitCode = 2;
  }
}
