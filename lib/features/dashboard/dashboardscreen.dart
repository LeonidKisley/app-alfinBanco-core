import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Importaciones existentes
import 'package:alfinbancoapp/features/dashboard/detallecreditoscreen.dart';
import 'package:alfinbancoapp/features/dashboard/transferenciasscreen.dart';
import 'package:alfinbancoapp/features/dashboard/detalletransaccionscreen.dart';
import 'package:alfinbancoapp/features/dashboard/solicitudprestamoscreen.dart';
import 'package:alfinbancoapp/features/dashboard/data/historialcreditosscreen.dart'; 
import 'package:alfinbancoapp/features/dashboard/data/solicitudservicescreen.dart';
import 'package:alfinbancoapp/features/notificación/notificacionesscreen.dart'; 

// Nuevas importaciones
import 'package:alfinbancoapp/features/dashboard/serviciosscreen.dart';
import 'package:alfinbancoapp/features/dashboard/cambiotiposcreen.dart';
import 'package:alfinbancoapp/features/dashboard/mistarjetasscreen.dart';

class AlfinColors {
  static const Color purpura = Color(0xFF8B2BB3);
  static const Color naranja = Color(0xFFFF6A00);
  static const Color naranjaFuerte = Color(0xFFE63900); 
  static const Color fondoGris = Color(0xFFF4F6F9);
}

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic> clientePerfil;

  const DashboardScreen({super.key, required this.clientePerfil});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final supabase = Supabase.instance.client;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  int nuevasNotificacionesContador = 0;
  List<Map<String, dynamic>> listaNotificacionesParaScreen = [];

  // Mapa en memoria para recordar los estados anteriores de cada solicitud y evitar disparos duplicados o falsos positivos
  final Map<String, String> _estadosAnterioresSolicitudes = {};

  final List<Map<String, dynamic>> _transacciones = [
    {
      'detalle': 'Supermercados Plaza Vea',
      'tipo': 'Compra tarjeta',
      'fecha': '14 Jun',
      'monto': -45.50,
      'icono': Icons.shopping_bag_rounded,
      'color': AlfinColors.naranja,
    },
    {
      'detalle': 'Yape recibido - Juan Pérez',
      'tipo': 'Transferencia',
      'fecha': '13 Jun',
      'monto': 25.00,
      'icono': Icons.account_balance_wallet_rounded,
      'color': Colors.green,
    },
    {
      'detalle': 'Transf. Interbancaria Recibida',
      'tipo': 'Abono Core',
      'fecha': '12 Jun',
      'monto': 350.00,
      'icono': Icons.arrow_downward_rounded,
      'color': Colors.green,
    },
    {
      'detalle': 'Suscripción Netflix Entertainment',
      'tipo': 'Cargo automático',
      'fecha': '10 Jun',
      'monto': -44.90,
      'icono': Icons.play_circle_fill_rounded,
      'color': Colors.redAccent,
    },
    {
      'detalle': 'Retiro Cajero Alfin - Lima',
      'tipo': 'Efectivo',
      'fecha': '08 Jun',
      'monto': -100.00,
      'icono': Icons.local_atm_rounded,
      'color': Colors.blueGrey,
    }
  ];

  @override
  void initState() {
    super.initState();
    _configurarNotificacionesSistema();
    conectarRealtimeSolicitudes();
    escucharCambiosDeEstadoRealtime();
  }
  void escucharCambiosDeEstadoRealtime() {
    final String dniCliente = widget.clientePerfil['dni'].toString();

    // Escucha en tiempo real la tabla de tus solicitudes filtrada por el cliente actual
    supabase
        .from('solicitudes_prestamo') 
        .stream(primaryKey: ['id'])
        .eq('cliente_id', dniCliente)
        .listen((List<Map<String, dynamic>> solicitudes) {
          
          // Buscamos si alguna solicitud cambió a un estado final recientemente
          for (var solicitud in solicitudes) {
            String estado = solicitud['estado'].toString().toUpperCase();
            
            // Si el estado es APROBADO o RECHAZADO, generamos la alerta
            if (estado == 'APROBADO' || estado == 'RECHAZADO') {
              
              // Evitamos duplicar si la notificación ya fue añadida a la lista local
              bool yaExiste = listaNotificacionesParaScreen.any((n) => n['solicitud_id'] == solicitud['id']);
              
              if (!yaExiste) {
                if (mounted) {
                  setState(() {
                    // Incrementamos el contador de la campana del Dashboard
                    nuevasNotificacionesContador++; 
                    
                    // Guardamos la información detallada para enviarla a la otra pantalla
                    listaNotificacionesParaScreen.insert(0, {
                      'solicitud_id': solicitud['id'],
                      'titulo': estado == 'APROBADO' ? '¡Crédito Aprobado! 🎉' : 'Solicitud Rechazada ❌',
                      'detalle': estado == 'APROBADO' 
                          ? 'Tu solicitud de préstamo por S/ ${solicitud['monto']} ha sido aprobada.' 
                          : 'Tu solicitud ha sido denegada. Revisa los motivos.',
                      'fecha': DateTime.now().toString(),
                    });
                  });
                }
              }
            }
          }
    });
  }
  
  Future<void> _configurarNotificacionesSistema() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    await _localNotifications.initialize(initializationSettings);
  }

  Future<void> _mostrarNotificacionNativa(String titulo, String cuerpo) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'alfin_core_channel_id', 
      'Alertas de Crédito Core', 
      channelDescription: 'Notificaciones en tiempo real sobre aprobación de créditos',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );
    await _localNotifications.show(0, titulo, cuerpo, platformChannelSpecifics);
  }

  void conectarRealtimeSolicitudes() {
    final String dniCliente = widget.clientePerfil['dni']?.toString() ?? '';
    if (dniCliente.isEmpty) return;

    supabase
        .from('solicitudes_prestamo')
        .stream(primaryKey: ['id'])
        .eq('cliente_id', dniCliente)
        .listen((List<Map<String, dynamic>> listaSolicitudes) {
      
      if (listaSolicitudes.isEmpty) return;

      for (var solicitud in listaSolicitudes) {
        final String idSolicitud = (solicitud['id'] ?? '').toString();
        // Limpiamos espacios y pasamos a Mayúsculas para evitar errores de tipeo en Base de Datos
        final String estadoActual = (solicitud['estado'] ?? 'PENDIENTE').toString().toUpperCase().trim();
        final String motivoRechazo = (solicitud['motivo_rechazo'] ?? 'No especificado por el Core').toString();

        if (idSolicitud.isEmpty) continue;

        // Si es la primera vez que lee la solicitud, guardamos su estado base
        if (!_estadosAnterioresSolicitudes.containsKey(idSolicitud)) {
          _estadosAnterioresSolicitudes[idSolicitud] = estadoActual;
          continue;
        }

        final String estadoAnterior = _estadosAnterioresSolicitudes[idSolicitud]!;

        // Cambio de estado - estado solicitudCredito
        if (estadoAnterior != estadoActual) {
          _estadosAnterioresSolicitudes[idSolicitud] = estadoActual; 

          String tituloNotif = "Actualización de Solicitud 🔔";
          String detalleNotif = "Tu solicitud #$idSolicitud cambió al estado: $estadoActual.";

          // Personalización visual según la respuesta
          if (estadoActual.contains('APROBAD')) {
            tituloNotif = "¡Solicitud APROBADA! 🎉";
            detalleNotif = "Tu solicitud de crédito con ID #$idSolicitud ha sido aprobada. Revisa tu cronograma de pagos.";
          } else if (estadoActual.contains('RECHAZAD')) {
            tituloNotif = "Solicitud Rejected ❌";
            detalleNotif = "Tu solicitud con ID #$idSolicitud ha sido rechazada. Motivo: $motivoRechazo.";
          }

          // Alerta nativa push de Android
          _mostrarNotificacionNativa(tituloNotif, detalleNotif);

          // CORRECCIÓN CLAVE: Agregamos al proveedor e incrementamos el contador 
          // DENTRO de setState para forzar a la campana a redibujarse inmediatamente.
          if (mounted) {
            setState(() {
              NotificacionesProvider.agregarCambioEstado(
                id: idSolicitud,
                titulo: tituloNotif,
                detalle: detalleNotif,
              );
            });
          }
        }
      }
    });
  }

  void _irASolicitarPrestamo(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SolicitungPrestamoScreen(
          dniLogueado: widget.clientePerfil['dni']?.toString(), 
        ),
      ),
    ).then((_) {
      if (!mounted) return;

      final codigoNuevo = SolicitudPrestamoService.ultimoCodigoSolicitado;

      // Si el servicio confirma que se envió una solicitud NUEVA en esta navegación, agregamos al provider global
      if (codigoNuevo != null && codigoNuevo.isNotEmpty) {
        setState(() {
          NotificacionesProvider.agregarCambioEstado(
            id: codigoNuevo,
            titulo: 'Solicitud Enviada 📩',
            detalle: 'La solicitud $codigoNuevo ingresó al sistema con éxito. Estado: PENDIENTE.',
          );
        });

        SolicitudPrestamoService.ultimoCodigoSolicitado = null;
      }
    });
  }

  Future<void> _cerrarSesionEfectivo(BuildContext context) async {
    try {
      await supabase.auth.signOut();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error al cerrar sesión")),
        );
      }
    }
  }

  

  @override
  Widget build(BuildContext context) {
    final String nombreCompleto = widget.clientePerfil['nombres'] ?? 'Cliente Alfin';
    final String inicial = nombreCompleto.isNotEmpty ? nombreCompleto[0].toUpperCase() : 'C';

    final int contadorCampana = NotificacionesProvider.contadorNoLeidas;  

    return Scaffold(
      backgroundColor: AlfinColors.fondoGris,
      body: SafeArea(
        top: false, 
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity, 
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AlfinColors.naranja, AlfinColors.naranjaFuerte],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(26),
                    bottomRight: Radius.circular(26),
                  ),
                ),
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 12, 
                  left: 16, 
                  right: 16, 
                  bottom: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white.withOpacity(0.25),
                          child: Text(
                            inicial, 
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Hola, $nombreCompleto", 
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17, letterSpacing: -0.3),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        
                        // STACK INTEGRADO CON CONECTIVIDAD AL PROVIDER GLOBAL EN TIEMPO REAL
                   Stack(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications, color: Colors.white),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => NotificacionesScreen(
                                  notificaciones: NotificacionesProvider.listaGlobal,
                                ),
                              ),
                            ).then((_) {

                              if (mounted) {
                                setState(() {
                                  NotificacionesProvider.marcarComoLeidas();
                                });
                              }
                            });
                          },
                        ),
                        if (contadorCampana > 0)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                  color: Color(0xFF9D00FF),
                                  shape: BoxShape.circle,
                                ),
                              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                              child: Text(
                                '$contadorCampana',
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                        
                        IconButton(
                          icon: const Icon(Icons.logout_rounded, color: Colors.white), 
                          tooltip: "Cerrar Sesión",
                          onPressed: () => _cerrarSesionEfectivo(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18), 
                    InteractiveBalanceCard(saldoInicial: widget.clientePerfil['saldo']?.toString() ?? "1,550,000.00"),
                  ],
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.only(left: 18.0, right: 18.0, top: 16.0), 
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Accesos rápidos", 
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.black, letterSpacing: -0.2)
                    ),
                    const SizedBox(height: 6), 
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.98,
                      children: [
                        _buildQuickActionButton(
                          label: "Transferir", 
                          icon: Icons.swap_horiz_rounded, 
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TransferScreen())),
                        ),
                        _buildQuickActionButton(
                          label: "Servicios", 
                          icon: Icons.receipt_long_rounded, 
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ServiciosScreen())),
                        ),
                        _buildQuickActionButton(
                          label: "Crédito ya", 
                          icon: Icons.monetization_on_rounded, 
                          onTap: () => _irASolicitarPrestamo(context),
                        ),
                       _buildQuickActionButton(
                        label: "Historial créditos", 
                        icon: Icons.history_rounded, 
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HistorialCreditosScreen(
                                dniLogueado: widget.clientePerfil['dni']?.toString(),
                              ),
                            ),
                          ).then((huboCambioEnHistorial) {
                            // AQUÍ ESTÁ EL CAMBIO CLAVE: Cuando vuelves del Historial...
                            if (huboCambioEnHistorial == true && mounted) {
                              setState(() {
                                // Forzamos al proveedor global a agregar una alerta de prueba
                                NotificacionesProvider.agregarCambioEstado(
                                  id: "CORE-LOCAL",
                                  titulo: "Cambio Detectado 🎉",
                                  detalle: "Se procesó una acción en el historial de créditos.",
                                );
                              });
                            }
                          });
                        },
                      ),
                        _buildQuickActionButton(
                          label: "Cambio Tipo", 
                          icon: Icons.currency_exchange_rounded, 
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CambioTipoScreen())),
                        ),
                        _buildQuickActionButton(
                          label: "Mis Tarjetas", 
                          icon: Icons.credit_card_rounded, 
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MisTarjetasScreen())),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildCampaignCard(context, AlfinColors.purpura, AlfinColors.naranja),
                    const SizedBox(height: 24),
                    const Text("Descubre más beneficios", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _buildPromoCard(Icons.qr_code_scanner_rounded, "Paga con QR", "Escanea en tiendas", Colors.blue, "HOT"),
                          _buildPromoCard(Icons.trending_up_rounded, "Plazo Fijo", "Gana hasta 8.5% TREA", Colors.teal, "NUEVO"),
                          _buildPromoCard(Icons.security_rounded, "Seguro Alfin", "Protección 24/7 tarjetas", Colors.purple, "PREMIUM"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Últimos movimientos", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                        TextButton(
                          onPressed: () {}, 
                          child: const Text("Ver todo", style: TextStyle(color: AlfinColors.purpura, fontWeight: FontWeight.bold))
                        )
                      ],
                    ),
                    const SizedBox(height: 4),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _transacciones.length,
                      itemBuilder: (context, index) {
                        final tx = _transacciones[index];
                        final esNegativo = tx['monto'] < 0;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                            ],
                            border: Border.all(color: Colors.grey[100]!)
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            leading: CircleAvatar(
                              backgroundColor: tx['color'].withOpacity(0.08), 
                              child: Icon(tx['icono'], color: tx['color'], size: 20)
                            ),
                            title: Text(tx['detalle'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.black87)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 2.0),
                              child: Text("${tx['tipo']} • ${tx['fecha']}", style: const TextStyle(fontSize: 12, color: Colors.black45)),
                            ),
                            trailing: Text(
                              "${esNegativo ? '-' : '+'} S/ ${tx['monto'].abs().toStringAsFixed(2)}", 
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: esNegativo ? Colors.black87 : Colors.green[700])
                            ),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetalleTransaccionScreen(transaccion: tx))),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildQuickActionButton({required String label, required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap, 
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(18), 
          border: Border.all(color: AlfinColors.naranja, width: 2.5),
          boxShadow: [
            BoxShadow(color: AlfinColors.naranja.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 3))
          ]
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AlfinColors.purpura, size: 24), 
            const SizedBox(height: 6), 
            Text(
              label, 
              style: const TextStyle(color: AlfinColors.purpura, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: -0.3),
              textAlign: TextAlign.center,
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCard(IconData icon, String titulo, String subtitulo, Color colorBase, String tag) {
    return Container(
      width: 175,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                backgroundColor: colorBase.withOpacity(0.1),
                radius: 16,
                child: Icon(icon, color: colorBase, size: 18),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: colorBase.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                child: Text(tag, style: TextStyle(color: colorBase, fontSize: 8.5, fontWeight: FontWeight.w900)),
              )
            ],
          ),
          const SizedBox(height: 14),
          Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
          const SizedBox(height: 3),
          Text(subtitulo, style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.2)),
        ],
      ),
    );
  }

  Widget _buildCampaignCard(BuildContext context, Color primary, Color secondary) {
    return Container(
      width: double.infinity, 
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(20), 
        border: Border.all(color: primary.withOpacity(0.15), width: 1.2),
        boxShadow: [
          BoxShadow(color: primary.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 6))
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, 
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: secondary.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(Icons.star_rounded, color: secondary, size: 20)
              ), 
              const SizedBox(width: 10), 
              const Text("¡Tienes un préstamo aprobado!", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AlfinColors.purpura))
            ],
          ),
          const SizedBox(height: 10),
          const Text("Retira hasta S/ 8,000 hoy mismo sin trámites engorrosos de manera 100% digital e inmediata.", style: TextStyle(fontSize: 12.5, color: Colors.black54, height: 1.35)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity, 
            height: 42, 
            child: ElevatedButton(
              onPressed: () => _irASolicitarPrestamo(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: secondary, 
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
              ), 
              child: const Text("QUIERO MI EFECTIVO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.5, letterSpacing: 0.5))
            )
          ),
        ]
      ),
    );
  }
}

