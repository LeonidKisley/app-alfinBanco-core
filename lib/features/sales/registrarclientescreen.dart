import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegistrarUsuarioScreen extends StatefulWidget {
  const RegistrarUsuarioScreen({super.key});

  @override
  State<RegistrarUsuarioScreen> createState() => _RegistrarUsuarioScreenState();
}

class _RegistrarUsuarioScreenState extends State<RegistrarUsuarioScreen> {
  final _dniController = TextEditingController();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _passController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _dniController.dispose();
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _crearCuentaUsuario() async {
    if (_dniController.text.length != 8 || _telefonoController.text.length != 9) {
      _notificar("DNI (8) o Teléfono (9) inválidos", true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // AQUÍ ESTÁ EL CAMBIO: No hay rastro de 'clientes'
      await Supabase.instance.client.from('usuarios').insert({
        'dni': _dniController.text.trim(),
        'nombre': _nombreController.text.trim(),
        'apellido': _apellidoController.text.trim(),
        'email': _emailController.text.trim(),
        'telefono': _telefonoController.text.trim(),
        'password': _passController.text.trim(),
      });

      if (!mounted) return;
      _notificar("¡Asesor registrado!", false);
      Navigator.pop(context);

    } on PostgrestException catch (e) {
      debugPrint("ERROR SUPABASE: ${e.message}");
      _notificar("Error: ${e.message}", true);
    } catch (e) {
      _notificar("Error inesperado", true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _notificar(String msg, bool esError) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: esError ? Colors.redAccent : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro de Asesor")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _dniController, decoration: const InputDecoration(labelText: "DNI"), keyboardType: TextInputType.number),
            TextField(controller: _nombreController, decoration: const InputDecoration(labelText: "Nombres")),
            TextField(controller: _apellidoController, decoration: const InputDecoration(labelText: "Apellidos")),
            TextField(controller: _telefonoController, decoration: const InputDecoration(labelText: "Teléfono"), keyboardType: TextInputType.phone),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Correo")),
            TextField(controller: _passController, decoration: const InputDecoration(labelText: "Clave"), obscureText: true),
            const SizedBox(height: 30),
            _isLoading 
              ? const CircularProgressIndicator() 
              : ElevatedButton(onPressed: _crearCuentaUsuario, child: const Text("REGISTRAR")),
          ],
        ),
      ),
    );
  }
}