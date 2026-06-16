import '../extensions/string_casing.dart';

/// Localized display names for the search filters.
///
/// Radio Browser returns country and genre data in English only. These maps
/// translate the common cases so the country dropdown and genre chips read
/// naturally in the active language, falling back to the original text
/// (title-cased) for anything not listed — so an unmapped value still looks
/// fine, just untranslated.

/// ISO 3166-1 alpha-2 → (English, Spanish) display names. Covers the countries
/// that realistically carry stations; the long tail falls back to the API name.
const Map<String, (String en, String es)> _countries = {
  // Europe
  'AD': ('Andorra', 'Andorra'),
  'AL': ('Albania', 'Albania'),
  'AT': ('Austria', 'Austria'),
  'BA': ('Bosnia and Herzegovina', 'Bosnia y Herzegovina'),
  'BE': ('Belgium', 'Bélgica'),
  'BG': ('Bulgaria', 'Bulgaria'),
  'BY': ('Belarus', 'Bielorrusia'),
  'CH': ('Switzerland', 'Suiza'),
  'CY': ('Cyprus', 'Chipre'),
  'CZ': ('Czechia', 'Chequia'),
  'DE': ('Germany', 'Alemania'),
  'DK': ('Denmark', 'Dinamarca'),
  'EE': ('Estonia', 'Estonia'),
  'ES': ('Spain', 'España'),
  'FI': ('Finland', 'Finlandia'),
  'FR': ('France', 'Francia'),
  'GB': ('United Kingdom', 'Reino Unido'),
  'GR': ('Greece', 'Grecia'),
  'HR': ('Croatia', 'Croacia'),
  'HU': ('Hungary', 'Hungría'),
  'IE': ('Ireland', 'Irlanda'),
  'IS': ('Iceland', 'Islandia'),
  'IT': ('Italy', 'Italia'),
  'LT': ('Lithuania', 'Lituania'),
  'LU': ('Luxembourg', 'Luxemburgo'),
  'LV': ('Latvia', 'Letonia'),
  'MD': ('Moldova', 'Moldavia'),
  'ME': ('Montenegro', 'Montenegro'),
  'MK': ('North Macedonia', 'Macedonia del Norte'),
  'MT': ('Malta', 'Malta'),
  'NL': ('Netherlands', 'Países Bajos'),
  'NO': ('Norway', 'Noruega'),
  'PL': ('Poland', 'Polonia'),
  'PT': ('Portugal', 'Portugal'),
  'RO': ('Romania', 'Rumanía'),
  'RS': ('Serbia', 'Serbia'),
  'RU': ('Russia', 'Rusia'),
  'SE': ('Sweden', 'Suecia'),
  'SI': ('Slovenia', 'Eslovenia'),
  'SK': ('Slovakia', 'Eslovaquia'),
  'UA': ('Ukraine', 'Ucrania'),
  'XK': ('Kosovo', 'Kosovo'),
  // Americas
  'AR': ('Argentina', 'Argentina'),
  'BO': ('Bolivia', 'Bolivia'),
  'BR': ('Brazil', 'Brasil'),
  'CA': ('Canada', 'Canadá'),
  'CL': ('Chile', 'Chile'),
  'CO': ('Colombia', 'Colombia'),
  'CR': ('Costa Rica', 'Costa Rica'),
  'CU': ('Cuba', 'Cuba'),
  'DO': ('Dominican Republic', 'República Dominicana'),
  'EC': ('Ecuador', 'Ecuador'),
  'GT': ('Guatemala', 'Guatemala'),
  'HN': ('Honduras', 'Honduras'),
  'JM': ('Jamaica', 'Jamaica'),
  'MX': ('Mexico', 'México'),
  'NI': ('Nicaragua', 'Nicaragua'),
  'PA': ('Panama', 'Panamá'),
  'PE': ('Peru', 'Perú'),
  'PR': ('Puerto Rico', 'Puerto Rico'),
  'PY': ('Paraguay', 'Paraguay'),
  'SV': ('El Salvador', 'El Salvador'),
  'US': ('United States', 'Estados Unidos'),
  'UY': ('Uruguay', 'Uruguay'),
  'VE': ('Venezuela', 'Venezuela'),
  // Asia & Middle East
  'AE': ('United Arab Emirates', 'Emiratos Árabes Unidos'),
  'AF': ('Afghanistan', 'Afganistán'),
  'AM': ('Armenia', 'Armenia'),
  'AZ': ('Azerbaijan', 'Azerbaiyán'),
  'BD': ('Bangladesh', 'Bangladés'),
  'CN': ('China', 'China'),
  'GE': ('Georgia', 'Georgia'),
  'HK': ('Hong Kong', 'Hong Kong'),
  'ID': ('Indonesia', 'Indonesia'),
  'IL': ('Israel', 'Israel'),
  'IN': ('India', 'India'),
  'IQ': ('Iraq', 'Irak'),
  'IR': ('Iran', 'Irán'),
  'JO': ('Jordan', 'Jordania'),
  'JP': ('Japan', 'Japón'),
  'KH': ('Cambodia', 'Camboya'),
  'KP': ('North Korea', 'Corea del Norte'),
  'KR': ('South Korea', 'Corea del Sur'),
  'KW': ('Kuwait', 'Kuwait'),
  'KZ': ('Kazakhstan', 'Kazajistán'),
  'LB': ('Lebanon', 'Líbano'),
  'LK': ('Sri Lanka', 'Sri Lanka'),
  'MY': ('Malaysia', 'Malasia'),
  'NP': ('Nepal', 'Nepal'),
  'PH': ('Philippines', 'Filipinas'),
  'PK': ('Pakistan', 'Pakistán'),
  'QA': ('Qatar', 'Catar'),
  'SA': ('Saudi Arabia', 'Arabia Saudí'),
  'SG': ('Singapore', 'Singapur'),
  'SY': ('Syria', 'Siria'),
  'TH': ('Thailand', 'Tailandia'),
  'TR': ('Turkey', 'Turquía'),
  'TW': ('Taiwan', 'Taiwán'),
  'UZ': ('Uzbekistan', 'Uzbekistán'),
  'VN': ('Vietnam', 'Vietnam'),
  // Africa
  'AO': ('Angola', 'Angola'),
  'CD': ('DR Congo', 'RD del Congo'),
  'CI': ('Ivory Coast', 'Costa de Marfil'),
  'CM': ('Cameroon', 'Camerún'),
  'DZ': ('Algeria', 'Argelia'),
  'EG': ('Egypt', 'Egipto'),
  'ET': ('Ethiopia', 'Etiopía'),
  'GH': ('Ghana', 'Ghana'),
  'KE': ('Kenya', 'Kenia'),
  'MA': ('Morocco', 'Marruecos'),
  'MG': ('Madagascar', 'Madagascar'),
  'ML': ('Mali', 'Malí'),
  'MZ': ('Mozambique', 'Mozambique'),
  'NG': ('Nigeria', 'Nigeria'),
  'SN': ('Senegal', 'Senegal'),
  'TN': ('Tunisia', 'Túnez'),
  'TZ': ('Tanzania', 'Tanzania'),
  'UG': ('Uganda', 'Uganda'),
  'ZA': ('South Africa', 'Sudáfrica'),
  'ZM': ('Zambia', 'Zambia'),
  'ZW': ('Zimbabwe', 'Zimbabue'),
  // Oceania
  'AU': ('Australia', 'Australia'),
  'FJ': ('Fiji', 'Fiyi'),
  'NZ': ('New Zealand', 'Nueva Zelanda'),
};

