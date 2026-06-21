import 'package:flutter/material.dart';

class ScoringScreen extends StatefulWidget {
  const ScoringScreen({super.key});

  @override
  State<ScoringScreen> createState() => _ScoringScreenState();
}

class _ScoringScreenState extends State<ScoringScreen> with TickerProviderStateMixin {
  // Datos precargados del Score Transaccional Base
  final int scoreTransaccionalBase = 450;

  // Estados de los criterios de evaluación de campo
  bool? _negocioVerificado; // null = sin seleccionar, true = sí, false = no
  String _antiguedadNegocio = 'Menos de 1 año';
  String _tipoTenencia = 'Alquilado sin contrato';
  double _ventasDiarias = 100.0;
  String _deudaInformal = 'No tiene';
  String _antecedentesCaracter = 'Sin penalidades';

  // Controladores para la propuesta del Asesor
  final TextEditingController _montoController = TextEditingController();
  int _plazoMeses = 6;

  // Listas de opciones según la guía del Scoring
  final List<String> _opcionesAntiguedad = ['Menos de 1 año', '1 a 3 años', 'Más de 3 años'];
  final List<String> _opcionesTenencia = ['Propio / Familiar', 'Alquilado con contrato', 'Alquilado sin contrato'];
  final List<String> _opcionesDeuda = ['No tiene', 'Sí, deuda menor', 'Sí, gota a gota / significativo'];
  final List<String> _opcionesCaracter = ['Sin penalidades', 'Alertas menores', 'VETO / Reportado'];

  @override
  void dispose() {
    _montoController.dispose();
    super.dispose();
  }

  // LÓGICA DE NEGOCIO: Cálculo del Score de Campo en tiempo real
  int _calcularScoreCampo() {
    if (_negocioVerificado != true || _antecedentesCaracter == 'VETO / Reportado') {
      return 0; // Descalificado automáticamente
    }

    int puntos = 0;

    // 1. Antigüedad
    if (_antiguedadNegocio == 'Más de 3 años') puntos += 150;
    if (_antiguedadNegocio == '1 a 3 años') puntos += 80;
    if (_antiguedadNegocio == 'Menos de 1 año') puntos += 20;

    // 2. Tenencia del local
    if (_tipoTenencia == 'Propio / Familiar') puntos += 100;
    if (_tipoTenencia == 'Alquilado con contrato') puntos += 60;
    if (_tipoTenencia == 'Alquilado sin contrato') puntos += 10;

    // 3. Ventas Diarias
    if (_ventasDiarias > 300) puntos += 150;
    else if (_ventasDiarias > 150) puntos += 100;
    else if (_ventasDiarias > 50) puntos += 50;
    else puntos += 10;

    // 4. Deuda Informal
    if (_deudaInformal == 'No tiene') puntos += 100;
    if (_deudaInformal == 'Sí, deuda menor') puntos -= 50;
    if (_deudaInformal == 'Sí, gota a gota / significativo') puntos -= 200;

    // 5. Carácter
    if (_antecedentesCaracter == 'Alertas menores') puntos -= 100;

    return puntos;
  }

  // LÓGICA DE NEGOCIO: Determinar segmento y propuesta sugerida
  Map<String, dynamic> _obtenerPropuestaSugerida(int scoreFinal) {
    if (_negocioVerificado == false || _antecedentesCaracter == 'VETO / Reportado') {
      return {'segmento': 'RECHAZADO', 'montoMax': 0.0, 'color': Colors.red};
    }
    if (_negocioVerificado == null) {
      return {'segmento': 'PENDIENTE VERIFICACIÓN', 'montoMax': 0.0, 'color': Colors.grey};
    }

    if (scoreFinal >= 750) {
      return {'segmento': 'PREMIER', 'montoMax': 5000.0, 'color': const Color(0xFF2E7D32)};
    } else if (scoreFinal >= 550) {
      return {'segmento': 'ESTÁNDAR', 'montoMax': 2500.0, 'color': Colors.orange[800]};
    } else if (scoreFinal >= 350) {
      return {'segmento': 'BÁSICO', 'montoMax': 1000.0, 'color': Colors.blue[800]};
    } else {
      return {'segmento': 'NO APTO POR SCORE', 'montoMax': 0.0, 'color': Colors.red};
    }
  }

