import 'dart:math'; 
import 'package:flutter/material.dart';
import 'package:alfinbancoapp/features/dashboard/data/solicitudservicescreen.dart';
import 'package:alfinbancoapp/features/notificación/notificacionesscreen.dart';

class DetalleCreditosScreen extends StatefulWidget {
  final String dniCliente;
  final String nombres;
  final String apellidos;
  final String tipoNegocio;
  final String ubicacion;
  final double montoSolicitado;
  final String frecuenciaPago;
  final int plazoCuotas;
  final String destinoPrestamo;
  final String situacionLaboral;
  final double ingresoMensual;
  final String tipoVivienda;
  final String referenciaUbicacion;
  final String? asesorId;
  final String asesorNombre;
  final double tasaInteresAnual;
  final double montoCuotaEstimado;
  final double montoTotalPagar;
  final String? garantia; 

  const DetalleCreditosScreen({
    super.key,
    required this.dniCliente,
    required this.nombres,
    required this.apellidos,
    required this.tipoNegocio,
    required this.ubicacion,
    required this.montoSolicitado,
    required this.frecuenciaPago,
    required this.plazoCuotas,
    required this.destinoPrestamo,
    required this.situacionLaboral,
    required this.ingresoMensual,
    required this.tipoVivienda,
    required this.referenciaUbicacion,
    required this.asesorId,
    required this.asesorNombre,
    required this.tasaInteresAnual,
    required this.montoCuotaEstimado,
    required this.montoTotalPagar,
    this.garantia,
  });

  @override
  State<DetalleCreditosScreen> createState() => _DetalleCreditosScreenState();
}

class _DetalleCreditosScreenState extends State<DetalleCreditosScreen> {
  final SolicitudPrestamoService _prestamoService = SolicitudPrestamoService();
  bool _enviandoSolicitud = false;
  late String _codigoCreditoUnico;

  static const Color naranjaAlfin = Color(0xFFFF5A24);

  @override
  void initState() {
    super.initState();
    _codigoCreditoUnico = _generarCodigoCredito();
  }

  /// Genera un identificador comercial temporal para la solicitud.
  /// La unicidad final y correlativa se valida a nivel de base de datos.
  String _generarCodigoCredito() {
    final random = Random();
    final numeroAleatorio = 1000 + random.nextInt(9000); 
    return "ALF-CRED-$numeroAleatorio";
  }

  /// Orquesta el envío asíncrono hacia el servicio persistente.
  /// Protege el estado del widget contra fugas de memoria si el contexto se destruye.
  void _confirmarYEnviarCredito() async {
    setState(() => _enviandoSolicitud = true);
    
    try {
      final exito = await _prestamoService.registrarSolicitudCompleta(
        id: _codigoCreditoUnico,
        clienteId: widget.dniCliente,
        monto: widget.montoSolicitado,
        frecuencia: widget.frecuenciaPago,
        cuotas: widget.plazoCuotas,
        destino: widget.destinoPrestamo,
        situacionLaboral: widget.situacionLaboral,
        ingreso: widget.ingresoMensual,
        tipoVivienda: widget.tipoVivienda,
        referencia: widget.referenciaUbicacion, 
        asesorId: widget.asesorId,
        garantia: widget.garantia,
      );

      if (!mounted) return;

      if (exito == true) {
        _mostrarMensajeExito();
      } else {
        _mostrarSnack("No se pudo procesar la solicitud. Verifique los datos.", Colors.redAccent);
      }
    } catch (e) {
      _mostrarSnack("Error al conectar con el servicio de créditos.", Colors.redAccent);
    } finally {
      if (mounted) setState(() => _enviandoSolicitud = false);
    }
  }

