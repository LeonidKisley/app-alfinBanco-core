import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificacionesProvider {
  // Aquí se guarda todo el historial local en memoria RAM
  static final List<Map<String, String>> listaGlobal = [];
  static int contadorNoLeidas = 0;

  // Carga inicial desde el disco (debe llamarse al arrancar la app o en el initState)
  static Future<void> cargarDesdeDisco() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? rawJson = prefs.getString('key_persistencia_notif');
      if (rawJson != null) {
        final List<dynamic> decoded = jsonDecode(rawJson);
        listaGlobal.clear();
        for (var item in decoded) {
          listaGlobal.add(Map<String, String>.from(item));
        }
      }
    } catch (e) {
      debugPrint("Error cargando notificaciones: $e");
    }
  }

  // Guarda el estado actual de la listaGlobal en el disco físico
  static Future<void> guardarEnDisco() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String encoded = jsonEncode(listaGlobal);
      await prefs.setString('key_persistencia_notif', encoded);
    } catch (e) {
      debugPrint("Error guardando notificaciones: $e");
    }
  }

  // Método para agregar la notificación por primera vez
  static void agregarNotificacion({required String id}) {
    final ahora = DateTime.now();
    final horaMinuto = "${ahora.hour}:${ahora.minute.toString().padLeft(2, '0')}";

    listaGlobal.insert(0, {
      'id_unico': '${id}_${ahora.millisecondsSinceEpoch}', // ID único necesario para el borrado seguro
      'titulo': 'Nueva Solicitud',
      'detalle': 'Tu solicitud ($id) ha sido enviada para evaluación.',
      'fecha': 'Hoy, $horaMinuto',
    });

    contadorNoLeidas++;
    guardarEnDisco(); // Auto-guardar
  }

  // Resuelve los errores de las líneas 212 y 246 del Dashboard
  static void agregarCambioEstado({
    required String id, 
    required String titulo, 
    required String detalle,
  }) {
    final ahora = DateTime.now();
    final horaMinuto = "${ahora.hour.toString().padLeft(2, '0')}:${ahora.minute.toString().padLeft(2, '0')}";

    listaGlobal.insert(0, {
      'id_unico': '${id}_${ahora.millisecondsSinceEpoch}', // ID único necesario para el borrado seguro
      'titulo': titulo,
      'detalle': detalle,
      'fecha': horaMinuto,
    });

    contadorNoLeidas++;
    guardarEnDisco(); // Auto-guardar
  }

  static void marcarComoLeidas() {
    contadorNoLeidas = 0;
  }
}

// Paleta corporativa de Banco Alfin
class AlfinColors {
  static const Color purpura = Color(0xFF8B2BB3);
  static const Color naranja = Color(0xFFFF4E00);
  static const Color fondoGris = Color(0xFFF4F6F9);
}

class NotificacionesScreen extends StatefulWidget {
  final List<Map<String, String>> notificaciones;

  const NotificacionesScreen({
    super.key, 
    required this.notificaciones,
  });

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen> {
  
  @override
  void initState() {
    super.initState();
    // Reiniciamos las no leídas al abrir la bandeja
    NotificacionesProvider.marcarComoLeidas();
  }

  void _eliminarElemento(int index) {
    setState(() {
      // Eliminamos de la fuente de verdad global
      NotificacionesProvider.listaGlobal.removeAt(index);
    });
    // Sincronizamos los cambios inmediatamente en el almacenamiento local
    NotificacionesProvider.guardarEnDisco();

    // Pequeño mensaje flotante de confirmación
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notificación eliminada correctamente'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.black87,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Usamos directamente la lista global para reflejar los cambios tras eliminar en tiempo real
    final listaActual = NotificacionesProvider.listaGlobal;

    return Scaffold(
      backgroundColor: AlfinColors.fondoGris,
      appBar: AppBar(
        backgroundColor: AlfinColors.naranja,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Mis Notificaciones", 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: listaActual.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_off_rounded, color: Colors.grey, size: 48),
                    SizedBox(height: 12),
                    Text(
                      "No tienes nuevas notificaciones.", 
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              itemCount: listaActual.length,
              itemBuilder: (context, index) {
                final notif = listaActual[index];
                // Generamos una key única por elemento basada en sus propiedades internas
                final itemKey = notif['id_unico'] ?? '$index-${notif['fecha']}';

                return Dismissible(
                  key: Key(itemKey),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.shade400,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.centerRight,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          "Eliminar",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.delete_sweep_rounded, color: Colors.white),
                      ],
                    ),
                  ),
                  onDismissed: (direction) => _eliminarElemento(index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey[200]!),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.01),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFFFEBE6), 
                        child: Icon(Icons.notifications_active, color: AlfinColors.naranja, size: 20),
                      ),
                      title: Text(
                        notif['titulo'] ?? 'Aviso', 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0, right: 8.0),
                        child: Text(
                          notif['detalle'] ?? '', 
                          style: const TextStyle(fontSize: 12.5, color: Colors.black54),
                        ),
                      ),
                      // Bloque derecho: Muestra la fecha arriba e ícono para borrar abajo
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            notif['fecha'] ?? '', 
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () => _eliminarElemento(index),
                            borderRadius: BorderRadius.circular(12),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}