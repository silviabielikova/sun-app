import 'area_poi.dart';

class SportPOI extends AreaPOI {
  const SportPOI({
    required super.id,
    required super.name,
    required super.type,
    required super.position,
    super.polygon,
    this.access,
    this.sport,
  });

  final String? access;
  final String? sport;

  @override
  String toString() {
    return 'SportPOI{access: $access, sport: $sport}';
  }
}
