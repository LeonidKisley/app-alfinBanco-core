import 'dart:math';
import 'package:flutter/material.dart';

class DetalleTransaccionScreen extends StatefulWidget {
  final Map<String, dynamic> transaccion;

  const DetalleTransaccionScreen({super.key, required this.transaccion});

  @override
  State<DetalleTransaccionScreen> createState() => _DetalleTransaccionScreenState();
}

class _DetalleTransaccionScreenState extends State<DetalleTransaccionScreen> with TickerProviderStateMixin {
  AnimationController? _fuegosController; 
  AnimationController? _pulsoController;
  Animation<double>? _pulsoAnimation;
  
  final List<_ParticulaFuego> _particulas = [];
  final Random _random = Random();
  int _ultimoEstallido = 0;

  double _montoRaw = 0.0;
  bool _esNegativo = false;
  String _tipoTransaccion = '';
  String _detalle = '';
  String _fecha = '';
  String _hora = '';
  String _metodo = '';
  String _operacion = '';

  @override
  void initState() {
    super.initState();

    _montoRaw = (widget.transaccion['monto'] ?? 0.0).toDouble();
    _esNegativo = _montoRaw < 0;
    _tipoTransaccion = (widget.transaccion['tipo'] ?? 'Transacción').toString().toUpperCase();

    _detalle = widget.transaccion['detalle'] ?? 'Compra / Transferencia';
    _fecha = widget.transaccion['fecha'] ?? '14 Jun';
    _hora = widget.transaccion['hora'] ?? '08:48 PM';
    _metodo = widget.transaccion['metodo'] ?? 'Tarjeta Débito Visa';
    
    _operacion = widget.transaccion['operacion'] ?? 'ALF-${_random.nextInt(899999) + 100000}';
    
    _fuegosController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..addListener(_actualizarParticulas);

    _fuegosController?.repeat(); 

    _pulsoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _pulsoAnimation = Tween<double>(begin: 4.0, end: 18.0).animate(
      CurvedAnimation(parent: _pulsoController!, curve: Curves.easeInOut),
    );

    _pulsoController?.repeat(reverse: true);
  }

  void _actualizarParticulas() {
    if (!mounted || _fuegosController == null) return;
    
    setState(() {
      final int ahora = DateTime.now().millisecondsSinceEpoch;
      
      if (ahora - _ultimoEstallido > 600 && _particulas.length < 180) {
        _crearExplosionMulticolor();
        _ultimoEstallido = ahora;
      }

      for (final particula in _particulas) {
        particula.actualizar();
      }
      
      _particulas.removeWhere((p) => p.opacidad <= 0);
    });
  }

  void _crearExplosionMulticolor() {
    final double centroX = _random.nextDouble() * 380 + 10;
    final double centroY = _random.nextDouble() * 600 + 50;
    final int cantidadChispas = _random.nextInt(15) + 35;
    
    for (int i = 0; i < cantidadChispas; i++) {
      _particulas.add(_ParticulaFuego(_random, centroX, centroY));
    }
  }

