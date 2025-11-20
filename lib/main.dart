// Import paket yang dibutuhkan
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catatan_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MapScreen(),
    );
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final List<CatatanModel> _savedNotes = [];
  final MapController _mapController = MapController();
  late SharedPreferences _prefs;

  // Fungsi untuk mendapatkan lokasi saat ini
  Future<void> _findMyLocation() async {
    // Cek layanan dan izin GPS
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    // Ambil posisi
    Position position = await Geolocator.getCurrentPosition();

    // Pindahkan kamera peta
    _mapController.move(
      latlong.LatLng(position.latitude, position.longitude),
      15.0,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadSavedNotes();
  }

  Future<void> _loadSavedNotes() async {
    _prefs = await SharedPreferences.getInstance();
    final String? raw = _prefs.getString('saved_notes');
    if (raw != null) {
      try {
        final List<dynamic> list = json.decode(raw);
        setState(() {
          _savedNotes.clear();
          _savedNotes.addAll(list
              .map((e) => CatatanModel.fromJson(Map<String, dynamic>.from(e))));
        });
      } catch (e) {
        // ignore malformed data
      }
    }
  }

  Future<void> _saveNotes() async {
    final List<Map<String, dynamic>> list =
        _savedNotes.map((e) => e.toJson()).toList();
    await _prefs.setString('saved_notes', json.encode(list));
  }

  // Fungsi menangani Long Press pada peta
  void _handleLongPress(TapPosition tapPos, latlong.LatLng point) async {
    // Reverse Geocoding (Koordinat -> Alamat)
    List<Placemark> placemarks =
        await placemarkFromCoordinates(point.latitude, point.longitude);

    String address = placemarks.isNotEmpty
        ? (placemarks.first.street ?? "Alamat tidak dikenal")
        : "Alamat tidak ditemukan";

    // Tampilkan dialog untuk memilih tipe dan memasukkan catatan
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) {
        String selectedType = 'Toko';
        final TextEditingController noteCtrl = TextEditingController();
        return AlertDialog(
          title: const Text('Tambah Catatan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'Catatan (opsional)')
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedType,
                items: const [
                  DropdownMenuItem(value: 'Toko', child: Text('Toko')),
                  DropdownMenuItem(value: 'Rumah', child: Text('Rumah')),
                  DropdownMenuItem(value: 'Kantor', child: Text('Kantor')),
                ],
                onChanged: (v) {
                  if (v != null) selectedType = v;
                },
                decoration: const InputDecoration(labelText: 'Tipe'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx, {
                    'note': noteCtrl.text,
                    'type': selectedType,
                  });
                },
                child: const Text('Simpan')),
          ],
        );
      },
    );

    if (result == null) return;

    final String noteText = (result['note'] ?? '').isEmpty
        ? 'Catatan Baru'
        : result['note'] ?? 'Catatan Baru';
    final String type = result['type'] ?? 'Toko';

    // Tambah catatan
    setState(() {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      _savedNotes.add(CatatanModel(
        id: id,
        position: latlong.LatLng(point.latitude, point.longitude),
        note: noteText,
        address: address,
        type: type,
      ));
    });
    await _saveNotes();
  }

  void _showMarkerDetails(CatatanModel note) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(note.type, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(note.note),
            const SizedBox(height: 8),
            Text(note.address, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    setState(() {
                      _savedNotes.removeWhere((e) => e.id == note.id);
                    });
                    await _saveNotes();
                  },
                  icon: const Icon(Icons.delete),
                  label: const Text('Hapus'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tutup'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Geo-Catatan")),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: const latlong.LatLng(-6.2, 106.8),
          initialZoom: 13.0,
          onLongPress: _handleLongPress,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          ),
          MarkerLayer(
            markers: _savedNotes
                .map(
                  (n) {
                    IconData iconData;
                    Color color;
                    switch (n.type) {
                      case 'Rumah':
                        iconData = Icons.home;
                        color = Colors.blue;
                        break;
                      case 'Kantor':
                        iconData = Icons.business;
                        color = Colors.green;
                        break;
                      case 'Toko':
                      default:
                        iconData = Icons.store;
                        color = Colors.red;
                        break;
                    }

                    return Marker(
                      point: n.position,
                      width: 48,
                      height: 48,
                      child: GestureDetector(
                        onTap: () => _showMarkerDetails(n),
                        child: Column(
                          children: [
                            Icon(iconData, color: color, size: 32),
                            const SizedBox(height: 0),
                          ],
                        ),
                      ),
                    );
                  },
                )
                .toList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _findMyLocation,
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
