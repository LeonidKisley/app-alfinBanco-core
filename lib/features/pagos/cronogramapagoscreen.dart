import 'package:flutter/material.dart';
import 'dart:math';
import 'package:intl/intl.dart';

class CronogramaPagoScreen extends StatelessWidget {
  final String solicitudId;
  final double monto;
  final int plazo;
  final double tea; // Tasa Efectiva Anual en porcentaje (ej: 45.0)
  final String frecuencia; // Sincronizado con HistorialCreditosScreen

  const CronogramaPagoScreen({
    super.key,
    required this.solicitudId,
    required this.monto,
    required this.plazo,
    required this.tea,
    required this.frecuencia,
  });

  // Función matemática del Sistema Francés parametrizada por frecuencia de tiempo
  List<Map<String, dynamic>> _calcularCronograma() {
    if (monto <= 0 || plazo <= 0 || tea <= 0) return [];

    List<Map<String, dynamic>> listaCuotas = [];
    final double teaDecimal = tea / 100;
    
    // 1. Determinar el tipo de frecuencia, tasa periódica y saltos de fecha
    final String freqClean = frecuencia.toLowerCase().trim();
    double tasaPeriodica;
    
    if (freqClean.contains('semanal') || freqClean.contains('semana')) {
      tasaPeriodica = pow((1 + teaDecimal), (7 / 360)) - 1;
    } else if (freqClean.contains('quincenal') || freqClean.contains('quincena')) {
      tasaPeriodica = pow((1 + teaDecimal), (15 / 360)) - 1;
    } else {
      tasaPeriodica = pow((1 + teaDecimal), (1 / 12)) - 1;
    }

    // 2. Cálculo de la cuota constante bajo el Sistema Francés
    final double cuotaFija = (monto * tasaPeriodica) / (1 - pow((1 + tasaPeriodica), -plazo));

    double saldoCapital = monto;
    DateTime fechaBase = DateTime.now();

    for (int i = 1; i <= plazo; i++) {
      // 3. Avanzar fecha según la frecuencia estipulada
      if (freqClean.contains('semanal') || freqClean.contains('semana')) {
        fechaBase = fechaBase.add(const Duration(days: 7));
      } else if (freqClean.contains('quincenal') || freqClean.contains('quincena')) {
        fechaBase = fechaBase.add(const Duration(days: 15));
      } else {
        fechaBase = DateTime(fechaBase.year, fechaBase.month + 1, fechaBase.day);
      }

      final double interes = _redondear(saldoCapital * tasaPeriodica);
      double amortizacion = _redondear(cuotaFija - interes);
      
      saldoCapital = _redondear(saldoCapital - amortizacion);

      if (i == plazo || saldoCapital < 0) {
        amortizacion = _redondear(saldoCapital + amortizacion);
        saldoCapital = 0.0;
      }

      listaCuotas.add({
        'numCuota': i,
        'fechaVencimiento': DateFormat('dd/MM/yyyy').format(fechaBase),
        'cuota': interes + amortizacion,
        'interes': interes,
        'amortizacion': amortizacion,
        'saldo': saldoCapital
      });
    }

    return listaCuotas;
  }

  double _redondear(double valor) {
    return (valor * 100).round() / 100;
  }

  // Helpers metodológicos para renderizar las etiquetas del desglose visual de Alfin
  String _obtenerTextoEtiquetaFrecuencia() {
    final String freqClean = frecuencia.toLowerCase().trim();
    if (freqClean.contains('semanal') || freqClean.contains('semana')) {
      return "CUOTA FIJA SEMANAL";
    } else if (freqClean.contains('quincenal') || freqClean.contains('quincena')) {
      return "CUOTA FIJA QUINCENAL";
    } else {
      return "CUOTA FIJA MENSUAL";
    }
  }

  String _obtenerTextoPlazoDesglose() {
    final String freqClean = frecuencia.toLowerCase().trim();
    if (freqClean.contains('semanal') || freqClean.contains('semana')) {
      return "$plazo ${plazo == 1 ? 'semana' : 'semanas'}";
    } else if (freqClean.contains('quincenal') || freqClean.contains('quincena')) {
      return "$plazo ${plazo == 1 ? 'quincena' : 'quincenas'}";
    } else {
      return "$plazo ${plazo == 1 ? 'mes' : 'meses'}";
    }
  }

  String _obtenerTextoInteresDesglose() {
    final String freqClean = frecuencia.toLowerCase().trim();
    if (freqClean.contains('semanal') || freqClean.contains('semana')) {
      return "Interés de la Semana:";
    } else if (freqClean.contains('quincenal') || freqClean.contains('quincena')) {
      return "Interés de la Quincena:";
    } else {
      return "Interés del Mes:";
    }
  }

