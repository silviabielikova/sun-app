import 'package:flutter_test_project/features/poi/model/point/point_poi.dart';

class BenchPOI extends PointPOI {
  const BenchPOI({
    required super.id,
    required super.name,
    required super.type,
    required super.coords,
  });

  @override
  String toString() {
    return 'BenchPOI{}';
  }
}