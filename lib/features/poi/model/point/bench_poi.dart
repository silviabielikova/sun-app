import '../poi.dart';

class BenchPOI extends POI {
  const BenchPOI({
    required super.id,
    required super.name,
    required super.type,
    required super.position,
  });

  @override
  String toString() {
    return 'BenchPOI{}';
  }
}