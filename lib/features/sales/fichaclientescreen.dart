import 'package:flutter/material.dart';

class FichaClienteScreen extends StatelessWidget {
  final String nombreCliente;
  
  const FichaClienteScreen({super.key, required this.nombreCliente});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ficha: $nombreCliente"),
        backgroundColor: const Color(0xFF8B2BB3), // Púrpura Alfin
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Datos Generales", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.badge),
              title: const Text("DNI: 4XXXX890"),
              subtitle: Text("Cliente: $nombreCliente"),
            ),
            const SizedBox(height: 20),
            
            const Text("Historial Crediticio (Buró)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            _buildHistorial("Banco BCP", "S/ 1,200", "Puntual", Colors.green),
            _buildHistorial("Tiendas Ripley", "S/ 500", "Atraso 2 días", Colors.orange),
            
            const SizedBox(height: 30),
            const Text("Productos en Alfin", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Card(
              child: ListTile(
                title: Text("Préstamo Personal Activo"),
                subtitle: Text("Saldo pendiente: S/ 2,400"),
                trailing: Icon(Icons.check_circle, color: Colors.green),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorial(String banco, String deuda, String estado, Color color) {
    return ListTile(
      title: Text(banco),
      subtitle: Text("Deuda actual: $deuda"),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
        child: Text(estado, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ),
    );
  }
}