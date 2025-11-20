import 'package:latlong2/latlong.dart';

class CatatanModel {
  final String id;
  final LatLng position;
  final String note;
  final String address;
  final String type; // e.g. 'Toko', 'Rumah', 'Kantor'

  CatatanModel({
    required this.id,
    required this.position,
    required this.note,
    required this.address,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'lat': position.latitude,
        'lng': position.longitude,
        'note': note,
        'address': address,
        'type': type,
      };

  factory CatatanModel.fromJson(Map<String, dynamic> json) => CatatanModel(
        id: json['id'] as String,
        position: LatLng(
          (json['lat'] as num).toDouble(),
          (json['lng'] as num).toDouble(),
        ),
        note: json['note'] as String,
        address: json['address'] as String,
        type: json['type'] as String,
      );
}