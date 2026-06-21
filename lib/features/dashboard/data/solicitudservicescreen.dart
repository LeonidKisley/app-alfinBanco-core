import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SolicitudPrestamoService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Estado estático en memoria intermedia: Almacena de manera volátil el identificador
  /// de la última solicitud procesada con éxito para orquestar la notificación local
  /// o banners reactivos al retornar a las vistas jerárquicamente superiores (Dashboard).
  static String? ultimoCodigoSolicitado;

  /// Obtiene el perfil transaccional de un cliente mediante su DNI.
  Future<Map<String, dynamic>?> obtenerPerfilCliente(String dni) async {
    try {
      final response = await _supabase
          .from('perfiles_clientes')
          .select()
          .eq('dni', dni.trim())
          .maybeSingle();
      return response;
    } catch (e) {
      debugPrint("Error al consultar perfil del cliente: $e");
      rethrow;
    }
  }

  /// Ejecuta una búsqueda predictiva indexada de asesores comerciales.
  /// Implementa un filtro difuso combinando operadores 'ilike' por tokens en base de datos
  /// junto a una validación estricta de ordenamiento y contención en memoria local (*fuzzy match*).
  Future<List<Map<String, dynamic>>> buscarAsesoresPorNombre(String query) async {
    try {
      if (query.isEmpty) return [];

      final List<String> palabras = query.trim().split(RegExp(r'\s+'));
      final String patronDeBusqueda = '%${palabras.join('%')}%';

      final response = await _supabase
          .from('asesores_negocio')
          .select('dni, nombres, apellidos')
          .or('nombres.ilike.$patronDeBusqueda,apellidos.ilike.$patronDeBusqueda');

      if (response == null) return [];

      // Conversión segura de datos dinámicos provenientes del backend de Supabase
      final List<Map<String, dynamic>> listaCompleta = (response as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      
      final sugerenciasFiltradas = listaCompleta.where((item) {
        final String nombreCompleto = "${item['nombres'] ?? ''} ${item['apellidos'] ?? ''}".toLowerCase();
        return palabras.every((palabra) => nombreCompleto.contains(palabra.toLowerCase()));
      }).take(5).toList();

      return sugerenciasFiltradas;
    } catch (e) {
      debugPrint("Error en búsqueda predictiva de asesores: $e");
      return [];
    }
  }

  /// Registra la solicitud de crédito de manera persistente en PostgreSQL.
  /// Retorna un indicador booleano determinista que define el éxito de la transacción.
  Future<bool> registrarSolicitudCompleta({
    required String id,
    required String clienteId,
    required double monto,
    required String frecuencia,
    required int cuotas,
    required String destino,
    required String situacionLaboral,
    required double ingreso,
    required String tipoVivienda,
    required String referencia,
    required String? asesorId,
    required String? garantia,
  }) async {
    try {
      await _supabase
          .from('solicitudes_prestamo')
          .insert({
        'id': id,
        'cliente_id': clienteId,
        'monto_solicitado': monto,
        'frecuencia_pago': frecuencia,
        'plazo_cuotas': cuotas,
        'destino_prestamo': destino,
        'situacion_laboral': situacionLaboral,
        'ingreso_mensual': ingreso,
        'tipo_vivienda': tipoVivienda,
        'referencia_domicilio': referencia,
        'asesor_asignado_id': asesorId,
        'estado': 'PENDIENTE',
        'garantia': garantia,
      });

      return true; 
    } catch (e) {
      debugPrint("Error de inserción en solicitudes_prestamo: $e");
      return false;
    }
  }
}