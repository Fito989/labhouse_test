extension StringCasing on String {
  /// Capitalises the first letter of each word, leaving the rest untouched so
  /// acronyms (e.g. "USA") stay intact. Radio Browser tags come back lowercase.
  String get titleCase => split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}
