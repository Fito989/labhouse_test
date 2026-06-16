import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../domain/entities/country.dart';
import '../../../../domain/entities/station.dart';

enum SearchStatus { idle, loading, success, empty, failure }

/// A single immutable snapshot of the search screen. Uses a status enum rather
/// than sealed subclasses because the filter facets (tags/countries) and the
/// current selection are orthogonal to the result status and shown together.
class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.idle,
    this.stations = const [],
    this.query = '',
    this.selectedTag,
    this.selectedCountry,
    this.tags = const [],
    this.countries = const [],
    this.failure,
  });

  final SearchStatus status;
  final List<Station> stations;
  final String query;
  final String? selectedTag;
  final String? selectedCountry;
  final List<String> tags;
  final List<Country> countries;
  final Failure? failure;

  @override
  List<Object?> get props => [
    status,
    stations,
    query,
    selectedTag,
    selectedCountry,
    tags,
    countries,
    failure,
  ];
}
