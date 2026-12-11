abstract final class OsmElement {
  static const node = 'node';
  static const way = 'way';
  static const relation = 'relation';
  static const nwr = 'nwr';

  static const primitives = {node, way, relation};
}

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
  static const highway = 'highway';
  static const area = 'area';

  static const name = 'name';
  static const cuisine = 'cuisine';
  static const surface = 'surface';
  static const openingHours = 'opening_hours';
  static const website = 'website';
  static const sport = 'sport';
  static const outdoorSeating = 'outdoor_seating';
  static const access = 'access';
  static const covered = 'covered';
}

abstract final class OsmValue {
  static const restaurant = 'restaurant';
  static const cafe = 'cafe';
  static const pub = 'pub';
  static const bar = 'bar';
  static const biergarten = 'biergarten';
  static const fastFood = 'fast_food';
  static const bench = 'bench';

  static const park = 'park';
  static const playground = 'playground';
  static const pitch = 'pitch';
  static const fitnessStation = 'fitness_station';
  static const outdoorSeating = 'outdoor_seating';

  static const areaYes = 'yes';

  static const outdoorSeatingYes = 'yes';
  static const outdoorSeatingPedestrianZone = 'pedestrian_zone';
  static const outdoorSeatingSidewalk = 'sidewalk';
  static const outdoorSeatingTerrace = 'terrace';
  static const outdoorSeatingPatio = 'patio';
  static const outdoorSeatingStreet = 'street';
  static const outdoorSeatingVeranda = 'veranda';
  static const outdoorSeatingGarden = 'garden';
  static const outdoorSeatingParklet = 'parklet';

  static const outdoorSeatingValues = {
    outdoorSeatingYes,
    outdoorSeatingPedestrianZone,
    outdoorSeatingSidewalk,
    outdoorSeatingTerrace,
    outdoorSeatingPatio,
    outdoorSeatingStreet,
    outdoorSeatingVeranda,
    outdoorSeatingGarden,
    outdoorSeatingParklet,
  };

  static const footway = 'footway';
  static const pedestrian = 'pedestrian';
  static const livingStreet = 'living_street';
  static const residential = 'residential';
  static const tertiary = 'tertiary';
  static const secondary = 'secondary';
  static const primary = 'primary';
  static const service = 'service';

  static const searchableHighways = {
    footway,
    pedestrian,
    livingStreet,
    residential,
    tertiary,
    secondary,
    primary,
    service,
  };
}
