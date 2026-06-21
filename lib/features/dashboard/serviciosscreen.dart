import 'package:flutter/material.dart';

class AlfinColors {
  static const Color purpura = Color(0xFF8B2BB3);
  static const Color naranja = Color(0xFFFF6A00);
  static const Color naranjaFuerte = Color(0xFFE63900); 
  static const Color fondoGris = Color(0xFFF4F6F9);
}

class ServiciosScreen extends StatefulWidget {
  const ServiciosScreen({super.key});

  @override
  State<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends State<ServiciosScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  // Categorías principales de pestañas distribuidas semánticamente
  final List<Map<String, dynamic>> _categorias = [
    {'nombre': 'Servicios Básicos', 'icono': Icons.lightbulb_outline_rounded},
    {'nombre': 'Telecoms', 'icono': Icons.phone_android_rounded},
    {'nombre': 'Entretenimiento', 'icono': Icons.play_circle_outline_rounded},
    {'nombre': 'Educación', 'icono': Icons.school_rounded},
    {'nombre': 'Seguros', 'icono': Icons.shield_outlined},
  ];

  // Listado masivo y estructurado de todas las empresas solicitadas en Perú
  final List<Map<String, dynamic>> _servicios = [
    // --- SERVICIOS BÁSICOS ---
    {'empresa': 'Enel Distribución', 'categoria': 'Servicios Básicos', 'subcategoria': 'Luz', 'icono': Icons.electric_bolt_rounded, 'color': Colors.amber, 'hint': 'Número de Cliente (7 dígitos)'},
    {'empresa': 'Luz del Sur', 'categoria': 'Servicios Básicos', 'subcategoria': 'Luz', 'icono': Icons.bolt_rounded, 'color': Colors.orange, 'hint': 'Número de Suministro'},
    {'empresa': 'Sedapal', 'categoria': 'Servicios Básicos', 'subcategoria': 'Agua', 'icono': Icons.water_drop_rounded, 'color': Colors.blue, 'hint': 'Número de NIS'},
    {'empresa': 'Cálidda', 'categoria': 'Servicios Básicos', 'subcategoria': 'Gas Natural', 'icono': Icons.local_fire_department_rounded, 'color': Colors.deepOrange, 'hint': 'Código de Cliente o Contrato'},
    {'empresa': 'Electrocentro', 'categoria': 'Servicios Básicos', 'subcategoria': 'Luz Regional', 'icono': Icons.flash_on_rounded, 'color': Colors.yellow.shade700, 'hint': 'Código de Suministro'},

    // --- TELECOMUNICACIONES ---
    {'empresa': 'Movistar', 'categoria': 'Telecoms', 'subcategoria': 'Hogar / Móvil', 'icono': Icons.phone_android_rounded, 'color': Colors.cyan, 'hint': 'Número Telefónico o Código Fijo'},
    {'empresa': 'Claro', 'categoria': 'Telecoms', 'subcategoria': 'Coaxial / Fibra / Móvil', 'icono': Icons.router_rounded, 'color': Colors.redAccent, 'hint': 'Código de Cliente o Celular'},
    {'empresa': 'Entel Perú', 'categoria': 'Telecoms', 'subcategoria': 'Móvil / Prepago', 'icono': Icons.signal_cellular_alt_rounded, 'color': Colors.blue.shade800, 'hint': 'Número de Celular o DNI'},
    {'empresa': 'Bitel', 'categoria': 'Telecoms', 'subcategoria': 'Móvil / Postpago', 'icono': Icons.ad_units_rounded, 'color': Colors.teal, 'hint': 'Número de Celular'},
    {'empresa': 'DirecTV', 'categoria': 'Telecoms', 'subcategoria': 'Televisión Satelital', 'icono': Icons.tv_rounded, 'color': Colors.lightBlue, 'hint': 'Número de Cuenta o RUT'},
    {'empresa': 'WIN Internet', 'categoria': 'Telecoms', 'subcategoria': 'Fibra Óptica Hogar', 'icono': Icons.wifi_rounded, 'color': Colors.orange.shade800, 'hint': 'Código de Suscriptor o DNI'},
    {'empresa': 'WOW Internet', 'categoria': 'Telecoms', 'subcategoria': 'Fibra Óptica Regional', 'icono': Icons.stream_rounded, 'color': Colors.purpleAccent, 'hint': 'DNI del Titular o Código'},

    // --- STREAMING Y ENTRETENIMIENTO (Video, Música y Gaming) ---
    {'empresa': 'Netflix', 'categoria': 'Entretenimiento', 'subcategoria': 'Streaming Video', 'icono': Icons.movie_creation_rounded, 'color': Colors.red, 'hint': 'Correo Electrónico de la Cuenta'},
    {'empresa': 'Disney+', 'categoria': 'Entretenimiento', 'subcategoria': 'Streaming Video', 'icono': Icons.video_collection_rounded, 'color': Colors.blue.shade900, 'hint': 'Correo Electrónico'},
    {'empresa': 'Max (HBO Max)', 'categoria': 'Entretenimiento', 'subcategoria': 'Streaming Video', 'icono': Icons.screenshot_monitor_rounded, 'color': Colors.deepPurple, 'hint': 'Correo Electrónico Registrado'},
    {'empresa': 'Amazon Prime Video', 'categoria': 'Entretenimiento', 'subcategoria': 'Streaming Video', 'icono': Icons.live_tv_rounded, 'color': Colors.lightBlue.shade600, 'hint': 'Correo Electrónico o ID'},
    {'empresa': 'Spotify Premium', 'categoria': 'Entretenimiento', 'subcategoria': 'Música', 'icono': Icons.audiotrack_rounded, 'color': Colors.green, 'hint': 'Nombre de Usuario o Correo'},
    {'empresa': 'YouTube Premium', 'categoria': 'Entretenimiento', 'subcategoria': 'Música y Video', 'icono': Icons.subscriptions_rounded, 'color': Colors.red.shade900, 'hint': 'Cuenta de Google / Correo'},
    {'empresa': 'Crunchyroll', 'categoria': 'Entretenimiento', 'subcategoria': 'Anime Premium', 'icono': Icons.animation_rounded, 'color': Colors.orangeAccent, 'hint': 'Correo Electrónico'},
    {'empresa': 'PlayStation Network', 'categoria': 'Entretenimiento', 'subcategoria': 'Gaming', 'icono': Icons.gamepad_rounded, 'color': Colors.indigo, 'hint': 'ID de Inicio de Sesión (PSN)'},
    {'empresa': 'Xbox Game Pass', 'categoria': 'Entretenimiento', 'subcategoria': 'Gaming', 'icono': Icons.sports_esports_rounded, 'color': Colors.green.shade700, 'hint': 'Correo de Cuenta Microsoft'},
    {'empresa': 'Nintendo eShop', 'categoria': 'Entretenimiento', 'subcategoria': 'Gaming', 'icono': Icons.videogame_asset_rounded, 'color': Colors.red.shade700, 'hint': 'Nintendo Support ID / Correo'},
    {'empresa': 'Steam Wallet', 'categoria': 'Entretenimiento', 'subcategoria': 'Gaming', 'icono': Icons.wallet_giftcard_rounded, 'color': Colors.blueGrey, 'hint': 'Nombre de Usuario Steam'},
    {'empresa': 'Riot Games', 'categoria': 'Entretenimiento', 'subcategoria': 'Gaming (LoL / Valorant)', 'icono': Icons.brightness_auto_rounded, 'color': Colors.red, 'hint': 'Riot ID / Nombre de Usuario'},
    {'empresa': 'Free Fire', 'categoria': 'Entretenimiento', 'subcategoria': 'Gaming (Diamantes)', 'icono': Icons.diamond_rounded, 'color': Colors.purple, 'hint': 'ID del Jugador (UID)'},
    {'empresa': 'Mobile Legends', 'categoria': 'Entretenimiento', 'subcategoria': 'Gaming (Diamantes)', 'icono': Icons.star_border_purple500_rounded, 'color': Colors.amber.shade900, 'hint': 'ID de Usuario + Zona ID'},

    // --- EDUCACIÓN ---
    {'empresa': 'Pensiones Universitarias', 'categoria': 'Educación', 'subcategoria': 'Universidades', 'icono': Icons.account_balance_rounded, 'color': Colors.indigo.shade900, 'hint': 'Código de Estudiante + DNI'},
    {'empresa': 'Academias Preuniversitarias', 'categoria': 'Educación', 'subcategoria': 'Preparación', 'icono': Icons.menu_book_rounded, 'color': Colors.teal.shade700, 'hint': 'Código de Matrícula o DNI'},
    {'empresa': 'Cursos Online Platzi/Crehana', 'categoria': 'Educación', 'subcategoria': 'Educación Digital', 'icono': Icons.computer_rounded, 'color': Colors.lightGreen.shade700, 'hint': 'Correo Registrado o ID'},
    {'empresa': 'Certificaciones Internacionales', 'categoria': 'Educación', 'subcategoria': 'TI / Idiomas', 'icono': Icons.card_membership_rounded, 'color': Colors.blueGrey.shade800, 'hint': 'Código de Voucher o DNI'},

    // --- SEGUROS ---
    {'empresa': 'Seguro Vehicular Rimac/Pacífico', 'categoria': 'Seguros', 'subcategoria': 'Vehículos', 'icono': Icons.directions_car_rounded, 'color': Colors.blue.shade700, 'hint': 'Número de Placa o DNI Titular'},
    {'empresa': 'Seguro de Salud EPS', 'categoria': 'Seguros', 'subcategoria': 'Salud Familiar', 'icono': Icons.health_and_safety_rounded, 'color': Colors.red.shade600, 'hint': 'Número de DNI del Asegurado'},
    {'empresa': 'Seguro de Vida Alfin', 'categoria': 'Seguros', 'subcategoria': 'Vida e Inversión', 'icono': Icons.volunteer_activism_rounded, 'color': AlfinColors.purpura, 'hint': 'Número de DNI o Contrato de Póliza'},
    {'empresa': 'SOAT Digital Interseguro', 'categoria': 'Seguros', 'subcategoria': 'SOAT Electrónico', 'icono': Icons.assignment_turned_in_rounded, 'color': Colors.green.shade600, 'hint': 'Número de Placa del Vehículo'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categorias.length, vsync: this);
    // Escucha cambios de pestaña para redibujar o limpiar búsquedas si fuera necesario
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {}); 
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AlfinColors.fondoGris,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Cabecera estilizada con gradiente corporativo
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AlfinColors.naranja, AlfinColors.naranjaFuerte],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 12,
                left: 16,
                right: 16,
                bottom: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        "Pago de Servicios",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      // FIJADO: Removido el Spacer() interno que causaba el Crash instantáneo
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AlfinColors.purpura.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_outline_rounded, color: Colors.white, size: 14),
                            SizedBox(width: 5), // Espaciado seguro controlado
                            Text(
                              "Seguro", 
                              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "¿Qué servicio deseas pagar hoy?",
                    style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: "Busca Enel, Sedapal, Win, Movistar, SOAT...",
                        hintStyle: TextStyle(color: Colors.black38, fontSize: 13.5),
                        prefixIcon: Icon(Icons.search_rounded, color: AlfinColors.purpura),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      onChanged: (value) {
                        setState(() {}); // Filtra reactivamente en tiempo real
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            
            // TabBar dinámico integrado horizontalmente
            TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: Colors.white,
              unselectedLabelColor: AlfinColors.purpura,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  colors: [AlfinColors.purpura, Color(0xFF6B1D8C)],
                ),
              ),
              tabs: _categorias.map((cat) {
                return Tab(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat['icono'], size: 16),
                        const SizedBox(width: 6),
                        Text(cat['nombre'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            // Contenedor principal de listas de servicios
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: _categorias.map((cat) {
                  final query = _searchController.text.toLowerCase().trim();
                  
                  // Motor lógico de filtrado semántico
                  final listaFiltrada = _servicios.where((serv) {
                    final empresa = serv['empresa'].toString().toLowerCase();
                    final subcat = (serv['subcategoria'] ?? '').toString().toLowerCase();
                    final coincideBusqueda = empresa.contains(query) || subcat.contains(query);
                    
                    if (query.isNotEmpty) {
                      return coincideBusqueda;
                    }
                    return serv['categoria'] == cat['nombre'];
                  }).toList();

                  if (listaFiltrada.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    physics: const BouncingScrollPhysics(),
                    itemCount: listaFiltrada.length,
                    itemBuilder: (context, index) {
                      return _buildServiceCard(context, listaFiltrada[index]);
                    },
                  );
                }).toList(),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, Map<String, dynamic> item) {
    final Color itemColor = (item['color'] is Color) ? item['color'] : AlfinColors.purpura;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AlfinColors.naranja.withOpacity(0.12), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: itemColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(item['icono'], color: itemColor, size: 24),
        ),
        title: Text(
          item['empresa'],
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: Text(
            (item['subcategoria'] ?? '').toString(), 
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AlfinColors.naranja.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_forward_ios_rounded, color: AlfinColors.naranja, size: 14),
        ),
        onTap: () => _mostrarDialogoPago(context, item),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 55, color: AlfinColors.purpura.withOpacity(0.4)),
            const SizedBox(height: 12),
            const Text(
              "No encontramos convenios o empresas",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54, fontSize: 14),
            ),
            const SizedBox(height: 4),
            const Text(
              "Intenta usar otra palabra clave.",
              style: TextStyle(color: Colors.black38, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarDialogoPago(BuildContext context, Map<String, dynamic> item) {
    final TextEditingController inputController = TextEditingController();
    final Color itemColor = (item['color'] is Color) ? item['color'] : AlfinColors.purpura;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          padding: EdgeInsets.only(
            top: 24,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: itemColor.withOpacity(0.1),
                    child: Icon(item['icono'], color: itemColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['empresa'],
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                        ),
                        Text(
                          "Recaudación Segura Alfin • ${(item['subcategoria'] ?? '')}",
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 24),
              Text(
                "Ingresa el ${item['hint'] ?? 'Código'}",
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AlfinColors.purpura),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: AlfinColors.fondoGris,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AlfinColors.naranja.withOpacity(0.3)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: TextField(
                  controller: inputController,
                  keyboardType: TextInputType.text,
                  style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  decoration: InputDecoration(
                    hintText: "Ej. Código identificador de pago",
                    hintStyle: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.normal, fontSize: 13),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AlfinColors.naranja, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      "La consulta de deuda en el Core de ${item['empresa']} es inmediata y sin cobro de comisiones adicionales.",
                      style: TextStyle(color: Colors.grey[600], fontSize: 11, height: 1.2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AlfinColors.naranja, AlfinColors.naranjaFuerte],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AlfinColors.purpura,
                          content: Text("Consultando base de datos de ${item['empresa']}..."),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text(
                      "CONSULTAR DEUDA",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}