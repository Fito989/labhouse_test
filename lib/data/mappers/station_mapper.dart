import '../../domain/entities/station.dart';
import '../models/station_dto.dart';

extension StationDtoMapper on StationDto {
  Station toEntity() => Station(
    uuid: uuid,
    name: name,
    streamUrl: streamUrl,
    faviconUrl: favicon,
    country: country,
    countryCode: countryCode,
    codec: codec,
    bitrate: bitrate,
    tags: tags,
    votes: votes,
    isHealthy: lastCheckOk,
  );
}

extension StationEntityMapper on Station {
  StationDto toDto() => StationDto(
    uuid: uuid,
    name: name,
    streamUrl: streamUrl,
    favicon: faviconUrl,
    country: country,
    countryCode: countryCode,
    codec: codec,
    bitrate: bitrate,
    tags: tags,
    votes: votes,
    lastCheckOk: isHealthy,
  );
}
