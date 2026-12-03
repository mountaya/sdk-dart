// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../data_schema.dart' as data_schema;
import '../../transport/contracts/operation_caller.dart';
import '../../transport/contracts/operation_declaration.dart';
import '../../transport/contracts/request_options.dart';

/// The facts of `analyzeGeometry` the transport reads, as `sdk/model.json`
/// states them, its document the one sent where the caller selects nothing.
const DataOperation analyzeGeometryDeclaration = DataOperation(
  name: 'analyzeGeometry',
  inputType: 'AnalyzeGeometryInput!',
  resultType: 'AnalyzeGeometryResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query AnalyzeGeometry($input: AnalyzeGeometryInput!) {
  analyzeGeometry(input: $input) {
    analysis {
      elevation {
        altitude {
          max
          min
        }
        ascent
        descent
        gradient {
          max
          min
        }
      }
      elevations
      slopeInfo {
        fromIndex
        toIndex
        value
      }
      speedInfo {
        fromIndex
        toIndex
        value
      }
      surfaceInfo {
        fromIndex
        toIndex
        value
      }
      trailDifficultyInfo {
        fromIndex
        toIndex
        value
      }
      wayTypeInfo {
        fromIndex
        toIndex
        value
      }
      advisories {
        tollway
        restrictedAccess
        tollwayInfo {
          fromIndex
          toIndex
          value
        }
        roadAccessInfo {
          fromIndex
          toIndex
          values
        }
      }
    }
    duration
  }
}
''',
  selection: analyzeGeometryFieldTree,
);

/// Every field of `AnalyzeGeometryResult`, the result of `analyzeGeometry`, in
/// the schema's order: its full selection, in the form a `select` is written
/// in.
const core.Map<core.String, core.Object?> analyzeGeometryFieldTree = {
  'analysis': {
    'elevation': {
      'altitude': {'max': true, 'min': true},
      'ascent': true,
      'descent': true,
      'gradient': {'max': true, 'min': true},
    },
    'elevations': true,
    'slopeInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
    'speedInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
    'surfaceInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
    'trailDifficultyInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
    'wayTypeInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
    'advisories': {
      'tollway': true,
      'restrictedAccess': true,
      'tollwayInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
      'roadAccessInfo': {'fromIndex': true, 'toIndex': true, 'values': true},
    },
  },
  'duration': true,
};

/// The facts of `directions` the transport reads, as `sdk/model.json` states
/// them, its document the one sent where the caller selects nothing.
const DataOperation directionsDeclaration = DataOperation(
  name: 'directions',
  inputType: 'DirectionsInput!',
  resultType: 'DirectionsResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query Directions($input: DirectionsInput!) {
  directions(input: $input) {
    routes {
      distance
      duration
      elevation {
        altitude {
          max
          min
        }
        ascent
        descent
        gradient {
          max
          min
        }
      }
      geometry
      analysis {
        elevation {
          altitude {
            max
            min
          }
          ascent
          descent
          gradient {
            max
            min
          }
        }
        elevations
        slopeInfo {
          fromIndex
          toIndex
          value
        }
        speedInfo {
          fromIndex
          toIndex
          value
        }
        surfaceInfo {
          fromIndex
          toIndex
          value
        }
        trailDifficultyInfo {
          fromIndex
          toIndex
          value
        }
        wayTypeInfo {
          fromIndex
          toIndex
          value
        }
        advisories {
          tollway
          restrictedAccess
          tollwayInfo {
            fromIndex
            toIndex
            value
          }
          roadAccessInfo {
            fromIndex
            toIndex
            values
          }
        }
      }
      avoidance
      summary
      steps {
        fromIndex
        toIndex
        type
        name
        distance
        duration
        exitNumber
      }
    }
  }
}
''',
  selection: directionsFieldTree,
);

/// Every field of `DirectionsResult`, the result of `directions`, in the
/// schema's order: its full selection, in the form a `select` is written in.
const core.Map<core.String, core.Object?> directionsFieldTree = {
  'routes': {
    'distance': true,
    'duration': true,
    'elevation': {
      'altitude': {'max': true, 'min': true},
      'ascent': true,
      'descent': true,
      'gradient': {'max': true, 'min': true},
    },
    'geometry': true,
    'analysis': {
      'elevation': {
        'altitude': {'max': true, 'min': true},
        'ascent': true,
        'descent': true,
        'gradient': {'max': true, 'min': true},
      },
      'elevations': true,
      'slopeInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
      'speedInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
      'surfaceInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
      'trailDifficultyInfo': {
        'fromIndex': true,
        'toIndex': true,
        'value': true,
      },
      'wayTypeInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
      'advisories': {
        'tollway': true,
        'restrictedAccess': true,
        'tollwayInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
        'roadAccessInfo': {'fromIndex': true, 'toIndex': true, 'values': true},
      },
    },
    'avoidance': true,
    'summary': true,
    'steps': {
      'fromIndex': true,
      'toIndex': true,
      'type': true,
      'name': true,
      'distance': true,
      'duration': true,
      'exitNumber': true,
    },
  },
};