  @override
  Widget build(BuildContext context) {
    final NumberFormat formatoMoneda = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final List<Map<String, dynamic>> cronograma = _calcularCronograma();
    
    final double totalAPagar = cronograma.fold(0.0, (sum, item) => sum + (item['cuota'] as double));
    final double cuotaCalculada = cronograma.isNotEmpty ? (cronograma.first['cuota'] as double) : 0.0;

    // Paleta de Colores Corporativos de Alfin Banco
    const Color naranjaAlfin = Color(0xFFFF6600);
    const Color naranjaFuerteAlfin = Color(0xFFFF3C00); 
    const Color purpuraAlfin = Color(0xFF9D00FF);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Cronograma de Pagos', 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Header Unificado con el degradado idéntico a HistorialCreditosScreen
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [naranjaAlfin, naranjaFuerteAlfin],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(26),
                bottomRight: Radius.circular(26),
              ),
            ),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + kToolbarHeight + 10, 
              left: 20.0, 
              right: 20.0, 
              bottom: 26.0
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Solicitud de Crédito: #$solicitudId', 
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.w500)
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _obtenerTextoEtiquetaFrecuencia(), 
                          style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatoMoneda.format(cuotaCalculada), 
                          style: const TextStyle(
                            color: Colors.white, 
                            fontSize: 26, 
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2), 
                        borderRadius: BorderRadius.circular(8)
                      ),
                      child: Text(
                        'TEA: ${tea.toStringAsFixed(1)}%', 
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 18),
                Divider(color: Colors.white.withOpacity(0.2), height: 1),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Préstamo: ${formatoMoneda.format(monto)}', 
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)
                    ),
                    Text(
                      'Total a pagar: ${formatoMoneda.format(totalAPagar)}', 
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)
                    ),
                  ],
                )
              ],
            ),
          ),

          // Sección intermedia descriptiva dinámica
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Desglose de Cuotas (${_obtenerTextoPlazoDesglose()})', 
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[800])
                ),
                Text(
                  'Moneda: Soles (S/.)', 
                  style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)
                ),
              ],
            ),
          ),

          // Listado Desplegable de cuotas financieras
          Expanded(
            child: cronograma.isEmpty
                ? const Center(child: Text('No se pudo generar el cronograma. Verifique los datos.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: cronograma.length,
                    itemBuilder: (context, index) {
                      final item = cronograma[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0.5,
                        color: Colors.white,
                        child: ExpansionTile(
                          shape: const Border(), 
                          collapsedShape: const Border(),
                          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: CircleAvatar(
                            backgroundColor: purpuraAlfin.withOpacity(0.1),
                            child: Text(
                              '${item['numCuota']}', 
                              style: const TextStyle(color: purpuraAlfin, fontWeight: FontWeight.bold)
                            ),
                          ),
                          title: Text(
                            formatoMoneda.format(item['cuota']),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
                          ),
                          subtitle: Text(
                            'Vence el ${item['fechaVencimiento']}', 
                            style: TextStyle(fontSize: 12, color: Colors.grey[600])
                          ),
                          trailing: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
                              child: Column(
                                children: [
                                  const Divider(height: 1),
                                  const SizedBox(height: 12),
                                  // MEJORA: Filas con iconos descriptivos agregados
                                  _buildFilaDetalle(
                                    icon: Icons.account_balance_wallet_outlined,
                                    titulo: 'Amortización (Capital real):', 
                                    valor: formatoMoneda.format(item['amortizacion']), 
                                    colorResaltado: naranjaAlfin
                                  ),
                                  const SizedBox(height: 10),
                                  _buildFilaDetalle(
                                    icon: Icons.percent_rounded,
                                    titulo: _obtenerTextoInteresDesglose(), 
                                    valor: formatoMoneda.format(item['interes']), 
                                    colorResaltado: naranjaAlfin
                                  ),
                                  const SizedBox(height: 10),
                                  _buildFilaDetalle(
                                    icon: Icons.flag_outlined,
                                    titulo: 'Saldo Restante de Deuda:', 
                                    valor: formatoMoneda.format(item['saldo']), 
                                    resaltado: true,
                                    colorResaltado: purpuraAlfin
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
          ),
          
          // Pie legal referencial comercial
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(
              '* El presente cronograma es una simulación referencial calculada con amortización francesa adaptada al ciclo periódico de pago.',
              style: TextStyle(fontSize: 10, color: Colors.grey[500], fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // Método auxiliar optimizado con soporte para Iconos
  Widget _buildFilaDetalle({
    required IconData icon, 
    required String titulo, 
    required String valor, 
    bool resaltado = false, 
    Color colorResaltado = Colors.black87
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[500]),
            const SizedBox(width: 8),
            Text(titulo, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          ],
        ),
        Text(
          valor, 
          style: TextStyle(
            fontSize: 12, 
            fontWeight: resaltado ? FontWeight.bold : FontWeight.w500, 
            color: colorResaltado
          )
        ),
      ],
    );
  }
}