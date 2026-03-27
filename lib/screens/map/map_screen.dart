import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/models.dart';
import '../../services/database_service.dart';
import '../../theme/app_theme.dart';
 
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
 
  @override
  State<MapScreen> createState() => _MapScreenState();
}
 
class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  List<EcoPoint> _ecoPoints = [];
  Set<Marker> _markers = {};
  Position? _currentPosition;
  EcoPoint? _selectedPoint;
  bool _loading = true;
  String? _locationError;
 
  // Chiclayo como centro por defecto
  static const LatLng _defaultCenter = LatLng(-6.7714, -79.8409);
 
  @override
  void initState() {
    super.initState();
    _loadData();
  }
 
  Future<void> _loadData() async {
    await _getCurrentLocation();
    await _loadEcoPoints();
  }
 
  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _locationError = 'Activa el GPS para ver tu ubicación');
        return;
      }
 
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() =>
              _locationError = 'Permiso de ubicación denegado');
          return;
        }
      }
 
      _currentPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    } catch (e) {
      setState(
          () => _locationError = 'No se pudo obtener tu ubicación');
    }
  }
 
  Future<void> _loadEcoPoints() async {
    _ecoPoints = await DatabaseService.getAllEcoPoints();
 
    final markers = <Marker>{};
 
    // Marcador de usuario
    if (_currentPosition != null) {
      markers.add(Marker(
        markerId: const MarkerId('user_location'),
        position: LatLng(
            _currentPosition!.latitude, _currentPosition!.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: '📍 Tú estás aquí'),
      ));
    }
 
    // Marcadores de puntos ecológicos
    for (final point in _ecoPoints) {
      final icon = _getIconForType(point.type);
      markers.add(Marker(
        markerId: MarkerId('eco_${point.id}'),
        position: LatLng(point.lat, point.lng),
        icon: icon,
        onTap: () => setState(() => _selectedPoint = point),
        infoWindow: InfoWindow(
          title: point.name,
          snippet: point.address,
        ),
      ));
    }
 
    setState(() {
      _markers = markers;
      _loading = false;
    });
 
    // Centrar el mapa en la ubicación del usuario
    if (_currentPosition != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          14,
        ),
      );
    }
  }
 
  BitmapDescriptor _getIconForType(String type) {
    switch (type) {
      case 'gym':
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange);
      case 'municipalidad':
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueViolet);
      default:
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen);
    }
  }
 
  String _distanceText(EcoPoint point) {
    if (_currentPosition == null) return '–';
    final distanceMeters = Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      point.lat,
      point.lng,
    );
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    return '${(distanceMeters / 1000).toStringAsFixed(1)} km';
  }
 
  String _typeLabel(String type) {
    switch (type) {
      case 'gym': return '🏋️ Gimnasio';
      case 'municipalidad': return '🏛️ Municipalidad';
      case 'tienda': return '🏪 Tienda';
      default: return '🌳 Parque';
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Mapa
        if (_loading)
          const Center(
              child: CircularProgressIndicator(
                  color: EcoDropTheme.primaryGreen))
        else
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition != null
                  ? LatLng(_currentPosition!.latitude,
                      _currentPosition!.longitude)
                  : _defaultCenter,
              zoom: 14,
            ),
            markers: _markers,
            myLocationEnabled: _currentPosition != null,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            onMapCreated: (controller) => _mapController = controller,
            onTap: (_) => setState(() => _selectedPoint = null),
          ),
 
        // Header superpuesto
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Color(0x15000000),
                    blurRadius: 8,
                    offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Puntos de recarga',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: EcoDropTheme.textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_ecoPoints.length} puntos cercanos',
                  style: const TextStyle(
                      fontSize: 13, color: EcoDropTheme.textMedium),
                ),
                if (_locationError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '⚠️ $_locationError',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.orange),
                    ),
                  ),
              ],
            ),
          ),
        ),
 
        // Leyenda
        Positioned(
          top: 100,
          right: 12,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EcoDropTheme.divider),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendItem(color: Colors.green, label: 'Parque'),
                SizedBox(height: 4),
                _LegendItem(color: Colors.orange, label: 'Gimnasio'),
                SizedBox(height: 4),
                _LegendItem(color: Colors.purple, label: 'Municipalidad'),
              ],
            ),
          ),
        ),
 
        // Detalle del punto seleccionado
        if (_selectedPoint != null)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x20000000),
                      blurRadius: 20,
                      offset: Offset(0, -4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedPoint!.name,
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: EcoDropTheme.textDark),
                        ),
                      ),
                      if (_selectedPoint!.verified)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: EcoDropTheme.backgroundGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '✓ Verificado',
                            style: TextStyle(
                                fontSize: 11,
                                color: EcoDropTheme.primaryGreen,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _selectedPoint!.address,
                    style: const TextStyle(
                        fontSize: 13, color: EcoDropTheme.textMedium),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _InfoChip(
                          label: _typeLabel(_selectedPoint!.type)),
                      const SizedBox(width: 8),
                      _InfoChip(
                          label:
                              '📍 ${_distanceText(_selectedPoint!)}'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _mapController?.animateCamera(
                          CameraUpdate.newLatLngZoom(
                            LatLng(_selectedPoint!.lat,
                                _selectedPoint!.lng),
                            17,
                          ),
                        );
                      },
                      child: const Text('Ir a este punto'),
                    ),
                  ),
                ],
              ),
            ),
          ),
 
        // Lista inferior (solo cuando no hay punto seleccionado)
        if (_selectedPoint == null && !_loading)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 180,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                      color: Color(0x15000000),
                      blurRadius: 12,
                      offset: Offset(0, -4)),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                        color: EcoDropTheme.divider,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      itemCount: _ecoPoints.length,
                      itemBuilder: (ctx, i) =>
                          _EcoPointCard(
                        point: _ecoPoints[i],
                        distance: _distanceText(_ecoPoints[i]),
                        onTap: () {
                          setState(
                              () => _selectedPoint = _ecoPoints[i]);
                          _mapController?.animateCamera(
                            CameraUpdate.newLatLngZoom(
                              LatLng(_ecoPoints[i].lat,
                                  _ecoPoints[i].lng),
                              16,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
 
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});
 
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: EcoDropTheme.textDark)),
        ],
      );
}
 
class _InfoChip extends StatelessWidget {
  final String label;
  const _InfoChip({required this.label});
 
  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: EcoDropTheme.backgroundGreen,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: const TextStyle(
                fontSize: 12, color: EcoDropTheme.textMedium)),
      );
}
 
class _EcoPointCard extends StatelessWidget {
  final EcoPoint point;
  final String distance;
  final VoidCallback onTap;
 
  const _EcoPointCard(
      {required this.point,
      required this.distance,
      required this.onTap});
 
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 160,
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: EcoDropTheme.cardBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: EcoDropTheme.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                point.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: EcoDropTheme.textDark),
              ),
              const SizedBox(height: 4),
              Text(
                distance,
                style: const TextStyle(
                    fontSize: 12,
                    color: EcoDropTheme.primaryGreen,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
}
 