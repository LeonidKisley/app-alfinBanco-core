import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AlfinColors {
  static const Color purpura = Color(0xFF8B2BB3);
  static const Color naranja = Color(0xFFFF6A00);
  static const Color naranjaFuerte = Color(0xFFE63900); 
  static const Color fondoGris = Color(0xFFF4F6F9);
}

@immutable
class MonedaModel {
  final String codigo;
  final String nombre;
  final String bandera;
  final double tasaRespectoAlSol;

  const MonedaModel({
    required this.codigo,
    required this.nombre,
    required this.bandera,
    required this.tasaRespectoAlSol,
  });
}

class CambioTipoScreen extends StatefulWidget {
  const CambioTipoScreen({super.key});

  @override
  State<CambioTipoScreen> createState() => _CambioTipoScreenState();
}

class _CambioTipoScreenState extends State<CambioTipoScreen> {
  final TextEditingController _montoController = TextEditingController(text: "100.00");
  final TextEditingController _resultadoController = TextEditingController();
  
  static const List<MonedaModel> _monedasDisponibles = [
    MonedaModel(codigo: "PEN", nombre: "Soles Peruanos", bandera: "🇵🇪", tasaRespectoAlSol: 1.0),
    MonedaModel(codigo: "USD", nombre: "Dólares Americanos", bandera: "🇺🇸", tasaRespectoAlSol: 3.75),
    MonedaModel(codigo: "EUR", nombre: "Euros Comunidad", bandera: "🇪🇺", tasaRespectoAlSol: 4.08),
  ];

  MonedaModel _monedaOrigen = _monedasDisponibles[1]; 
  MonedaModel _monedaDestino = _monedasDisponibles[0]; 
  
  double _resultado = 0.0;
  double _tasaCompraEfectiva = 0.0;
  double _tasaVentaEfectiva = 0.0;

  List<double> _puntosGrafico = [0.5, 0.7, 0.4, 0.8, 0.6, 0.9, 0.85];

  @override
  void initState() {
    super.initState();
    _actualizarTasasYCalculo();
  }

  void _actualizarTasasYCalculo() {
    final double factorOrigen = _monedaOrigen.tasaRespectoAlSol;
    final double factorDestino = _monedaDestino.tasaRespectoAlSol;
    final double tasaBase = factorOrigen / factorDestino;

    if (_monedaIdentica()) {
      _tasaCompraEfectiva = 1.0;
      _tasaVentaEfectiva = 1.0;
    } else {
      _tasaCompraEfectiva = tasaBase * 0.992;
      _tasaVentaEfectiva = tasaBase * 1.008;
    }

    _ejecutarConversion(_montoController.text);
  }

  bool _monedaIdentica() => _monedaOrigen.codigo == _monedaDestino.codigo;

  void _ejecutarConversion(String valor) {
    final double monto = double.tryParse(valor) ?? 0.0;
    setState(() {
      _resultado = monto * _tasaCompraEfectiva;
      _resultadoController.text = _resultado.toStringAsFixed(2);
    });
  }

  void _invertirDivisas() {
    setState(() {
      final temp = _monedaOrigen;
      _monedaOrigen = _monedaDestino;
      _monedaDestino = temp;
      
      final random = math.Random();
      _puntosGrafico = List.generate(7, (_) => random.nextDouble() * 0.7 + 0.2);

      _actualizarTasasYCalculo();
    });
  }

