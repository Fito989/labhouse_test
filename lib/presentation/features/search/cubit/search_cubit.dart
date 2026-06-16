import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../domain/entities/country.dart';
import '../../../../domain/entities/station.dart';
import '../../../../domain/entities/station_filter.dart';
import '../../../../domain/usecases/get_countries.dart';
import '../../../../domain/usecases/get_tags.dart';
import '../../../../domain/usecases/search_stations.dart';
import 'search_state.dart';

/// Drives search & filter (F2). Debounces text input and guards against stale
/// responses with a monotonic request id so a slow earlier query can never
/// overwrite fresher results.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._search, this._getTags, this._getCountries)
    : super(const SearchState());

  final SearchStations _search;
  final GetTags _getTags;
  final GetCountries _getCountries;

  static const Duration _debounceDelay = Duration(milliseconds: 350);

  Timer? _debounce;
  int _requestId = 0;

  String _query = '';
  String? _tag;
  String? _country;
  List<String> _tags = const [];
  List<Country> _countries = const [];

  /// Loads filter facets once; re-emits so the chips/dropdown appear.
  Future<void> loadFacets() async {
    final tagsResult = await _getTags(40);
    final countriesResult = await _getCountries();
    _tags = switch (tagsResult) {
      Ok(value: final v) => v,
      Err() => const [],
    };
    _countries = switch (countriesResult) {
      Ok(value: final v) => v,
      Err() => const [],
    };
    if (isClosed) return;
    emit(_build(status: state.status, stations: state.stations));
  }

  void queryChanged(String query) {
    _query = query;
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, _run);
  }

  void toggleTag(String tag) {
    _tag = _tag == tag ? null : tag;
    _run();
  }

  void selectCountry(String? country) {
    _country = country;
    _run();
  }

  void clearFilters() {
    _query = '';
    _tag = null;
    _country = null;
    _debounce?.cancel();
    emit(_build(status: SearchStatus.idle));
  }

  Future<void> retry() => _run();

  Future<void> _run() async {
    if (_query.trim().isEmpty && _tag == null && _country == null) {
      emit(_build(status: SearchStatus.idle));
      return;
    }
    final id = ++_requestId;
    emit(_build(status: SearchStatus.loading));

    final filter = StationFilter(
      query: _query.trim().isEmpty ? null : _query.trim(),
      tag: _tag,
      country: _country,
    );
    final result = await _search(filter);
    if (id != _requestId || isClosed) return; // stale or disposed

    emit(switch (result) {
      Ok(value: final list) when list.isEmpty => _build(
        status: SearchStatus.empty,
      ),
      Ok(value: final list) => _build(
        status: SearchStatus.success,
        stations: list,
      ),
      Err(failure: final f) => _build(status: SearchStatus.failure, failure: f),
    });
  }

  SearchState _build({
    required SearchStatus status,
    List<Station> stations = const [],
    Failure? failure,
  }) {
    return SearchState(
      status: status,
      stations: stations,
      query: _query,
      selectedTag: _tag,
      selectedCountry: _country,
      tags: _tags,
      countries: _countries,
      failure: failure,
    );
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
