import 'package:equatable/equatable.dart';

/// A country offered in the search filters. [code] is the ISO 3166-1 alpha-2
/// code (may be empty for a few odd Radio Browser entries); [name] is the
/// English name returned by the API and is what we send back as the filter
/// value. The UI maps [code] to a localized display name (see `geo_names.dart`).
class Country extends Equatable {
  const Country({required this.code, required this.name});

  final String code;
  final String name;

  @override
  List<Object?> get props => [code, name];
}
