import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Returns a fully populated Search Box context item.
JsonMap searchBoxContextItem({
  String id = 'country.1',
  String name = 'Germany',
}) => <String, Object?>{
  'id': id,
  'name': name,
  'country_code': 'DE',
  'country_code_alpha_3': 'DEU',
  'region_code': 'BE',
  'region_code_full': 'DE-BE',
  'address_number': '12',
  'street_name': 'Invalidenstraße',
};

/// Returns a Search Box context containing every documented layer.
JsonMap searchBoxContext() => <String, Object?>{
  'country': searchBoxContextItem(),
  'region': searchBoxContextItem(id: 'region.1', name: 'Berlin'),
  'postcode': searchBoxContextItem(id: 'postcode.1', name: '10115'),
  'district': searchBoxContextItem(id: 'district.1', name: 'Mitte'),
  'place': searchBoxContextItem(id: 'place.1', name: 'Berlin'),
  'locality': searchBoxContextItem(id: 'locality.1', name: 'Mitte'),
  'neighborhood': searchBoxContextItem(
    id: 'neighborhood.1',
    name: 'Scheunenviertel',
  ),
  'block': searchBoxContextItem(id: 'block.1', name: 'Block A'),
  'address': searchBoxContextItem(id: 'address.1', name: 'Office'),
  'street': searchBoxContextItem(id: 'street.1', name: 'Invalidenstraße'),
  'custom': searchBoxContextItem(id: 'custom.1', name: 'Custom'),
};

/// Returns fully populated Search Box metadata.
JsonMap searchBoxMetadata() => <String, Object?>{
  'phone': '+49 30 1234',
  'website': 'https://example.test',
  'rating': 4.5,
  'wheelchair_accessible': true,
  'popularity': 0.8,
  'open_hours': <String, Object?>{
    'open_now': true,
    'periods': <Object?>['09:00-18:00'],
  },
  'reading': <String, Object?>{'ja-Kana': 'ベルリン'},
  'photos': <Object?>[
    <String, Object?>{'url': 'https://example.test/photo.jpg'},
  ],
  'reviews': <Object?>[
    <String, Object?>{'rating': 5},
  ],
  'description': 'A useful place',
  'price': r'$$',
};

/// Returns a fully populated Search Box suggestion.
JsonMap searchBoxSuggestion() => <String, Object?>{
  'name': 'Mapbox Berlin',
  'name_preferred': 'Mapbox',
  'name_local': <String, Object?>{'de': 'Mapbox Berlin', 'en': 'Mapbox Berlin'},
  'mapbox_id': 'dXJuOm1ieHBvaTox',
  'feature_type': 'poi',
  'address': '12 Invalidenstraße',
  'full_address': '12 Invalidenstraße, 10115 Berlin, Germany',
  'place_formatted': 'Berlin, Germany',
  'context': searchBoxContext(),
  'language': 'en',
  'maki': 'marker',
  'poi_category': <Object?>['office', 'technology'],
  'poi_category_ids': <Object?>['office', 'technology_company'],
  'brand': <Object?>['Mapbox'],
  'brand_id': <Object?>['mapbox'],
  'external_ids': <String, Object?>{'foursquare': 'abc'},
  'metadata': searchBoxMetadata(),
  'operational_status': 'active',
  'distance': 125,
  'eta': 3.5,
  'added_distance': 17,
  'added_time': 1.2,
};

/// Returns fully populated Search Box feature properties.
JsonMap searchBoxProperties() => <String, Object?>{
  'name': 'Mapbox Berlin',
  'name_preferred': 'Mapbox',
  'name_local': <String, Object?>{'de': 'Mapbox Berlin'},
  'mapbox_id': 'dXJuOm1ieHBvaTox',
  'feature_type': 'poi',
  'address': '12 Invalidenstraße',
  'full_address': '12 Invalidenstraße, 10115 Berlin, Germany',
  'place_formatted': 'Berlin, Germany',
  'context': searchBoxContext(),
  'coordinates': <String, Object?>{
    'longitude': 13.3777,
    'latitude': 52.5163,
    'accuracy': 'rooftop',
    'routable_points': <Object?>[
      <String, Object?>{
        'name': 'main',
        'longitude': 13.3778,
        'latitude': 52.5164,
        'note': 'Use the courtyard entrance',
      },
    ],
  },
  'bbox': <Object?>[13.3, 52.4, 13.5, 52.6],
  'language': 'en',
  'maki': 'marker',
  'poi_category': <Object?>['office'],
  'poi_category_ids': <Object?>['office'],
  'brand': <Object?>['Mapbox'],
  'brand_id': <Object?>['mapbox'],
  'external_ids': <String, Object?>{'foursquare': 'abc'},
  'metadata': searchBoxMetadata(),
  'operational_status': 'active',
  'distance': 125,
  'eta': 3.5,
};