/// Common genre tags → (English, Spanish). Most genres are identical across
/// languages and are left to the [StringCasing.titleCase] fallback; this map
/// only carries the ones that differ or need tidier casing (R&B, EDM, …).
const Map<String, (String en, String es)> _genres = {
  'classic rock': ('Classic Rock', 'Rock clásico'),
  'classical': ('Classical', 'Clásica'),
  'news': ('News', 'Noticias'),
  'talk': ('Talk', 'Hablado'),
  'sports': ('Sports', 'Deportes'),
  'electronic': ('Electronic', 'Electrónica'),
  'edm': ('EDM', 'EDM'),
  'ambient': ('Ambient', 'Ambiental'),
  'oldies': ('Oldies', 'Clásicos'),
  '80s': ('80s', 'Años 80'),
  '90s': ('90s', 'Años 90'),
  '70s': ('70s', 'Años 70'),
  '60s': ('60s', 'Años 60'),
  'hits': ('Hits', 'Éxitos'),
  'top 40': ('Top 40', 'Top 40'),
  'alternative': ('Alternative', 'Alternativa'),
  'rnb': ('R&B', 'R&B'),
  'latin': ('Latin', 'Latina'),
  'gospel': ('Gospel', 'Góspel'),
  'christian': ('Christian', 'Cristiana'),
  'religious': ('Religious', 'Religiosa'),
  'world': ('World', 'Música del mundo'),
  'soundtrack': ('Soundtrack', 'Bandas sonoras'),
  'easy listening': ('Easy Listening', 'Música ligera'),
  'adult contemporary': ('Adult Contemporary', 'Adulto contemporáneo'),
  'variety': ('Variety', 'Variedad'),
  'community': ('Community', 'Comunitaria'),
  'public radio': ('Public Radio', 'Radio pública'),
  'college': ('College', 'Universitaria'),
  'christmas': ('Christmas', 'Navidad'),
  'meditation': ('Meditation', 'Meditación'),
};

/// Localized country name for an ISO [code], falling back to the API-provided
/// English [name] (title-cased) when the code isn't in the table.
String localizedCountry(String code, String name, String lang) {
  final entry = _countries[code.toUpperCase()];
  if (entry == null) return name.titleCase;
  return lang == 'es' ? entry.$2 : entry.$1;
}

/// Localized genre label, falling back to the title-cased original.
String localizedGenre(String tag, String lang) {
  final entry = _genres[tag.toLowerCase()];
  if (entry == null) return tag.titleCase;
  return lang == 'es' ? entry.$2 : entry.$1;
}