class InteractiveBalanceCard extends StatefulWidget {
  final String saldoInicial;
  const InteractiveBalanceCard({super.key, required this.saldoInicial});
  @override
  State<InteractiveBalanceCard> createState() => _InteractiveBalanceCardState();
}

class _InteractiveBalanceCardState extends State<InteractiveBalanceCard> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _ocultarMonto = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final double value = _pulseController.value;
        final double microEscala = 1.0 + (0.012 * math.sin(value * 2 * math.pi));
        final double destelloOpacidad = 0.25 + (0.15 * math.cos(value * 4 * math.pi));

        return Transform.scale(
          scale: microEscala, 
          child: Container(
            width: double.infinity, 
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: const BoxDecoration(
              color: Colors.transparent, 
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: destelloOpacidad,
                    child: CustomPaint(
                      painter: LightGlowPainter(animationValue: value),
                    ),
                  ),
                ),
                ShaderMask(
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      begin: Alignment(-2.0 + (value * 4.0), -0.5), 
                      end: Alignment(0.0 + (value * 4.0), 0.5),
                      colors: [
                        Colors.white.withOpacity(0.0), 
                        Colors.white.withOpacity(0.2), 
                        Colors.white.withOpacity(0.45), 
                        Colors.white.withOpacity(0.2), 
                        Colors.white.withOpacity(0.0)
                      ],
                      stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
                    ).createShader(bounds);
                  },
                  child: child,
                ),
              ],
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "SALDO DISPONIBLE TOTAL", 
                style: TextStyle(color: Colors.white.withOpacity(0.95), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)
              ),
              StatefulBuilder(
                builder: (context, setLocalState) {
                  return IconButton(
                    onPressed: () {
                      setLocalState(() => _ocultarMonto = !_ocultarMonto);
                      setState(() {});
                    },
                    icon: Icon(_ocultarMonto ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.white, size: 20),
                    constraints: const BoxConstraints(), 
                    padding: EdgeInsets.zero,
                  );
                }
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline, 
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text("S/ ", style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w400)),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 200), 
                crossFadeState: _ocultarMonto ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                firstChild: Text(widget.saldoInicial, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                secondChild: const Padding(padding: EdgeInsets.only(top: 4), child: Text("••••••", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2))),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LightGlowPainter extends CustomPainter {
  final double animationValue;
  LightGlowPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final path = Path();
    double shift = size.width * animationValue;
    path.moveTo(-50 + shift, 0);
    path.lineTo(50 + shift, size.height);
    path.moveTo(-20 + shift, 0);
    path.lineTo(80 + shift, size.height);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant LightGlowPainter oldDelegate) => true;
}