/// The facts of `exportItinerary` the transport reads, as `sdk/model.json`
/// states them, its document the one sent where the caller selects nothing.
const DataOperation exportItineraryDeclaration = DataOperation(
  name: 'exportItinerary',
  inputType: 'ExportItineraryInput!',
  resultType: 'ExportItineraryResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query ExportItinerary($input: ExportItineraryInput!) {
  exportItinerary(input: $input) {
    url
    filename
    format
    expiresAt
  }
}
''',
  selection: exportItineraryFieldTree,
);

/// Every field of `ExportItineraryResult`, the result of `exportItinerary`, in
/// the schema's order: its full selection, in the form a `select` is written
/// in.
const core.Map<core.String, core.Object?> exportItineraryFieldTree = {
  'url': true,
  'filename': true,
  'format': true,
  'expiresAt': true,
};

/// The facts of `geocode` the transport reads, as `sdk/model.json` states them,
/// its document the one sent where the caller selects nothing.
const DataOperation geocodeDeclaration = DataOperation(
  name: 'geocode',
  inputType: 'GeocodeInput!',
  resultType: 'GeocodeResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query Geocode($input: GeocodeInput!) {
  geocode(input: $input) {
    count
    places {
      osm {
        id
        type
        key
        value
      }
      name
      label
      layer
      category
      point
      bounds
      country
      countryName
      region
      county
      city
      postcode
      street
      houseNumber
    }
  }
}
''',
  selection: geocodeFieldTree,
);

/// Every field of `GeocodeResult`, the result of `geocode`, in the schema's
/// order: its full selection, in the form a `select` is written in.
const core.Map<core.String, core.Object?> geocodeFieldTree = {
  'count': true,
  'places': {
    'osm': {'id': true, 'type': true, 'key': true, 'value': true},
    'name': true,
    'label': true,
    'layer': true,
    'category': true,
    'point': true,
    'bounds': true,
    'country': true,
    'countryName': true,
    'region': true,
    'county': true,
    'city': true,
    'postcode': true,
    'street': true,
    'houseNumber': true,
  },
};

/// The facts of `isochrones` the transport reads, as `sdk/model.json` states
/// them, its document the one sent where the caller selects nothing.
const DataOperation isochronesDeclaration = DataOperation(
  name: 'isochrones',
  inputType: 'IsochronesInput!',
  resultType: 'IsochronesResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query Isochrones($input: IsochronesInput!) {
  isochrones(input: $input) {
    isochrones {
      value
      area
      reachFactor
      center
      geometry
    }
  }
}
''',
  selection: isochronesFieldTree,
);

/// Every field of `IsochronesResult`, the result of `isochrones`, in the
/// schema's order: its full selection, in the form a `select` is written in.
const core.Map<core.String, core.Object?> isochronesFieldTree = {
  'isochrones': {
    'value': true,
    'area': true,
    'reachFactor': true,
    'center': true,
    'geometry': true,
  },
};

/// The facts of `itinerary` the transport reads, as `sdk/model.json` states
/// them, its document the one sent where the caller selects nothing.
const DataOperation itineraryDeclaration = DataOperation(
  name: 'itinerary',
  inputType: 'ItineraryInput!',
  resultType: 'ItineraryResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query Itinerary($input: ItineraryInput!) {
  itinerary(input: $input) {
    id
    name
    description
    activitySlug
    distance
    ascent
    isPrivate
    organizationId
    segments {
      id
      name
      description
      position
      groupId
      distance
      duration
      ascent
      descent
      altitude {
        max
        min
      }
      gradient {
        max
        min
      }
      geometry
    }
    waypoints {
      id
      name
      description
      position
      point
      amenities
      timing {
        cutoffAt
        stopDuration
      }
      contact {
        website
        phone
        email
        address
        openingHours
        bookingUrl
      }
      media {
        photos {
          url
          caption
        }
        links {
          label
          url
        }
      }
      properties {
        key
        label
        value
        format
      }
    }
    groups {
      id
      name
      color
      speed
    }
    segmentCount
    waypointCount
    groupCount
  }
}
''',
  selection: itineraryFieldTree,
);

/// Every field of `ItineraryResult`, the result of `itinerary`, in the schema's
/// order: its full selection, in the form a `select` is written in.
const core.Map<core.String, core.Object?> itineraryFieldTree = {
  'id': true,
  'name': true,
  'description': true,
  'activitySlug': true,
  'distance': true,
  'ascent': true,
  'isPrivate': true,
  'organizationId': true,
  'segments': {
    'id': true,
    'name': true,
    'description': true,
    'position': true,
    'groupId': true,
    'distance': true,
    'duration': true,
    'ascent': true,
    'descent': true,
    'altitude': {'max': true, 'min': true},
    'gradient': {'max': true, 'min': true},
    'geometry': true,
  },
  'waypoints': {
    'id': true,
    'name': true,
    'description': true,
    'position': true,
    'point': true,
    'amenities': true,
    'timing': {'cutoffAt': true, 'stopDuration': true},
    'contact': {
      'website': true,
      'phone': true,
      'email': true,
      'address': true,
      'openingHours': true,
      'bookingUrl': true,
    },
    'media': {
      'photos': {'url': true, 'caption': true},
      'links': {'label': true, 'url': true},
    },
    'properties': {'key': true, 'label': true, 'value': true, 'format': true},
  },
  'groups': {'id': true, 'name': true, 'color': true, 'speed': true},
  'segmentCount': true,
  'waypointCount': true,
  'groupCount': true,
};

