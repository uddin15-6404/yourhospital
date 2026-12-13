import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../core/api/api_config.dart';

class ViewAllHospitalsScreen extends StatefulWidget {
  const ViewAllHospitalsScreen({super.key});

  @override
  State<ViewAllHospitalsScreen> createState() => _ViewAllHospitalsScreenState();
}

class _ViewAllHospitalsScreenState extends State<ViewAllHospitalsScreen> {
  bool _loading = false;
  bool _satelliteView = false;
  String? _error;
  List<Hospital> _hospitals = [];
  final MapController _mapController = MapController();

  String get _apiUrl => '${ApiConfig.baseUrl}/v1/hospitals';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final resp = await http.get(Uri.parse(_apiUrl));
      if (resp.statusCode != 200) {
        setState(() {
          _error = 'Server returned ${resp.statusCode}';
          _hospitals = [];
        });
        return;
      }

      final j = jsonDecode(resp.body) as Map<String, dynamic>;
      final items = (j['hospitals'] as List?) ?? [];
      final list = items.map((e) => Hospital.fromJson(e)).toList();
      setState(() {
        _hospitals = list;
      });
    } catch (err) {
      setState(() {
        _error = err.toString();
        _hospitals = [];
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  List<Hospital> get _geoHospitals => _hospitals
      .where((h) => h.latitude != null && h.longitude != null)
      .toList();

  @override
  Widget build(BuildContext context) {
    final validHospitals = _geoHospitals;
    final initialCenter = validHospitals.isNotEmpty
        ? LatLng(
            validHospitals.first.latitude!,
            validHospitals.first.longitude!,
          )
        : LatLng(23.7808875, 90.2792371);

    return Scaffold(
      appBar: AppBar(title: const Text('View All Hospitals (Test)')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'API: $_apiUrl',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12.0),
            Row(
              children: [
                ElevatedButton(onPressed: _load, child: const Text('Reload')),
                const SizedBox(width: 12.0),
                ElevatedButton(
                  onPressed: () => setState(() => _satelliteView = false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _satelliteView
                        ? null
                        : Theme.of(context).colorScheme.primary,
                  ),
                  child: const Text('Map View'),
                ),
                const SizedBox(width: 8.0),
                ElevatedButton(
                  onPressed: () => setState(() => _satelliteView = true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _satelliteView
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  child: const Text('Satellite View'),
                ),
                const SizedBox(width: 12.0),
                if (_loading) const CircularProgressIndicator(),
                if (_error != null) ...[
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Text(
                      'Error: $_error',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16.0),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: _loading
                          ? const Center(child: CircularProgressIndicator())
                          : _error != null
                          ? Center(
                              child: Text(
                                'Error: $_error',
                                style: const TextStyle(color: Colors.red),
                              ),
                            )
                          : _hospitals.isEmpty
                          ? const Center(child: Text('No hospitals found.'))
                          : ListView.builder(
                              padding: const EdgeInsets.all(8.0),
                              itemCount: _hospitals.length,
                              itemBuilder: (context, i) {
                                final h = _hospitals[i];
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 6.0,
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12.0),
                                    onTap: () {
                                      if (h.latitude != null &&
                                          h.longitude != null) {
                                        _mapController.move(
                                          LatLng(h.latitude!, h.longitude!),
                                          15,
                                        );
                                      }
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            h.name ?? 'Unnamed',
                                            style: const TextStyle(
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (h.address != null)
                                            Text(h.address!),
                                          if (h.phone != null)
                                            Text('Phone: ${h.phone}'),
                                          if (h.latitude != null &&
                                              h.longitude != null)
                                            Text(
                                              'Lat: ${h.latitude}, Lng: ${h.longitude}',
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    flex: 3,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.0),
                        child: FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(center: initialCenter, zoom: 13),
                          nonRotatedChildren: [
                            RichAttributionWidget(
                              attributions: [
                                TextSourceAttribution(
                                  _satelliteView
                                      ? 'Tiles © Esri — Source: Esri, Maxar, Earthstar Geographics'
                                      : 'OpenStreetMap contributors',
                                ),
                              ],
                            ),
                          ],
                          children: [
                            TileLayer(
                              urlTemplate: _satelliteView
                                  ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                                  : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
                              subdomains: _satelliteView
                                  ? const []
                                  : const ['a', 'b', 'c'],
                            ),
                            MarkerLayer(
                              markers: validHospitals.map((hospital) {
                                return Marker(
                                  width: 140,
                                  height: 80,
                                  point: LatLng(
                                    hospital.latitude!,
                                    hospital.longitude!,
                                  ),
                                  builder: (ctx) {
                                    return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.location_on,
                                          color: Colors.red,
                                          size: 36,
                                        ),
                                        if (hospital.name != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4.0,
                                              vertical: 2.0,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(6.0),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Color.fromRGBO(
                                                    0,
                                                    0,
                                                    0,
                                                    0.1,
                                                  ),
                                                  blurRadius: 4.0,
                                                ),
                                              ],
                                            ),
                                            child: Text(
                                              hospital.name!,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontSize: 10.0,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Hospital {
  final String? hospitalUid;
  final String? name;
  final String? phone;
  final String? address;
  final double? latitude;
  final double? longitude;

  Hospital({
    this.hospitalUid,
    this.name,
    this.phone,
    this.address,
    this.latitude,
    this.longitude,
  });

  factory Hospital.fromJson(Map<String, dynamic> j) {
    double? maybeNum(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    return Hospital(
      hospitalUid: j['hospital_uid'] as String?,
      name: j['name'] as String?,
      phone: j['phone'] as String?,
      address: j['address'] as String?,
      latitude: maybeNum(j['latitude']),
      longitude: maybeNum(j['longitude']),
    );
  }
}
