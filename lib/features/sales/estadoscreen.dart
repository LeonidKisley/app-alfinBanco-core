import 'package:flutter/material.dart';

class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Estado de Solicitudes"),
        backgroundColor: const Color(0xFF8B2BB3),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatusItem(
            client: "Carlos Ruiz",
            date: "14/05/2026",
            status: "EN COMITÉ",
            color: Colors.blue,
            icon: Icons.groups_rounded,
          ),
          _buildStatusItem(
            client: "Lucía Méndez",
            date: "13/05/2026",
            status: "APROBADO",
            color: Colors.green,
            icon: Icons.check_circle_rounded,
          ),
          _buildStatusItem(
            client: "Roberto Torres",
            date: "12/05/2026",
            status: "ENVIADO",
            color: Colors.orange,
            icon: Icons.send_rounded,
          ),
          _buildStatusItem(
            client: "Ana Vizcarra",
            date: "10/05/2026",
            status: "DESEMBOLSADO",
            color: Colors.purple,
            icon: Icons.monetization_on_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem({
    required String client,
    required String date,
    required String status,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(client, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("Fecha: $date", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}