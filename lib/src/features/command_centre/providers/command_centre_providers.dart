import 'package:flutter_riverpod/flutter_riverpod.dart';

final currentTableIdProvider = StateProvider<int?>((ref) => null);
final editorModeProvider = StateProvider<bool>((ref) => false);

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String?>((ref) => null);
