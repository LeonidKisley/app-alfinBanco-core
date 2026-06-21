import 'package:flutter/material.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icono de éxito animado (puedes usar un Icon simple por ahora)
            const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 120,
            ),
            const SizedBox(height: 30),
            const Text(
              "¡Solicitud Enviada!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            const Text(
              "La información del prospecto ha sido enviada correctamente a nuestra central de riesgos.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 40),
            
            // Botón para volver al inicio
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B2BB3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
                onPressed: () {
                  // Esto limpia todas las pantallas anteriores y vuelve al Dashboard
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text("VOLVER AL INICIO", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}