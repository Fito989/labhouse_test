import 'package:equatable/equatable.dart';

import '../../core/constants/api_constants.dart';

enum StationOrder { votes, clickCount, name }

/// Query parameters for browsing/searching the catalog. Drives both search
/// (F2) and pagination (page/offset).
class StationFilter extends Equatable {
  const StationFilter({
    this.query,
    this.tag,
    this.country,
    this.language,
    this.order = StationOrder.votes,
    this.page = 0,
    this.pageSize = ApiConstants.defaultPageSize,
  });

  final String? query;
  final String? tag;
  final String? country;
  final String? language;
  final StationOrder order;
  final int page;
  final int pageSize;

  int get offset => page * pageSize;

  bool get isEmpty =>
      (query == null || query!.trim().isEmpty) &&
      tag == null &&
      country == null &&
      language == null;

  StationFilter nextPage() => StationFilter(
    query: query,
    tag: tag,
    country: country,
    language: language,
    order: order,
    page: page + 1,
    pageSize: pageSize,
  );

  @override
  List<Object?> get props => [
    query,
    tag,
    country,
    language,
    order,
    page,
    pageSize,
  ];
}