/// The facts of `matrix` the transport reads, as `sdk/model.json` states them,
/// its document the one sent where the caller selects nothing.
const DataOperation matrixDeclaration = DataOperation(
  name: 'matrix',
  inputType: 'MatrixInput!',
  resultType: 'MatrixResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query Matrix($input: MatrixInput!) {
  matrix(input: $input) {
    durations
    distances
  }
}
''',
  selection: matrixFieldTree,
);

/// Every field of `MatrixResult`, the result of `matrix`, in the schema's
/// order: its full selection, in the form a `select` is written in.
const core.Map<core.String, core.Object?> matrixFieldTree = {
  'durations': true,
  'distances': true,
};

/// The facts of `pois` the transport reads, as `sdk/model.json` states them,
/// its document the one sent where the caller selects nothing.
const DataOperation poisDeclaration = DataOperation(
  name: 'pois',
  inputType: 'PoisInput!',
  resultType: 'PoisResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query Pois($input: PoisInput!) {
  pois(input: $input) {
    count
    pois {
      osm {
        id
        type
        key
        value
      }
      name
      category
      point
      elevation
      tags {
        key
        value
      }
      distanceMeters
      country
      countryName
      region
      city
    }
  }
}
''',
  selection: poisFieldTree,
);

/// Every field of `PoisResult`, the result of `pois`, in the schema's order:
/// its full selection, in the form a `select` is written in.
const core.Map<core.String, core.Object?> poisFieldTree = {
  'count': true,
  'pois': {
    'osm': {'id': true, 'type': true, 'key': true, 'value': true},
    'name': true,
    'category': true,
    'point': true,
    'elevation': true,
    'tags': {'key': true, 'value': true},
    'distanceMeters': true,
    'country': true,
    'countryName': true,
    'region': true,
    'city': true,
  },
};

/// The facts of `reverseGeocode` the transport reads, as `sdk/model.json`
/// states them, its document the one sent where the caller selects nothing.
const DataOperation reverseGeocodeDeclaration = DataOperation(
  name: 'reverseGeocode',
  inputType: 'ReverseGeocodeInput!',
  resultType: 'ReverseGeocodeResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query ReverseGeocode($input: ReverseGeocodeInput!) {
  reverseGeocode(input: $input) {
    point
    places {
      osm {
        id
        type
        key
        value
      }
      name
      label
      layer
      category
      point
      bounds
      country
      countryName
      region
      county
      city
      postcode
      street
      houseNumber
    }
    count
  }
}
''',
  selection: reverseGeocodeFieldTree,
);

/// Every field of `ReverseGeocodeResult`, the result of `reverseGeocode`, in
/// the schema's order: its full selection, in the form a `select` is written
/// in.
const core.Map<core.String, core.Object?> reverseGeocodeFieldTree = {
  'point': true,
  'places': {
    'osm': {'id': true, 'type': true, 'key': true, 'value': true},
    'name': true,
    'label': true,
    'layer': true,
    'category': true,
    'point': true,
    'bounds': true,
    'country': true,
    'countryName': true,
    'region': true,
    'county': true,
    'city': true,
    'postcode': true,
    'street': true,
    'houseNumber': true,
  },
  'count': true,
};

/// The facts of `search` the transport reads, as `sdk/model.json` states them,
/// its document the one sent where the caller selects nothing.
const DataOperation searchDeclaration = DataOperation(
  name: 'search',
  inputType: 'SearchInput!',
  resultType: 'SearchResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query Search($input: SearchInput!) {
  search(input: $input) {
    query
    language
    targets {
      places
      pois
      ways
      itineraries
      collections
      zones
    }
    places {
      count
      places {
        osm {
          id
          type
          key
          value
        }
        name
        label
        layer
        category
        point
        bounds
        country
        countryName
        region
        county
        city
        postcode
        street
        houseNumber
      }
    }
    pois {
      count
      pois {
        osm {
          id
          type
          key
          value
        }
        name
        category
        point
        elevation
        tags {
          key
          value
        }
        distanceMeters
        country
        countryName
        region
        city
      }
    }
    ways {
      count
      ways {
        osm {
          id
          type
          key
          value
        }
        name
        highway
        surface
        sacScale
        point
        bounds
        coordinates
        activityCompatible
        country
        countryName
        region
        city
      }
      activityApplied
    }
    itineraries {
      count
      itineraries {
        id
        name
        description
        distance
        ascent
        activitySlug
        start
        bounds
        isPrivate
        organizationId
        score
        matchedField
      }
    }
    collections {
      count
      collections {
        id
        name
        description
        count {
          itineraries
          zones
        }
        bounds
        isPrivate
        organizationId
        score
        matchedField
      }
    }
    zones {
      count
      zones {
        id
        name
        description
        level
        mode
        point
        bounds
        isPrivate
        organizationId
        score
        matchedField
      }
    }
    errors {
      target
      code
      message
    }
  }
}
''',
  selection: searchFieldTree,
);