  /// Registra el ID transaccional en la memoria intermedia global del servicio
  /// para que la vista del Dashboard pueda capturarlo y renderizar el banner local.
  void _mostrarMensajeExito() {
    SolicitudPrestamoService.ultimoCodigoSolicitado = _codigoCreditoUnico;
    NotificacionesProvider.agregarNotificacion(id: _codigoCreditoUnico);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text("¡Enviado!", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          "Tu solicitud con código $_codigoCreditoUnico ha sido registrada con éxito. Podrás hacer seguimiento a su estado.",
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); 
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text(
              "ENTENDIDO", 
              style: TextStyle(color: naranjaAlfin, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }

  void _mostrarSnack(String mensaje, Color fondo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: fondo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text(
          "Resumen de Crédito",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white),
        ),
        backgroundColor: naranjaAlfin,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: _enviandoSolicitud
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: naranjaAlfin),
                    SizedBox(height: 15),
                    Text("Procesando solicitud...", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
                  ],
                ),
              )
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [naranjaAlfin, Color(0xFFE04E1D)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "SOLICITUD: $_codigoCreditoUnico",
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "MONTO TOTAL ESTIMADO A PAGAR",
                            style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "S/. ${widget.montoTotalPagar.toStringAsFixed(2)}",
                            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
                          ),
                          const Divider(color: Colors.white24, height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildMetricaFinanciera("Tu Cuota", "S/. ${widget.montoCuotaEstimado.toStringAsFixed(2)}"),
                              _buildMetricaFinanciera("Plazo", "${widget.plazoCuotas} Meses"),
                              _buildMetricaFinanciera("Tasa (TCEA)", "${widget.tasaInteresAnual.toStringAsFixed(1)}%"),
                            ],
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text("Condiciones Comerciales", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: naranjaAlfin)),
                    const SizedBox(height: 10),
                    _buildSeccionContenedor([
                      _buildDetalleRow("Código Identificador", _codigoCreditoUnico, resaltado: true),
                      _buildDetalleRow("Monto Solicitado Base", "S/. ${widget.montoSolicitado.toStringAsFixed(2)}"),
                      _buildDetalleRow("Frecuencia de Pago", widget.frecuenciaPago),
                      _buildDetalleRow("Destino del Crédito", widget.destinoPrestamo),
                      _buildDetalleRow("Garantía", widget.garantia ?? "Sin garantía"), 
                    ]),
                    const SizedBox(height: 20),
                    const Text("Información del Solicitante", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: naranjaAlfin)),
                    const SizedBox(height: 10),
                    _buildSeccionContenedor([
                      _buildDetalleRow("Cliente", "${widget.nombres} ${widget.apellidos}"),
                      _buildDetalleRow("Documento (DNI)", widget.dniCliente),
                      _buildDetalleRow("Giro comercial", widget.tipoNegocio),
                      _buildDetalleRow("Ingreso Mensual", "S/. ${widget.ingresoMensual.toStringAsFixed(2)}"),
                    ]),
                    const SizedBox(height: 20),
                    const Text("Residencia y Vivienda", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: naranjaAlfin)),
                    const SizedBox(height: 10),
                    _buildSeccionContenedor([
                      _buildDetalleRow("Régimen de Vivienda", widget.tipoVivienda),
                      _buildDetalleRow("Ubicación General", widget.ubicacion),
                      _buildDetalleRow("Referencia Domicilio", widget.referenciaUbicacion),
                    ]),
                    const SizedBox(height: 20),
                    const Text("Asesor Asignado", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: naranjaAlfin)),
                    const SizedBox(height: 10),
                    _buildSeccionContenedor([
                      _buildDetalleRow(
                        "Personal Corporativo", 
                        widget.asesorId != null ? widget.asesorNombre : "Asignación Automática (Sistema)",
                        resaltado: widget.asesorId != null,
                      ),
                    ]),
                    const SizedBox(height: 35),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: naranjaAlfin,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 2,
                        ),
                        onPressed: _confirmarYEnviarCredito,
                        child: const Text(
                          "CONFIRMAR Y ENVIAR SOLICITUD",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildMetricaFinanciera(String titulo, String valor) {
    return Column(
      children: [
        Text(titulo, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 3),
        Text(valor, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildSeccionContenedor(List<Widget> rows) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      child: Column(children: rows),
    );
  }

  Widget _buildDetalleRow(String etiqueta, String valor, {bool resaltado = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            etiqueta,
            style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500),
          ),
          Text(
            valor,
            style: TextStyle(
              fontSize: 12, 
              color: resaltado ? naranjaAlfin : Colors.black87, 
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}