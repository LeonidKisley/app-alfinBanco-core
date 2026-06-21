import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class SucursalesScreen extends StatefulWidget {
  const SucursalesScreen({super.key});

  @override
  State<SucursalesScreen> createState() => _SucursalesScreenState();
}

class _SucursalesScreenState extends State<SucursalesScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  GoogleMapController? _mapController; // Controlador exclusivo de Google Maps
  Map<String, dynamic>? _sucursalSeleccionada;
  
  // Posición inicial por defecto: Agencia Emancipación (Cercado de Lima)
  LatLng _posicionCamara = const LatLng(-12.046900, -77.034400); 

  // Datos oficiales de Alfin Banco con sus respectivas coordenadas
  final List<Map<String, dynamic>> _sucursalesLima = [
    {"agencia": "OF. ESPECIAL ATE VITARTE", "direccion": "Av. Nicolás Ayllón Mz C lt 16 Urb. El Porvenir, 2° piso - Ate", "lat": -12.022300, "lng": -76.925400},
    {"agencia": "COMAS", "direccion": "Av. Túpac Amaru 3001 - Urb. Huaquillay, Comas (Segundo piso)", "lat": -11.936100, "lng": -77.062800},
    {"agencia": "EMANCIPACION(*)", "direccion": "Av. Emancipación N° 184 - Tda. 104 1° piso - Cercado de Lima", "lat": -12.046900, "lng": -77.034400},
    {"agencia": "HUACHO", "direccion": "Av. 28 de Julio 258 - Huacho", "lat": -11.109700, "lng": -77.605300},
    {"agencia": "HUARAL", "direccion": "Calle Derecha 633 - Huaral", "lat": -11.496900, "lng": -77.207800},
    {"agencia": "JESUS MARIA(*)", "direccion": "Av. Garzón N° 1319 - Jesús María", "lat": -12.073200, "lng": -77.047800},
    {"agencia": "LOS OLIVOS", "direccion": "Av. Carlos Izaguirre 524-526 - Los Olivos", "lat": -11.992200, "lng": -77.067500},
    {"agencia": "MIRAFLORES(*)", "direccion": "Av. Larco 665 - Miraflores", "lat": -12.126400, "lng": -77.030100},
    {"agencia": "PUENTE PIEDRA(*)", "direccion": "Urb. Santo Domingo Mz. C Lte. 8", "lat": -11.867200, "lng": -77.076800},
    {"agencia": "SAN JUAN DE LURIGANCHO(*)", "direccion": "Av. Próceres de la Independencia N° 1947-A Mz. Z Lt. 23-A", "lat": -12.002800, "lng": -77.006100},
    {"agencia": "SAN JUAN DE MIRAFLORES(*)", "direccion": "Jr. Julio Bellido N° 503", "lat": -12.161400, "lng": -76.968200},
    {"agencia": "SAN MARTIN", "direccion": "Av. Perú 3612 - San Martin de Porres", "lat": -12.022300, "lng": -77.081100},
    {"agencia": "SAN MIGUEL(*)", "direccion": "Av. La Marina 2527 - San Miguel", "lat": -12.074400, "lng": -77.091200},
    {"agencia": "SANTA ANITA", "direccion": "Av. Los Chancas 286-288, Santa Anita", "lat": -12.044100, "lng": -76.969100},
    {"agencia": "VENTANILLA", "direccion": "Av. Mariscal Caceres C2 Lote 19 Urb. Ex Zona Comercial", "lat": -11.875200, "lng": -77.124500},
  ];

  final List<Map<String, dynamic>> _sucursalesProvincias = [
    {"agencia": "AREQUIPA CAYMA", "direccion": "Av. Trinidad Moran 103 - Cayma - Arequipa", "lat": -16.384200, "lng": -71.549200},
    {"agencia": "AREQUIPA PAMPILLA", "direccion": "Av. Daniel Alcides Carrión 227 - Arequipa", "lat": -16.411100, "lng": -71.528400},
    {"agencia": "CAJAMARCA", "direccion": "Av. Los Heroes 386 - Cajamarca", "lat": -7.164400, "lng": -78.511900},
    {"agencia": "CAÑETE", "direccion": "Av. Mariscal Benavides N° 998 - San Vicente de Cañete.", "lat": -13.076200, "lng": -76.387500},
    {"agencia": "CASTILLA", "edited_direccion": "Av. Cayetano Heredia 503-505 - Piura", "lat": -5.197400, "lng": -80.617100},
    {"agencia": "CHICLAYO BALTA", "direccion": "Av. Balta N° 176 - 179 - Chiclayo", "lat": -6.766400, "lng": -79.839200},
    {"agencia": "CHIMBOTE", "direccion": "Av. Bolognesi # 607 - Chimbote", "lat": -9.074200, "lng": -78.593100},
    {"agencia": "CHINCHA", "direccion": "Av. Mariscal Benavides N° 509 - Chincha", "lat": -13.417200, "lng": -76.132400},
    {"agencia": "CUSCO LA CULTURA", "direccion": "Av. La Cultura 1128 con Jr. Cahuide - Cusco", "lat": -13.522500, "lng": -71.948200},
    {"agencia": "HUANUCO", "direccion": "Jiron Damaso Beraun N°915 - Huanuco", "lat": -9.930600, "lng": -76.240800},
    {"agencia": "ICA", "direccion": "Av. San Martin N° 1300 - Urb. San Isidro - Ica", "lat": -14.072200, "lng": -75.729400},
    {"agencia": "IQUITOS", "direccion": "Jr. Prospero N° 247 - Iquitos", "lat": -3.749400, "lng": -73.244400},
    {"agencia": "JULIACA 2", "direccion": "Av. Mariano Nuñez 654 - Puno", "lat": -15.492200, "lng": -70.133100},
    {"agencia": "MOSHOQUEQUE", "direccion": "Calle Simón Bolívar N° 360 - Chiclayo", "lat": -6.759400, "lng": -79.831200},
    {"agencia": "OF. ESPECIAL AREQUIPA", "direccion": "Mall Aventura Arequipa - Paucarpata", "lat": -16.425200, "lng": -71.516400},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _sucursalSeleccionada = _sucursalesLima[13]; // Santa Anita seleccionada por defecto como en tu foto

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        final nuevaSeleccion = _tabController.index == 0 ? _sucursalesLima[0] : _sucursalesProvincias[0];
        _moverMapa(nuevaSeleccion['lat'], nuevaSeleccion['lng']);
      }
    });
  }

  Future<void> _determinarPosicionActual() async {
    try {
      bool servicioHabilitado = await Geolocator.isLocationServiceEnabled();
      if (!servicioHabilitado) return;

      LocationPermission permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
        if (permiso == LocationPermission.denied) return;
      }
      
      if (permiso == LocationPermission.deniedForever) return;

      Position posicion = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low
      );
      
      _moverMapa(posicion.latitude, posicion.longitude);
    } catch (e) {
      debugPrint("Ubicación GPS omitida con seguridad para desarrollo local: $e");
    }
  }

  void _moverMapa(double destLat, double destLng) {
    if (!mounted) return;

    try {
      final sucursalEncontrada = [..._sucursalesLima, ..._sucursalesProvincias].firstWhere(
        (element) => element['lat'] == destLat && element['lng'] == destLng,
      );
      setState(() {
        _sucursalSeleccionada = sucursalEncontrada;
        _posicionCamara = LatLng(destLat, destLng);
      });
    } catch (_) {
      setState(() {
        _posicionCamara = LatLng(destLat, destLng);
      });
    }

    // Animación segura de la cámara utilizando EXCLUSIVAMENTE GoogleMapController
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(destLat, destLng), 15.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Generar marcadores nativos para Google Maps
    final Set<Marker> marcadoresGoogle = [..._sucursalesLima, ..._sucursalesProvincias].map((suc) {
      return Marker(
        markerId: MarkerId(suc['agencia']),
        position: LatLng(suc['lat'], suc['lng']),
        infoWindow: InfoWindow(
          title: suc['agencia'],
          snippet: suc['direccion'],
        ),
        onTap: () => _moverMapa(suc['lat'], suc['lng']),
      );
    }).toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ubícanos", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF8B2BB3),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _determinarPosicionActual, 
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.orange,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: "LIMA", icon: Icon(Icons.location_city)),
            Tab(text: "PROVINCIAS", icon: Icon(Icons.map_outlined)),
          ],
        ),
      ),
      body: Column(
        children: [
          // ZONA DEL MAPA REAL (OCUPA EL ESPACIO SUPERIOR MORADO ANTERIOR)
          SizedBox(
            height: size.height * 0.38,
            width: double.infinity,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _posicionCamara,
                zoom: 14.0,
              ),
              myLocationEnabled: false, 
              myLocationButtonEnabled: false,
              markers: marcadoresGoogle,
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
                _determinarPosicionActual();
              },
            ),
          ),
          
          // LISTADO INFERIOR
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLista(_sucursalesLima),
                _buildLista(_sucursalesProvincias),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLista(List<Map<String, dynamic>> lista) {
    return ListView.separated(
      itemCount: lista.length,
      padding: const EdgeInsets.symmetric(vertical: 8),
      separatorBuilder: (context, index) => Divider(color: Colors.grey[200], height: 1),
      itemBuilder: (context, index) {
        final item = lista[index];
        final bool isSelected = _sucursalSeleccionada?['agencia'] == item['agencia'];

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          color: isSelected ? const Color(0xFF8B2BB3).withOpacity(0.05) : Colors.transparent,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: isSelected ? const Color(0xFF8B2BB3) : const Color(0xFF8B2BB3).withOpacity(0.1),
              child: Icon(
                Icons.location_on,
                color: isSelected ? Colors.white : const Color(0xFF8B2BB3),
                size: 20,
              ),
            ),
            title: Text(
              item['agencia'],
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isSelected ? const Color(0xFF8B2BB3) : Colors.black87,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                item['direccion'] ?? "",
                style: TextStyle(fontSize: 12, color: Colors.grey[600], height: 1.3),
              ),
            ),
            trailing: isSelected
                ? const Icon(Icons.gps_fixed, color: Colors.orange)
                : Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
            onTap: () => _moverMapa(item['lat'], item['lng']),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mapController?.dispose();
    super.dispose();
  }
}