/// Every field of `SearchResult`, the result of `search`, in the schema's
/// order: its full selection, in the form a `select` is written in.
const core.Map<core.String, core.Object?> searchFieldTree = {
  'query': true,
  'language': true,
  'targets': {
    'places': true,
    'pois': true,
    'ways': true,
    'itineraries': true,
    'collections': true,
    'zones': true,
  },
  'places': {
    'count': true,
    'places': {
      'osm': {'id': true, 'type': true, 'key': true, 'value': true},
      'name': true,
      'label': true,
      'layer': true,
      'category': true,
      'point': true,
      'bounds': true,
      'country': true,
      'countryName': true,
      'region': true,
      'county': true,
      'city': true,
      'postcode': true,
      'street': true,
      'houseNumber': true,
    },
  },
  'pois': {
    'count': true,
    'pois': {
      'osm': {'id': true, 'type': true, 'key': true, 'value': true},
      'name': true,
      'category': true,
      'point': true,
      'elevation': true,
      'tags': {'key': true, 'value': true},
      'distanceMeters': true,
      'country': true,
      'countryName': true,
      'region': true,
      'city': true,
    },
  },
  'ways': {
    'count': true,
    'ways': {
      'osm': {'id': true, 'type': true, 'key': true, 'value': true},
      'name': true,
      'highway': true,
      'surface': true,
      'sacScale': true,
      'point': true,
      'bounds': true,
      'coordinates': true,
      'activityCompatible': true,
      'country': true,
      'countryName': true,
      'region': true,
      'city': true,
    },
    'activityApplied': true,
  },
  'itineraries': {
    'count': true,
    'itineraries': {
      'id': true,
      'name': true,
      'description': true,
      'distance': true,
      'ascent': true,
      'activitySlug': true,
      'start': true,
      'bounds': true,
      'isPrivate': true,
      'organizationId': true,
      'score': true,
      'matchedField': true,
    },
  },
  'collections': {
    'count': true,
    'collections': {
      'id': true,
      'name': true,
      'description': true,
      'count': {'itineraries': true, 'zones': true},
      'bounds': true,
      'isPrivate': true,
      'organizationId': true,
      'score': true,
      'matchedField': true,
    },
  },
  'zones': {
    'count': true,
    'zones': {
      'id': true,
      'name': true,
      'description': true,
      'level': true,
      'mode': true,
      'point': true,
      'bounds': true,
      'isPrivate': true,
      'organizationId': true,
      'score': true,
      'matchedField': true,
    },
  },
  'errors': {'target': true, 'code': true, 'message': true},
};

/// The facts of `suggestions` the transport reads, as `sdk/model.json` states
/// them, its document the one sent where the caller selects nothing.
const DataOperation suggestionsDeclaration = DataOperation(
  name: 'suggestions',
  inputType: 'SuggestionsInput!',
  resultType: 'SuggestionsResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query Suggestions($input: SuggestionsInput!) {
  suggestions(input: $input) {
    routes {
      distance
      duration
      elevation {
        altitude {
          max
          min
        }
        ascent
        descent
        gradient {
          max
          min
        }
      }
      geometry
      analysis {
        elevation {
          altitude {
            max
            min
          }
          ascent
          descent
          gradient {
            max
            min
          }
        }
        elevations
        slopeInfo {
          fromIndex
          toIndex
          value
        }
        speedInfo {
          fromIndex
          toIndex
          value
        }
        surfaceInfo {
          fromIndex
          toIndex
          value
        }
        trailDifficultyInfo {
          fromIndex
          toIndex
          value
        }
        wayTypeInfo {
          fromIndex
          toIndex
          value
        }
        advisories {
          tollway
          restrictedAccess
          tollwayInfo {
            fromIndex
            toIndex
            value
          }
          roadAccessInfo {
            fromIndex
            toIndex
            values
          }
        }
      }
      summary
      steps {
        fromIndex
        toIndex
        type
        name
        distance
        duration
        exitNumber
      }
      seed
    }
  }
}
''',
  selection: suggestionsFieldTree,
);

/// Every field of `SuggestionsResult`, the result of `suggestions`, in the
/// schema's order: its full selection, in the form a `select` is written in.
const core.Map<core.String, core.Object?> suggestionsFieldTree = {
  'routes': {
    'distance': true,
    'duration': true,
    'elevation': {
      'altitude': {'max': true, 'min': true},
      'ascent': true,
      'descent': true,
      'gradient': {'max': true, 'min': true},
    },
    'geometry': true,
    'analysis': {
      'elevation': {
        'altitude': {'max': true, 'min': true},
        'ascent': true,
        'descent': true,
        'gradient': {'max': true, 'min': true},
      },
      'elevations': true,
      'slopeInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
      'speedInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
      'surfaceInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
      'trailDifficultyInfo': {
        'fromIndex': true,
        'toIndex': true,
        'value': true,
      },
      'wayTypeInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
      'advisories': {
        'tollway': true,
        'restrictedAccess': true,
        'tollwayInfo': {'fromIndex': true, 'toIndex': true, 'value': true},
        'roadAccessInfo': {'fromIndex': true, 'toIndex': true, 'values': true},
      },
    },
    'summary': true,
    'steps': {
      'fromIndex': true,
      'toIndex': true,
      'type': true,
      'name': true,
      'distance': true,
      'duration': true,
      'exitNumber': true,
    },
    'seed': true,
  },
};

/// The facts of `terrainGrid` the transport reads, as `sdk/model.json` states
/// them, its document the one sent where the caller selects nothing.
const DataOperation terrainGridDeclaration = DataOperation(
  name: 'terrainGrid',
  inputType: 'TerrainGridInput!',
  resultType: 'TerrainGridResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query TerrainGrid($input: TerrainGridInput!) {
  terrainGrid(input: $input) {
    count
    coveredCount
    zoom
    resolutionMeters
    cols
    rows
    cells {
      point
      elevation
      slope
      aspect
      aspectOctant
      steepnessBand
      distanceMeters
    }
  }
}
''',
  selection: terrainGridFieldTree,
);

