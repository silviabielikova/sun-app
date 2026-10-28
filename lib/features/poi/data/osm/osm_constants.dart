abstract final class OsmKey {
  static const id = 'id';
  static const type = 'type';
  static const tags = 'tags';
  static const geometry = 'geometry';
  static const center = 'center';
  static const lat = 'lat';
  static const lon = 'lon';
  static const bounds = 'bounds';
  static const minLat = 'minlat';
  static const maxLat = 'maxlat';
  static const minLon = 'minlon';
  static const maxLon = 'maxlon';

  static const amenity = 'amenity';
  static const leisure = 'leisure';

  static const name = 'name';
  static const cuisine = 'cuisine';
  static const access = 'access';
  static const surface = 'surface';
  static const openingHours = 'opening_hours';
  static const outdoorSeating = 'outdoor_seating';
  static const website = 'website';
}

abstract final class OsmValue {
  static const restaurant = 'restaurant';
  static const cafe = 'cafe';
  static const bar = 'bar';
  static const park = 'park';

  static const outdoorSeatingYes = 'yes';
}
