import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:alfinbancoapp/features/pagos/cronogramapagoscreen.dart';

class HistorialCreditosScreen extends StatefulWidget {
  final String? dniLogueado;

  const HistorialCreditosScreen({
    super.key,
    this.dniLogueado,
  });

  @override
  State<HistorialCreditosScreen> createState() => _HistorialCreditosScreenState();
}

class _HistorialCreditosScreenState extends State<HistorialCreditosScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final NumberFormat formatoMoneda = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);

  String? _dniCliente;
  String _nombreCompletoCliente = "Cargando...";
  bool _cargandoDatos = true;
  String? _mensajeError;

  static const Color naranjaAlfin = Color(0xFFFF6600);
  static const Color naranjaFuerteAlfin = Color(0xFFFF3C00);
  static const Color purpuraAlfin = Color(0xFF9D00FF);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _obtenerDniYCreditosAutomatico();
    });
  }

  /// Estrategia de recuperación de identidad del cliente.
  /// Intenta resolver el DNI mediante tres mecanismos redundantes:
  /// 1. El prefijo local de la dirección de correo electrónico institucional/personal.
  /// 2. Consulta relacional a la tabla intermedia 'perfiles_clientes'.
  /// 3. Atributos extendidos en los metadatos de autenticación de Supabase.
  void _obtenerDniYCreditosAutomatico() async {
    if (!mounted) return;
    setState(() {
      _cargandoDatos = true;
      _mensajeError = null;
    });

    String? dniBusqueda = widget.dniLogueado?.trim();

    if (dniBusqueda == null || dniBusqueda.isEmpty) {
      try {
        final sessionActiva = _supabase.auth.currentSession ?? 
            await _supabase.auth.refreshSession().then((value) => value.session);
        final usuarioActual = sessionActiva?.user ?? _supabase.auth.currentUser;
        
        if (usuarioActual != null) {
          if (usuarioActual.email != null) {
            final partesEmail = usuarioActual.email!.split('@');
            if (partesEmail.isNotEmpty) {
              final prefijo = partesEmail[0].trim();
              if (RegExp(r'^\d+$').hasMatch(prefijo)) {
                dniBusqueda = prefijo;
              }
            }
          }

          if (dniBusqueda == null || dniBusqueda.isEmpty) {
            final perfilPorId = await _supabase
                .from('perfiles_clientes')
                .select('dni')
                .eq('user_id', usuarioActual.id)
                .maybeSingle();

            if (perfilPorId != null && perfilPorId['dni'] != null) {
              dniBusqueda = perfilPorId['dni'].toString().trim();
            }
          }

          if (dniBusqueda == null || dniBusqueda.isEmpty) {
            final metadata = usuarioActual.userMetadata;
            if (metadata != null && metadata['dni'] != null) {
              dniBusqueda = metadata['dni'].toString().trim();
            }
          }
        }
      } catch (e) {
        debugPrint("Error de sincronización en sesión de usuario: $e");
      }
    }

    _dniCliente = dniBusqueda;

    if (_dniCliente == null || _dniCliente!.isEmpty) {
      if (!mounted) return;
      setState(() {
        _mensajeError = "La sesión de Supabase no se sincronizó a tiempo.\nPor favor, regresa a la pantalla anterior e intenta de nuevo.";
        _cargandoDatos = false;
      });
      return;
    }

    try {
      final perfil = await _supabase
          .from('perfiles_clientes')
          .select('nombres, apellidos')
          .eq('dni', _dniCliente!)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        if (perfil != null) {
          final nombres = perfil['nombres']?.toString() ?? '';
          final apellidos = perfil['apellidos']?.toString() ?? '';
          _nombreCompletoCliente = "$nombres $apellidos".trim();
        } else {
          _nombreCompletoCliente = "Usuario ID: $_dniCliente";
        }
        _cargandoDatos = false;
      });

    } catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = "Error de enlace con la base de datos de perfiles.";
        _cargandoDatos = false;
      });
    }
  } 

  String _formatearFecha(String? fechaRaw) {
    if (fechaRaw == null || fechaRaw.isEmpty) return '---';
    try {
      return DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.parse(fechaRaw).toLocal());
    } catch (_) {
      return fechaRaw.split('T')[0];
    }
  }

  Color _obtenerColorEstado(String? estado) {
    if (estado == null) return const Color(0xFFFFB300);
    switch (estado.toUpperCase().trim()) {
      case 'APROBADO':
      case 'APROBADA':
        return purpuraAlfin; 
      case 'RECHAZADO':
      case 'RECHAZADA':
        return const Color(0xFFC62828);
      default:
        return const Color(0xFFFFB300);
    }
  }

  String _construirTextoPlazo(int plazo, String? frecuenciaRaw) {
    final frecuencia = (frecuenciaRaw ?? 'mensual').toLowerCase().trim();
    if (frecuencia.contains('semanal') || frecuencia.contains('semana')) {
      return "$plazo ${plazo == 1 ? 'semana' : 'semanas'}";
    } else if (frecuencia.contains('quincenal') || frecuencia.contains('quincena')) {
      return "$plazo ${plazo == 1 ? 'quincena' : 'quincenas'}";
    } else {
      return "$plazo ${plazo == 1 ? 'mes' : 'meses'}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text(
          "Mis Créditos Solicitados", 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)
        ),
        backgroundColor: naranjaAlfin, 
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _cargandoDatos
          ? const Center(child: CircularProgressIndicator(color: naranjaAlfin))
          : _mensajeError != null
              ? _buildPantallaError(_mensajeError!)
              : Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [naranjaAlfin, naranjaFuerteAlfin], 
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.2),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.person_rounded, color: purpuraAlfin, size: 24), 
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _nombreCompletoCliente,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text("DNI: $_dniCliente", style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: StreamBuilder<List<Map<String, dynamic>>>(
                        stream: _supabase
                            .from('solicitudes_prestamo')
                            .stream(primaryKey: ['id'])
                            .eq('cliente_id', _dniCliente!), 
                        builder: (context, streamSnapshot) {
                          if (streamSnapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator(color: naranjaAlfin));
                          }
                          if (streamSnapshot.hasError) {
                            return Center(child: Text("Error: ${streamSnapshot.error}", style: const TextStyle(fontSize: 12, color: Colors.red)));
                          }

                          final solicitudes = streamSnapshot.data ?? [];

                          if (solicitudes.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.assignment_late_rounded, size: 55, color: Colors.grey[350]),
                                    const SizedBox(height: 15),
                                    Text(
                                      "El DNI $_dniCliente no registra solicitudes en la tabla 'solicitudes_prestamo'.",
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            itemCount: solicitudes.length,
                            itemBuilder: (context, index) {
                              final prestamo = solicitudes[index];
                              final idSolicitud = prestamo['id']?.toString() ?? '';
                              final estado = prestamo['estado']?.toString() ?? 'PENDIENTE';
                              final double monto = double.tryParse((prestamo['monto_solicitado'] ?? prestamo['monto'] ?? 0).toString()) ?? 0.0;
                              final int plazo = int.tryParse((prestamo['plazo_cuotas'] ?? 12).toString()) ?? 12;
                              final String frecuenciaPago = prestamo['frecuencia_pago']?.toString() ?? 'mensual';

                              bool fueAprobado = (estado.toUpperCase().trim() == 'APROBADO' || estado.toUpperCase().trim() == 'APROBADA');

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.grey[200]!),
                                ),
                                child: Column(
                                  children: [
                                    ListTile(
                                      title: Text("Crédito ID: #$idSolicitud", style: const TextStyle(fontWeight: FontWeight.bold)),
                                      subtitle: Text("Fecha: ${_formatearFecha(prestamo['fecha_solicitud']?.toString())}"),
                                      trailing: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(color: _obtenerColorEstado(estado).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                                        child: Text(estado.toUpperCase(), style: TextStyle(color: _obtenerColorEstado(estado), fontWeight: FontWeight.bold, fontSize: 11)),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 4),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text("Monto: ${formatoMoneda.format(monto)}", style: const TextStyle(fontWeight: FontWeight.bold, color: naranjaFuerteAlfin)),
                                          Text("Plazo: ${_construirTextoPlazo(plazo, frecuenciaPago)}"),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(14.0),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          icon: const Icon(Icons.calendar_month_rounded, size: 18),
                                          label: const Text(
                                            "Cronograma de Pagos", 
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: naranjaAlfin, 
                                            foregroundColor: Colors.white,
                                            disabledBackgroundColor: Colors.grey[200],
                                            disabledForegroundColor: Colors.grey[400],
                                            elevation: fueAprobado ? 2 : 0,
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          onPressed: fueAprobado 
                                              ? () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) => CronogramaPagoScreen(
                                                        solicitudId: idSolicitud,
                                                        monto: monto,
                                                        plazo: plazo,
                                                        frecuencia: frecuenciaPago,
                                                        tea: 45.0,
                                                      ),
                                                    ),
                                                  ).then((_) {
                                                    // Retorno de navegación controlado hacia el flujo raíz.
                                                    Navigator.pop(context, true);
                                                  });
                                                }
                                              : null,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildPantallaError(String mensaje) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 60, color: naranjaAlfin),
            const SizedBox(height: 16),
            Text(
              mensaje, 
              style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.bold), 
              textAlign: TextAlign.center
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: naranjaAlfin),
              onPressed: _obtenerDniYCreditosAutomatico, 
              child: const Text("Reintentar Cargar", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}