/// Every field of `TerrainGridResult`, the result of `terrainGrid`, in the
/// schema's order: its full selection, in the form a `select` is written in.
const core.Map<core.String, core.Object?> terrainGridFieldTree = {
  'count': true,
  'coveredCount': true,
  'zoom': true,
  'resolutionMeters': true,
  'cols': true,
  'rows': true,
  'cells': {
    'point': true,
    'elevation': true,
    'slope': true,
    'aspect': true,
    'aspectOctant': true,
    'steepnessBand': true,
    'distanceMeters': true,
  },
};

/// The facts of `terrainProfile` the transport reads, as `sdk/model.json`
/// states them, its document the one sent where the caller selects nothing.
const DataOperation terrainProfileDeclaration = DataOperation(
  name: 'terrainProfile',
  inputType: 'TerrainProfileInput!',
  resultType: 'TerrainProfileResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query TerrainProfile($input: TerrainProfileInput!) {
  terrainProfile(input: $input) {
    count
    coveredCount
    zoom
    resolutionMeters
    samples {
      point
      elevation
      slope
      aspect
      aspectOctant
      steepnessBand
      distanceMeters
    }
  }
}
''',
  selection: terrainProfileFieldTree,
);

/// Every field of `TerrainProfileResult`, the result of `terrainProfile`, in
/// the schema's order: its full selection, in the form a `select` is written
/// in.
const core.Map<core.String, core.Object?> terrainProfileFieldTree = {
  'count': true,
  'coveredCount': true,
  'zoom': true,
  'resolutionMeters': true,
  'samples': {
    'point': true,
    'elevation': true,
    'slope': true,
    'aspect': true,
    'aspectOctant': true,
    'steepnessBand': true,
    'distanceMeters': true,
  },
};

/// The facts of `terrainSamples` the transport reads, as `sdk/model.json`
/// states them, its document the one sent where the caller selects nothing.
const DataOperation terrainSamplesDeclaration = DataOperation(
  name: 'terrainSamples',
  inputType: 'TerrainSamplesInput!',
  resultType: 'TerrainSamplesResult',
  timeout: core.Duration(milliseconds: 30000),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
  successStatuses: [200],
  successHeaders: {200: []},
  document: r'''query TerrainSamples($input: TerrainSamplesInput!) {
  terrainSamples(input: $input) {
    count
    coveredCount
    zoom
    resolutionMeters
    samples {
      point
      elevation
      slope
      aspect
      aspectOctant
      steepnessBand
      distanceMeters
    }
  }
}
''',
  selection: terrainSamplesFieldTree,
);

/// Every field of `TerrainSamplesResult`, the result of `terrainSamples`, in
/// the schema's order: its full selection, in the form a `select` is written
/// in.
const core.Map<core.String, core.Object?> terrainSamplesFieldTree = {
  'count': true,
  'coveredCount': true,
  'zoom': true,
  'resolutionMeters': true,
  'samples': {
    'point': true,
    'elevation': true,
    'slope': true,
    'aspect': true,
    'aspectOctant': true,
    'steepnessBand': true,
    'distanceMeters': true,
  },
};

/// The operations of the Data API, one method to an operation. A `select`
/// narrows the document sent and never the type returned: a field the selection
/// leaves out is `null` in the result.
final class Data {
  /// The operations, each called through the transport handed in.
  const Data._(this._caller);

  final OperationCaller _caller;

  /// Analyze surface and way type of an existing geometry. An analysis the
  /// routing engine failed on in part is answered as `analysis` states.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `analyzeGeometryFieldTree` is; left `null`, every field is selected.
  /// `options` overrides what one call may of the client's configuration.
  core.Future<data_schema.AnalyzeGeometryResult> analyzeGeometry({
    required data_schema.AnalyzeGeometryInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    analyzeGeometryDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.AnalyzeGeometryResult.fromJson,
    select: select,
    options: options,
  );

  /// Compute directions between waypoints for a given activity. Returns one or
  /// more routes with distance, duration, geometry, and analysis.
  ///
  /// A waypoint the routing engine cannot route is refused as `waypoints`
  /// states, and every other failure of the engine is INTERNAL_ERROR.
  /// BACKCOUNTRY_SKIING has no routing at all, and GRAVEL_BIKE and
  /// MOUNTAIN_BIKE are unavailable: all three are VALIDATION_FAILED at
  /// ["input", "activity"].
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `directionsFieldTree` is; left `null`, every field is selected. `options`
  /// overrides what one call may of the client's configuration.
  core.Future<data_schema.DirectionsResult> directions({
    required data_schema.DirectionsInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    directionsDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.DirectionsResult.fromJson,
    select: select,
    options: options,
  );

  /// Prepare a download of an itinerary in a route file format.
  ///
  /// It returns a short-lived signed URL rather than the file itself. The bytes
  /// of a GPX or FIT are of no use to an assistant reading a response, and
  /// inlining them would spend the whole reply on a payload nobody reads; a URL
  /// can be handed straight to the user or fetched by a client that wants the
  /// file.
  ///
  /// What may be exported is what `itinerary` serves. An itinerary of your
  /// key's own organization, public or private, is exported as its current
  /// draft under a session token naming a member, provided the organization
  /// holds Map Publishing: the draft of an organization whose agreement does
  /// not include it is refused with PAYMENT_REQUIRED, and no URL is minted.
  /// Under a session token minted without `user_id`, such as the one an
  /// Embedded Studio's read-only viewer runs on, your own organization's
  /// itinerary, public or private, is exported as it was last published
  /// instead, never as its draft: one never published or taken down, or whose
  /// organization's agreement does not include Map Publishing, answers
  /// NOT_FOUND. The token Mountaya's MCP server holds for its own requests is
  /// the one exception, and exports the draft. Another organization's public
  /// itinerary is exported as it was last published, and one that organization
  /// has never published, or has taken down, answers NOT_FOUND, as does one
  /// whose organization's agreement does not include Map Publishing. An id no
  /// itinerary carries and an itinerary your key may not read both answer
  /// NOT_FOUND.
  ///
  /// The URL names one itinerary in one format and nothing else, and stops
  /// working ten minutes after it is minted. Every download checks again that
  /// the itinerary is still served to the organization the URL was minted for,
  /// so a link to another organization's itinerary stops working once that
  /// itinerary is made private or taken down, or its organization's agreement
  /// stops including Map Publishing. The URL also names the key that minted it,
  /// and every download checks again that this key is still active and still of
  /// that organization: revoking the key ends every URL it minted. A URL minted
  /// under a session token naming a member is downloaded as that member only
  /// while they remain one: once they are removed from the organization, the
  /// download is served what a URL minted under a session token minted without
  /// `user_id` is, the itinerary as it was last published, and 404 when it has
  /// no publication. Downloads beyond 60 a minute from one address, an IPv6
  /// address counted by its /64 prefix, answer 429, and so do downloads beyond
  /// 6,000 a minute of the URLs one organization's keys minted, or beyond 3,000
  /// a minute of the URLs one person signed in to Mountaya's web application
  /// minted, counted once a link is known to be genuine and before the file is
  /// rendered. An expired or altered link, or one whose key has been revoked,
  /// answers 404. The refusal a mint gives for the itinerary itself is given
  /// again by the download when it has come to apply since, as it is rather
  /// than as that 404: a plain 402 PAYMENT_REQUIRED for a draft whose
  /// organization does not hold Map Publishing. Nothing is stored: this creates
  /// no share and leaves no state behind.
  ///
  /// A personal itinerary, made from an individual account and owned by no
  /// organization, is never exported and no URL is minted: your key reads it as
  /// published, as it reads another organization's public itinerary, and a
  /// personal itinerary is never published, so it answers NOT_FOUND, public or
  /// private, like any other itinerary your key may not read.
  ///
  /// An itinerary of more than 500,000 positions, every position of its
  /// segments' geometry, the vias of its routed lines included, plus one per
  /// waypoint, is more than one answer carries: it is refused with
  /// PAYLOAD_TOO_LARGE at ["input"], naming none of its fields, and no URL is
  /// minted. The positions are counted over the whole itinerary, after every
  /// other refusal, NOT_FOUND included, and the download refuses it the same
  /// way, with a 413, once the itinerary has grown past that since the URL was
  /// minted.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `exportItineraryFieldTree` is; left `null`, every field is selected.
  /// `options` overrides what one call may of the client's configuration.
  core.Future<data_schema.ExportItineraryResult> exportItinerary({
    required data_schema.ExportItineraryInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    exportItineraryDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.ExportItineraryResult.fromJson,
    select: select,
    options: options,
  );

  /// Forward geocode a free-text query into a list of named places. Returns
  /// cities, regions, natural features, and addresses ranked by relevance.
  ///
  /// Every parameter the geocoder is asked with is checked or built by this
  /// API, so a failure of the geocoder, its refusal of a request included, is
  /// INTERNAL_ERROR, never the caller's to fix.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `geocodeFieldTree` is; left `null`, every field is selected. `options`
  /// overrides what one call may of the client's configuration.
  core.Future<data_schema.GeocodeResult> geocode({
    required data_schema.GeocodeInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    geocodeDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.GeocodeResult.fromJson,
    select: select,
    options: options,
  );

  /// Compute isochrones (reachability polygons) from one or more locations for
  /// a given activity. Returns polygons representing areas reachable within the
  /// specified range.
  ///
  /// The input's own bounds (one or two locations, one to six ranges, each
  /// range at most 7,200 seconds or 25,000 meters, and a speed that stretches
  /// no time range past 7,200 seconds) are checked first, each refusal at the
  /// field it names, and then each location is placed on the activity's
  /// network, as `locations` states. Any failure of the routing engine after
  /// that is INTERNAL_ERROR, a ceiling of its own set below these bounds
  /// included.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `isochronesFieldTree` is; left `null`, every field is selected. `options`
  /// overrides what one call may of the client's configuration.
  core.Future<data_schema.IsochronesResult> isochrones({
    required data_schema.IsochronesInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    isochronesDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.IsochronesResult.fromJson,
    select: select,
    options: options,
  );

  /// Read a single itinerary by identifier, with its ordered segments and
  /// waypoints.
  ///
  /// What is served depends on who owns it. An itinerary of your key's own
  /// organization, public or private, is served as its current draft under a
  /// session token naming a member. Under a session token minted without
  /// `user_id`, such as the one an Embedded Studio's read-only viewer runs on,
  /// it is served as it was last published, exactly as a bare publishable key
  /// is served it on the Map Studio API, and one never published, taken down,
  /// or whose organization's agreement does not include Map Publishing answers
  /// NOT_FOUND; the token Mountaya's MCP server holds for its own requests is
  /// the one exception, and is served the draft. Another organization's public
  /// itinerary ('anyone with the link') is served as it was last published, and
  /// one that organization has never published answers NOT_FOUND, as does one
  /// whose organization's agreement does not include Map Publishing; another
  /// organization's private itinerary is never served. A personal itinerary,
  /// made from an individual account and owned by no organization, is readable
  /// only when it is public, and then exactly like another organization's
  /// public itinerary. An id no itinerary carries and an itinerary you may not
  /// read both answer NOT_FOUND, so the answer never confirms that an id
  /// exists.
  ///
  /// An itinerary of more than 500,000 positions, every position of its
  /// segments' geometry, the vias of its routed lines included, plus one per
  /// waypoint, is more than one answer carries: it is refused with
  /// PAYLOAD_TOO_LARGE at ["input"], naming none of its fields, as
  /// `exportItinerary` refuses it. The positions are counted over the whole
  /// itinerary before anything is loaded, whatever the selection asks for, and
  /// the refusal comes after every other, NOT_FOUND included. Within that
  /// ceiling, the geometry and the points are decoded only when the selection
  /// asks for them, which changes nothing in what is answered.
  ///
  /// This is the companion to the itineraries target of `search`, which returns
  /// references only. Pair it with `terrainProfile` or `analyzeGeometry` to
  /// answer questions about the ground a saved route actually covers, sending a
  /// segment's LineString positions reduced to [longitude, latitude], as
  /// `ItinerarySegment.geometry` describes.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `itineraryFieldTree` is; left `null`, every field is selected. `options`
  /// overrides what one call may of the client's configuration.
  core.Future<data_schema.ItineraryResult> itinerary({
    required data_schema.ItineraryInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    itineraryDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.ItineraryResult.fromJson,
    select: select,
    options: options,
  );

  /// Compute a time-distance matrix between locations for a given activity.
  /// Returns duration and/or distance grids between all source-destination
  /// pairs.
  ///
  /// The costs are the routing engine's over its whole network: unlike
  /// `directions`, they do not leave out the ways an activity avoids, so a cost
  /// may cross a ferry, a ford or steps the activity's own route would not
  /// take. Use `directions` for a route exact to the activity.
  ///
  /// A matrix whose search the routing engine cannot hold at once, many
  /// locations over a dense network, is computed one source at a time and
  /// answered exactly as the whole matrix, recorded as one request, in a few
  /// seconds more (see `locations`).
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `matrixFieldTree` is; left `null`, every field is selected. `options`
  /// overrides what one call may of the client's configuration.
  core.Future<data_schema.MatrixResult> matrix({
    required data_schema.MatrixInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    matrixDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.MatrixResult.fromJson,
    select: select,
    options: options,
  );

  /// List points-of-interest matching one or more categories inside a bounding
  /// box or a buffered geometry. Returns POIs ranked by relevance and, when a
  /// buffered area is provided, annotated with their distance to the geometry.
  /// Neither area is required: with neither, the categories are looked up with
  /// no geographic filter.
  ///
  /// `limit` caps what the geocoder is asked for, and a POI outside the
  /// buffered area, or a feature that maps to no POI category, is dropped after
  /// that, so fewer than `limit` POIs can come back (see `buffered`).
  ///
  /// Every parameter the geocoder is asked with is checked or built by this
  /// API, so a failure of the geocoder, its refusal of a request included, is
  /// INTERNAL_ERROR, never the caller's to fix.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `poisFieldTree` is; left `null`, every field is selected. `options`
  /// overrides what one call may of the client's configuration.
  core.Future<data_schema.PoisResult> pois({
    required data_schema.PoisInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    poisDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.PoisResult.fromJson,
    select: select,
    options: options,
  );

  /// Reverse geocode a [longitude, latitude] point into a list of named places.
  /// Returns the place closest to the point, optionally constrained by layer or
  /// radius. A failure of the geocoder, its refusal of a lookup included, is
  /// INTERNAL_ERROR, never the caller's to fix.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `reverseGeocodeFieldTree` is; left `null`, every field is selected.
  /// `options` overrides what one call may of the client's configuration.
  core.Future<data_schema.ReverseGeocodeResult> reverseGeocode({
    required data_schema.ReverseGeocodeInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    reverseGeocodeDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.ReverseGeocodeResult.fromJson,
    select: select,
    options: options,
  );

  /// Unified full-text search across geocoded places, POIs, ways, and Mountaya
  /// entities (itineraries, collections, zones).
  ///
  /// Each enabled target runs on its own: a failed target leaves its section
  /// null and adds an entry to `errors`, and `SearchResult` says how a failure
  /// is answered and counted. A malformed `focus` or `bbox` fails the request.
  /// A feature found by more than one of places, pois and ways is returned
  /// once, in `ways` first, then `pois`.
  ///
  /// The entity targets list your key's own organization's entities only, never
  /// another organization's or a personal one. A session token naming a member
  /// lists them public and private, an itinerary or a zone as its draft. A
  /// session token minted without `user_id` lists what a bare publishable key
  /// lists: public itineraries and zones currently published, each as last
  /// published, and public collections. The token Mountaya's MCP server holds
  /// lists as a member's does.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope
  /// through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `searchFieldTree` is; left `null`, every field is selected. `options`
  /// overrides what one call may of the client's configuration.
  core.Future<data_schema.SearchResult> search({
    required data_schema.SearchInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    searchDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.SearchResult.fromJson,
    select: select,
    options: options,
  );

  /// Generate route suggestions matching distance constraints for a given
  /// activity. Returns multiple route candidates with elevation data, allowing
  /// the client to select based on elevation gain, distance, or shape
  /// preference.
  ///
  /// Suggested routes NEVER cross a tollway or an access-restricted way. There
  /// is no opt-out: proposing somewhere to go is a different act from a user
  /// deliberately routing across such a way, which `directions` still allows.
  /// Every candidate's `analysis.advisories` therefore reports no hazard. A
  /// request no candidate survives fails as `start` states, and `routes` says
  /// when fewer come back than were asked for.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `suggestionsFieldTree` is; left `null`, every field is selected. `options`
  /// overrides what one call may of the client's configuration.
  core.Future<data_schema.SuggestionsResult> suggestions({
    required data_schema.SuggestionsInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    suggestionsDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.SuggestionsResult.fromJson,
    select: select,
    options: options,
  );

  /// Sample the surface over a rectangular grid inside a bounding box, for area
  /// reconnaissance: finding high ground, a steep band, or a slope facing a
  /// given direction before routing through it.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `terrainGridFieldTree` is; left `null`, every field is selected. `options`
  /// overrides what one call may of the client's configuration.
  core.Future<data_schema.TerrainGridResult> terrainGrid({
    required data_schema.TerrainGridInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    terrainGridDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.TerrainGridResult.fromJson,
    select: select,
    options: options,
  );

  /// Sample the surface along a geometry at a fixed interval, producing an
  /// elevation profile as data. Use it to answer how steep a route is and where
  /// the hard sections sit.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `terrainProfileFieldTree` is; left `null`, every field is selected.
  /// `options` overrides what one call may of the client's configuration.
  core.Future<data_schema.TerrainProfileResult> terrainProfile({
    required data_schema.TerrainProfileInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    terrainProfileDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.TerrainProfileResult.fromJson,
    select: select,
    options: options,
  );

  /// Sample elevation, slope, and aspect at standalone [longitude, latitude]
  /// points. Use it for readings at known coordinates; for an existing line use
  /// terrainProfile, and to search an area for features you have not located
  /// use terrainGrid.
  ///
  /// Requires a publishable key with the DATA scope, or with the MCP scope when
  /// the call arrives through Mountaya's MCP server, and a session token.
  ///
  /// `select` narrows the document to the fields it names, written as
  /// `terrainSamplesFieldTree` is; left `null`, every field is selected.
  /// `options` overrides what one call may of the client's configuration.
  core.Future<data_schema.TerrainSamplesResult> terrainSamples({
    required data_schema.TerrainSamplesInput input,
    core.Map<core.String, core.Object?>? select,
    RequestOptions? options,
  }) async => _caller.data(
    terrainSamplesDeclaration,
    input: input.toJson(),
    decodeResult: data_schema.TerrainSamplesResult.fromJson,
    select: select,
    options: options,
  );
}

/// Returns the accessor `Data` over [caller], the transport every one of its
/// operations is called through.
Data dataOf(OperationCaller caller) => Data._(caller);
