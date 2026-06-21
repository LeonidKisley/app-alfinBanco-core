import 'package:flutter/material.dart';
import 'package:alfinbancoapp/features/sales/fichaclientescreen.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cartera Diaria Alfin"),
        backgroundColor: const Color(0xFF8B2BB3), // Púrpura Alfin
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Color(0xFF8B2BB3)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Clientes con renovaciones pendientes para hoy.",
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildPortfolioItem(
                  context: context,
                  name: "Juan Pérez",
                  detail: "Préstamo vence en 2 días",
                  offer: "Oferta: S/ 5,000",
                  color: Colors.orange,
                ),
                _buildPortfolioItem(
                  context: context,
                  name: "María Garcia",
                  detail: "Campaña de Invierno activa",
                  offer: "Oferta: S/ 12,000",
                  color: Colors.green,
                ),
                _buildPortfolioItem(
                  context: context,
                  name: "Ricardo Palma",
                  detail: "Cliente Top - Sin deuda",
                  offer: "Oferta: S/ 20,000",
                  color: Colors.blue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioItem({
    required BuildContext context,
    required String name,
    required String detail,
    required String offer,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(Icons.person, color: color),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(detail),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(offer, style: const TextStyle(color: Color(0xFF8B2BB3), fontWeight: FontWeight.bold)),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
        onTap: () {
          // Esto abre la ficha del cliente que pide el PDF
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FichaClienteScreen(nombreCliente: name),
            ),
          );
        },
      ),
    );
  }
}