/// Returns one complete Search Box GeoJSON feature.
JsonMap searchBoxFeature() => <String, Object?>{
  'type': 'Feature',
  'geometry': <String, Object?>{
    'type': 'Point',
    'coordinates': <Object?>[13.3777, 52.5163],
  },
  'properties': searchBoxProperties(),
};

/// Returns a fully populated Geocoding context item.
JsonMap geocodingContextItem({
  String mapboxId = 'country.1',
  String name = 'Germany',
  bool nested = false,
}) {
  return <String, Object?>{
    'mapbox_id': mapboxId,
    'name': name,
    'wikidata_id': 'Q183',
    'country_code': 'DE',
    'country_code_alpha_3': 'DEU',
    'region_code': 'BE',
    'region_code_full': 'DE-BE',
    'address_number': '12',
    'street_name': 'Invalidenstraße',
    'designator': 'Suite',
    'identifier': '4A',
    'extrapolated': false,
    if (!nested)
      'alternate': geocodingContextItem(
        mapboxId: '$mapboxId.alt',
        name: '$name alternate',
        nested: true,
      ),
    'translations': <String, Object?>{
      'de': <String, Object?>{'language': 'de', 'name': '$name DE'},
      'fr': <String, Object?>{'language': 'fr', 'name': '$name FR'},
    },
  };
}

/// Returns a Geocoding context containing every documented layer.
JsonMap geocodingContext() => <String, Object?>{
  'country': geocodingContextItem(),
  'region': geocodingContextItem(mapboxId: 'region.1', name: 'Berlin'),
  'postcode': geocodingContextItem(mapboxId: 'postcode.1', name: '10115'),
  'district': geocodingContextItem(mapboxId: 'district.1', name: 'Mitte'),
  'place': geocodingContextItem(mapboxId: 'place.1', name: 'Berlin'),
  'locality': geocodingContextItem(mapboxId: 'locality.1', name: 'Mitte'),
  'neighborhood': geocodingContextItem(
    mapboxId: 'neighborhood.1',
    name: 'Scheunenviertel',
  ),
  'block': geocodingContextItem(mapboxId: 'block.1', name: 'Block A'),
  'address': geocodingContextItem(mapboxId: 'address.1', name: 'Office'),
  'street': geocodingContextItem(mapboxId: 'street.1', name: 'Invalidenstraße'),
  'secondary_address': geocodingContextItem(
    mapboxId: 'secondary.1',
    name: 'Suite 4A',
  ),
  'custom': geocodingContextItem(mapboxId: 'custom.1', name: 'Custom'),
};

/// Returns fully populated Geocoding feature properties.
JsonMap geocodingProperties() => <String, Object?>{
  'mapbox_id': 'dXJuOm1ieGFkcjox',
  'feature_type': 'address',
  'name': '12 Invalidenstraße',
  'name_preferred': 'Mapbox Berlin',
  'place_formatted': '10115 Berlin, Germany',
  'full_address': '12 Invalidenstraße, 10115 Berlin, Germany',
  'context': geocodingContext(),
  'coordinates': <String, Object?>{
    'longitude': 13.3777,
    'latitude': 52.5163,
    'accuracy': 'rooftop',
    'routable_points': <Object?>[
      <String, Object?>{
        'name': 'entrance',
        'longitude': 13.3778,
        'latitude': 52.5164,
      },
    ],
  },
  'bbox': <Object?>[13.3, 52.4, 13.5, 52.6],
  'match_code': <String, Object?>{
    'secondary_address': 'matched',
    'address_number': 'matched',
    'street': 'matched',
    'postcode': 'matched',
    'place': 'matched',
    'region': 'matched',
    'locality': 'matched',
    'country': 'matched',
    'confidence': 'exact',
  },
  'reading': <String, Object?>{'ja-Kana': 'ベルリン', 'ja-Latn': 'Berurin'},
};