  @override
  Widget build(BuildContext context) {
    final int scoreCampo = _calcularScoreCampo();
    final int scoreFinal = scoreTransaccionalBase + scoreCampo;
    final Map<String, dynamic> propuesta = _obtenerPropuestaSugerida(scoreFinal);
    final bool estaDescalificado = propuesta['segmento'] == 'RECHAZADO';

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Ficha Scoring de Campo", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF8B2BB3),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // PANEL SUPERIOR: SEGUIMIENTO DE SCORE EN TIEMPO REAL
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFF8B2BB3),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildScoreHeaderItem("Transaccional", "$scoreTransaccionalBase"),
                const Text("+", style: TextStyle(color: Colors.white60, fontSize: 24)),
                _buildScoreHeaderItem(
                  "Evaluación Campo", 
                  "${scoreCampo >= 0 ? '+' : ''}$scoreCampo",
                  color: scoreCampo < 0 ? Colors.orange : Colors.greenAccent
                ),
                const Text("=", style: TextStyle(color: Colors.white60, fontSize: 24)),
                _buildScoreHeaderItem("SCORE FINAL", "$scoreFinal", isBold: true),
              ],
            ),
          ),

          // CUERPO RELLENABLE
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // CRITERIO CRÍTICO: VERIFICACIÓN FÍSICA
                _buildSeccionTitulo("F1: Verificación de Local / Negocio"),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "¿El negocio existe y fue verificado in situ?",
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.check_circle_outline),
                                label: const Text("SÍ, VERIFICADO"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _negocioVerificado == true ? Colors.green : Colors.grey[200],
                                  foregroundColor: _negocioVerificado == true ? Colors.white : Colors.black87,
                                  elevation: 0,
                                ),
                                onPressed: () => setState(() => _negocioVerificado = true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.cancel_outlined),
                                label: const Text("NO EXISTE / VETO"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _negocioVerificado == false ? Colors.red : Colors.grey[200],
                                  foregroundColor: _negocioVerificado == false ? Colors.white : Colors.black87,
                                  elevation: 0,
                                ),
                                onPressed: () => setState(() {
                                  _negocioVerificado = false;
                                }),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // SI ESTÁ DESCALIFICADO EN LÍNEA
                if (estaDescalificado) ...[
                  const SizedBox(height: 20),
                  Card(
                    color: Colors.red[50],
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(color: Colors.red, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.g_mobiledata, size: 0), // Dummy para espaciado interno rápido
                          Icon(Icons.report_problem, color: Colors.red[900], size: 40),
                          const SizedBox(height: 8),
                          Text(
                            "SOLICITUD RECHAZADA",
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red[900], fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _antecedentesCaracter == 'VETO / Reportado' 
                              ? "Criterio de riesgo crítico: El cliente cuenta con reporte negativo severo o sospecha de fraude."
                              : "Criterio de Verificación: Al no comprobarse la existencia física del negocio, no califica al scoring corporativo.",
                            style: TextStyle(color: Colors.red[800], fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // FORMULARIO DINÁMICO (SÓLO SI PASA FILTRO DE EXISTENCIA)
                if (_negocioVerificado == true && !estaDescalificado) ...[
                  const SizedBox(height: 12),
                  
                  // DROPDOWNS DE REGLAS DE NEGOCIO
                  _buildDropdownCard("Antigüedad de la Actividad Comercial", _antiguedadNegocio, _opcionesAntiguedad, (val) {
                    setState(() => _antiguedadNegocio = val!);
                  }),
                  
                  _buildDropdownCard("Situación / Tenencia del Local", _tipoTenencia, _opcionesTenencia, (val) {
                    setState(() => _tipoTenencia = val!);
                  }),

                  _buildSeccionTitulo("F2: Capacidad de Pago Estimada"),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(side: BorderSide(color: Colors.grey[300]!), borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Ventas Diarias Promedio:", style: TextStyle(fontWeight: FontWeight.w500)),
                              Text("S/ ${_ventasDiarias.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B2BB3))),
                            ],
                          ),
                          Slider(
                            value: _ventasDiarias,
                            min: 10.0,
                            max: 500.0,
                            divisions: 49,
                            activeColor: const Color(0xFF8B2BB3),
                            inactiveColor: Colors.purple[100],
                            onChanged: (double value) {
                              setState(() => _ventasDiarias = value);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  _buildSeccionTitulo("F3 & F5: Nivel de Riesgo y Carácter"),
                  _buildDropdownCard("Deudas en Sector Informal", _deudaInformal, _opcionesDeuda, (val) {
                    setState(() => _deudaInformal = val!);
                  }),

                  _buildDropdownCard("Comportamiento / Antecedentes Morales", _antecedentesCaracter, _opcionesCaracter, (val) {
                    setState(() => _antecedentesCaracter = val!);
                  }),

                  // CARD DE RESULTADO Y PROPUESTA AUTOMÁTICA
                  const SizedBox(height: 16),
                  Card(
                    color: (propuesta['color'] as Color).withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: propuesta['color'] as Color, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("SEGMENTO EVALUADO:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: propuesta['color'] as Color,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  propuesta['segmento'],
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Monto Máximo Sugerido:"),
                              Text("S/ ${propuesta['montoMax']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // PROPUESTA DEL ASESOR
                  _buildSeccionTitulo("Propuesta Final del Crédito"),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _montoController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Monto Solicitado (S/)',
                            prefixText: 'S/ ',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: DropdownButtonFormField<int>(
                          value: _plazoMeses,
                          decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Plazo'),
                          items: const [
                            DropdownMenuItem(value: 3, child: Text("3 meses")),
                            DropdownMenuItem(value: 6, child: Text("6 meses")),
                            DropdownMenuItem(value: 12, child: Text("12 meses")),
                          ],
                          onChanged: (val) => setState(() => _plazoMeses = val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ]
              ],
            ),
          ),

          // BOTÓN DE ACCIÓN FINAL
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: estaDescalificado || _negocioVerificado == null 
                      ? Colors.grey 
                      : const Color(0xFFFF9800), // Naranja Alfin para destacar acción
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: estaDescalificado || _negocioVerificado == null 
                    ? null 
                    : () {
                        // Aquí va tu lógica para guardar en LocalStorage o subir a Supabase/API
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Scoring aprobado y enviado al Comité de Riesgos"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                child: const Text(
                  "REGISTRAR EVALUACIÓN",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGETS AUXILIARES DE ESTILIZADO
  Widget _buildSeccionTitulo(String titulo) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
      child: Text(
        titulo,
        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B2BB3), fontSize: 14),
      ),
    );
  }

  Widget _buildScoreHeaderItem(String label, String value, {Color color = Colors.white, bool isBold = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: isBold ? 20 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownCard(String titulo, String currentValue, List<String> opciones, ValueChanged<String?> onChanged) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(side: BorderSide(color: Colors.grey[300]!), borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: DropdownButtonHideUnderline(
          child: DropdownButtonFormField<String>(
            value: currentValue,
            decoration: InputDecoration(labelText: titulo, border: InputBorder.none),
            isExpanded: true,
            items: opciones.map((String opt) {
              return DropdownMenuItem<String>(value: opt, child: Text(opt, style: const TextStyle(fontSize: 14)));
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}