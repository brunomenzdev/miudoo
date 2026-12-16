import 'dart:io';

import 'package:caderno/catalog.dart';

final rawFixture = File('assets/catalog.json').readAsStringSync();
final catalog = Catalog.parse(rawFixture).entries;