/// Returns one complete Geocoding GeoJSON feature.
JsonMap geocodingFeature() => <String, Object?>{
  'id': 'dXJuOm1ieGFkcjox',
  'type': 'Feature',
  'geometry': <String, Object?>{
    'type': 'Point',
    'coordinates': <Object?>[13.3777, 52.5163],
  },
  'properties': geocodingProperties(),
};

/// Returns one complete Geocoding feature collection.
JsonMap geocodingCollection() => <String, Object?>{
  'type': 'FeatureCollection',
  'features': <Object?>[geocodingFeature()],
  'attribution': 'NOTICE: Mapbox attribution',
};

/// Returns a complete Places API weekly activity profile.
JsonMap placesActivityScore() => <String, Object?>{
  'mon': <Object?>[1, 2],
  'tue': <Object?>[3, 4],
  'wed': <Object?>[5, 6],
  'thu': <Object?>[7, 8],
  'fri': <Object?>[9, 10],
  'sat': <Object?>[11, 12],
  'sun': <Object?>[13, 14],
};

/// Returns a fully populated Places API record.
JsonMap placeFixture() => <String, Object?>{
  'mapbox_id': 'dXJuOm1ieHBvaToz',
  'name': 'Mapbox Berlin',
  'full_address': '12 Invalidenstraße, 10115 Berlin, Germany',
  'brand': 'Mapbox',
  'primary_category': 'office',
  'categories': <Object?>['office', 'technology_company'],
  'opening_hours': 'Mo-Fr 09:00-18:00',
  'permanently_closed': false,
  'phone': '+49 30 1234',
  'website': 'https://example.test',
  'status': 'active',
  'created_at': '2025-01-02T03:04:05Z',
  'updated_at': '2026-02-03T04:05:06+01:00',
  'score': <String, Object?>{'closed': 0.1, 'reality': 0.9, 'popularity': 0.8},
  'coordinates': <String, Object?>{
    'latitude': 52.5163,
    'longitude': 13.3777,
    'source': 'poi',
    'routable_points': <Object?>[
      <String, Object?>{
        'name': 'driving',
        'latitude': 52.5164,
        'longitude': 13.3778,
      },
    ],
  },
  'address': <String, Object?>{
    'mapbox_id': 'dXJuOm1ieGFkcjoz',
    'address_line_1': '12 Invalidenstraße',
    'address_number': '12',
    'unit': '4A',
    'street_name': 'Invalidenstraße',
    'building_name': 'Mapbox Office',
    'neighborhood': 'Scheunenviertel',
    'neighborhood_id': 'neighborhood.1',
    'locality': 'Mitte',
    'locality_id': 'locality.1',
    'city': 'Berlin',
    'city_id': 'place.1',
    'postcode': '10115',
    'postcode_id': 'postcode.1',
    'region': 'Berlin',
    'region_code_full': 'DE-BE',
    'country': 'Germany',
    'country_code': 'DE',
    'country_id': 'country.1',
    'tags': <String, Object?>{'source': 'survey', 'verified': true},
  },
  'attributes': <String, Object?>{
    'wheelchair_accessible': true,
    'services': <Object?>['wifi'],
  },
  'building': <String, Object?>{
    'mapbox_id': 'building.1',
    'tags': <String, Object?>{'levels': 6},
  },
  'telemetry': <String, Object?>{
    'activity_score': placesActivityScore(),
    'tags': <String, Object?>{'names': 'Mapbox', 'timezone': 'Europe/Berlin'},
  },
  'photos': <Object?>[
    <String, Object?>{
      'url': 'https://example.test/photo.jpg',
      'width': 1200,
      'height': 800,
      'source': 'web',
    },
  ],
  'preview_extension': <String, Object?>{'retained': true},
};