  @override
  void dispose() {
    _montoController.dispose();
    _resultadoController.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool esEstable = _monedaOrigen.codigo == "PEN" || _monedaDestino.codigo == "EUR";
    final double paddingTop = MediaQuery.of(context).padding.top;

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
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                padding: EdgeInsets.only(
                  top: paddingTop + 12,
                  left: 16,
                  right: 16,
                  bottom: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          "Mesa de Cambio",
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AlfinColors.purpura.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withOpacity(0.3)),
                          ),
                          child: const Text("Bolsa en Vivo", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTasaPanel("TASA COMPRA", _tasaCompraEfectiva.toStringAsFixed(4)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTasaPanel("TASA VENTA", _tasaVentaEfectiva.toStringAsFixed(4)),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))
                        ],
                        border: Border.all(color: Colors.grey[100]!),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            children: [
                              _buildDivisaSelectorRow(
                                title: "Tú entregas",
                                controller: _montoController,
                                monedaSeleccionada: _monedaOrigen,
                                enabled: true,
                                onChangedMoneda: (nuevaMoneda) {
                                  setState(() {
                                    _monedaOrigen = nuevaMoneda!;
                                    _actualizarTasasYCalculo();
                                  });
                                },
                                onChangedTexto: _ejecutarConversion,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(height: 1, color: AlfinColors.fondoGris),
                              ),
                              _buildDivisaSelectorRow(
                                title: "Tú recibes (Estimado)",
                                controller: _resultadoController, 
                                monedaSeleccionada: _monedaDestino,
                                enabled: false,
                                onChangedMoneda: (nuevaMoneda) {
                                  setState(() {
                                    _monedaDestino = nuevaMoneda!;
                                    _actualizarTasasYCalculo();
                                  });
                                },
                              ),
                            ],
                          ),
                          Positioned(
                            child: GestureDetector(
                              onTap: _invertirDivisas,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(colors: [AlfinColors.purpura, Color(0xFF6B1D8C)]),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(color: AlfinColors.purpura, blurRadius: 8, offset: Offset(0, 3))
                                  ]
                                ),
                                child: const Icon(Icons.swap_vert_rounded, color: Colors.white, size: 24),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Analítica de Mercado (${_monedaOrigen.codigo}/${_monedaDestino.codigo})",
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text("${_monedaOrigen.bandera} ➔ ${_monedaDestino.bandera}", style: const TextStyle(fontSize: 16)),
                                  const SizedBox(width: 8),
                                  Text(
                                    esEstable ? "Variación Estable" : "Variación Volátil",
                                    style: TextStyle(
                                      fontSize: 12, 
                                      fontWeight: FontWeight.bold, 
                                      color: esEstable ? Colors.green[700] : Colors.orange[800]
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                esEstable ? "+0.04%" : "-0.41%", 
                                style: TextStyle(fontWeight: FontWeight.bold, color: esEstable ? Colors.green : Colors.red, fontSize: 13)
                              )
                            ],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 100,
                            child: CustomPaint(
                              painter: BolsaGraficoPainter(
                                puntos: _puntosGrafico,
                                colorLinea: esEstable ? Colors.green : AlfinColors.naranja
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text("09:00 AM", style: TextStyle(fontSize: 10, color: Colors.grey)),
                              Text("12:00 PM", style: TextStyle(fontSize: 10, color: Colors.grey)),
                              Text("En vivo (BVL)", style: TextStyle(fontSize: 10, color: AlfinColors.purpura, fontWeight: FontWeight.bold)),
                            ],
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AlfinColors.purpura.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AlfinColors.purpura.withOpacity(0.15)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.analytics_rounded, color: AlfinColors.purpura, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _monedaIdentica()
                                  ? "Selecciona dos monedas distintas para evaluar el spread en tiempo real."
                                  : "Según indicadores actuales, el spread para cambiar ${_monedaOrigen.codigo} es óptimo en este bloque horario.",
                              style: TextStyle(fontSize: 12, color: Colors.black.withOpacity(0.7), height: 1.3),
                            ),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AlfinColors.naranja, AlfinColors.naranjaFuerte],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: AlfinColors.naranja.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
                          ]
                        ),
                        child: ElevatedButton(
                          onPressed: _monedaIdentica() ? null : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AlfinColors.purpura,
                                content: Text("Cerrando trato preferencial en el Core: ${_monedaOrigen.codigo} a ${_monedaDestino.codigo}"),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text(
                            "EFECTUAR CAMBIO EN EL CORE",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTasaPanel(String tipo, String valor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          Text(tipo, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(valor, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildDivisaSelectorRow({
    required String title,
    required TextEditingController controller,
    required MonedaModel monedaSeleccionada,
    required bool enabled,
    required ValueChanged<MonedaModel?> onChangedMoneda,
    ValueChanged<String>? onChangedTexto,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            SizedBox(
              width: 150,
              child: TextField(
                controller: controller,
                enabled: enabled,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: onChangedTexto,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.black87),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: AlfinColors.fondoGris,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey[200]!)
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<MonedaModel>(
              value: monedaSeleccionada,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AlfinColors.purpura, size: 20),
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
              onChanged: onChangedMoneda,
              items: _monedasDisponibles.map((MonedaModel moneda) {
                return DropdownMenuItem<MonedaModel>(
                  value: moneda,
                  child: Row(
                    children: [
                      Text(moneda.bandera, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(moneda.codigo, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        )
      ],
    );
  }
}

class BolsaGraficoPainter extends CustomPainter {
  final List<double> puntos;
  final Color colorLinea;

  BolsaGraficoPainter({required this.puntos, required this.colorLinea});

  @override
  void paint(Canvas canvas, Size size) {
    if (puntos.isEmpty) return;

    final paintLinea = Paint()
      ..color = colorLinea
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final double dx = size.width / (puntos.length - 1);

    path.moveTo(0, size.height * (1 - puntos[0]));

    for (int i = 1; i < puntos.length; i++) {
      double x0 = (i - 1) * dx;
      double y0 = size.height * (1 - puntos[i - 1]);
      double x1 = i * dx;
      double y1 = size.height * (1 - puntos[i]);

      path.cubicTo((x0 + x1) / 2, y0, (x0 + x1) / 2, y1, x1, y1);
    }

    final pathRelleno = Path.from(path);
    pathRelleno.lineTo(size.width, size.height);
    pathRelleno.lineTo(0, size.height);
    pathRelleno.close();

    final paintRelleno = Paint()
      ..shader = LinearGradient(
        colors: [colorLinea.withOpacity(0.2), colorLinea.withOpacity(0.0)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(pathRelleno, paintRelleno);
    canvas.drawPath(path, paintLinea);
  }

  @override
  bool shouldRepaint(covariant BolsaGraficoPainter oldDelegate) => 
      !listEquals(oldDelegate.puntos, puntos) || oldDelegate.colorLinea != colorLinea;
}