  @override
  void dispose() {
    _fuegosController?.dispose();
    _pulsoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color naranjaClaroAlfin = Color(0xFFFF7E29);
    const Color naranjaFuerteAlfin = Color(0xFFE63900); 
    const Color purpuraAlfin = Color(0xFF8B2BB3);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Comprobante Digital",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
        ),
        backgroundColor: naranjaClaroAlfin,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [naranjaClaroAlfin, naranjaFuerteAlfin],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _FuegosArtificialesPainter(_particulas),
              ),
            ),

            Positioned.fill(
              child: SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 25,
                              offset: const Offset(0, 10),
                            )
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: Stack(
                            children: [
                              Positioned(
                                bottom: -20,
                                right: -20,
                                child: Opacity(
                                  opacity: 0.05,
                                  child: Image.asset(
                                    'assets/alfinbancologo.png',
                                    width: 200,
                                    errorBuilder: (context, error, stackTrace) => const SizedBox(),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  children: [
                                    _pulsoAnimation == null
                                        ? const CircleAvatar(
                                            radius: 30,
                                            backgroundColor: Color(0xFFE8F5E9),
                                            child: Icon(Icons.check_circle, color: Colors.green, size: 42),
                                          )
                                        : AnimatedBuilder(
                                            animation: _pulsoAnimation!,
                                            builder: (context, child) {
                                              return Container(
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.green.withOpacity(0.35),
                                                      blurRadius: _pulsoAnimation!.value,
                                                      spreadRadius: _pulsoAnimation!.value / 3,
                                                    )
                                                  ],
                                                ),
                                                child: child,
                                              );
                                            },
                                            child: const CircleAvatar(
                                              radius: 30,
                                              backgroundColor: Color(0xFFE8F5E9),
                                              child: Icon(Icons.check_circle, color: Colors.green, size: 42),
                                            ),
                                          ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      "¡Operación Exitosa!",
                                      style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 19),
                                    ),
                                    const SizedBox(height: 30),
                                    
                                    Text(
                                      "${_esNegativo ? '-' : '+'} S/ ${_montoRaw.abs().toStringAsFixed(2)}",
                                      style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.black87, letterSpacing: -0.5),
                                    ),
                                    Text(
                                      _tipoTransaccion,
                                      style: TextStyle(fontSize: 12, color: Colors.grey[600], letterSpacing: 1.2, fontWeight: FontWeight.bold),
                                    ),
                                    
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 25),
                                      child: Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
                                    ),

                                    _buildVoucherRow("Detalle", _detalle),
                                    _buildVoucherRow("Fecha", _fecha),
                                    _buildVoucherRow("Hora", _hora),
                                    _buildVoucherRow("Medio de Pago", _metodo),
                                    _buildVoucherRow("N° de Operación", _operacion),
                                    
                                    const SizedBox(height: 15),
                                    Text(
                                      "Gracias por confiar en Alfin Banco",
                                      style: TextStyle(fontSize: 11, color: Colors.grey[400], fontStyle: FontStyle.italic),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: purpuraAlfin,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 5,
                          ),
                          child: const Text(
                            "REGRESAR AL INICIO",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoucherRow(String label, dynamic value) {
    final String displayValue = (value != null && value.toString().trim().isNotEmpty) 
        ? value.toString() 
        : '-';

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[500], fontWeight: FontWeight.w600)),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              displayValue,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticulaFuego {
  late double x;
  late double y;
  late double velocidadX;
  late double velocidadY;
  late double opacidad;
  late double radio;
  late Color color;

  _ParticulaFuego(Random random, double inicioX, double inicioY) {
    x = inicioX;
    y = inicioY;
    
    final double angulo = random.nextDouble() * 2 * pi;
    final double fuerzaExplosion = random.nextDouble() * 4.5 + 1.5; 
    
    velocidadX = cos(angulo) * fuerzaExplosion;
    velocidadY = sin(angulo) * fuerzaExplosion;
    
    opacidad = 1.0;
    radio = random.nextDouble() * 3.8 + 1.5; 
    
    final List<Color> coloresDisponibles = [
      const Color(0xFF00E676),
      const Color(0xFFFFEE58),
      const Color(0xFF2979FF),
      const Color(0xFFD500F9),
      const Color(0xFF00E5FF),
    ];

    color = coloresDisponibles[random.nextInt(coloresDisponibles.length)];
  }

  void actualizar() {
    x += velocidadX;
    y += velocidadY;
    
    velocidadX *= 0.95;
    velocidadY = (velocidadY * 0.95) + 0.10; 
    
    opacidad -= 0.014; 
    if (opacidad < 0) opacidad = 0;
  }
}

class _FuegosArtificialesPainter extends CustomPainter {
  final List<_ParticulaFuego> particulas;
  _FuegosArtificialesPainter(this.particulas);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particulas) {
      paint.color = p.color.withOpacity(p.opacidad);
      canvas.drawCircle(Offset(p.x, p.y), p.radio, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FuegosArtificialesPainter oldDelegate) => true;
}