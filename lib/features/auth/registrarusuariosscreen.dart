import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegistrarUsuarioScreen extends StatefulWidget {
  const RegistrarUsuarioScreen({super.key});

  @override
  State<RegistrarUsuarioScreen> createState() => _RegistrarUsuarioScreenState();
}

class _RegistrarUsuarioScreenState extends State<RegistrarUsuarioScreen> {
  // 1. Controladores de texto
  final _dniController = TextEditingController();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();

  // 2. Variables para mostrar/ocultar contraseña
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _dniController.dispose();
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  // 3. Lógica para guardar en Supabase
  Future<void> _guardarUsuario() async {
    final dni = _dniController.text.trim();
    final nombre = _nombreController.text.trim();
    final apellido = _apellidoController.text.trim();
    final email = _emailController.text.trim();
    final telefono = _telefonoController.text.trim();
    final password = _passController.text.trim();
    final confirmPassword = _confirmPassController.text.trim();

    if (dni.length != 8) {
      _mostrarNotificacion("El DNI debe tener 8 dígitos", esError: true);
      return;
    }
    if (nombre.isEmpty || apellido.isEmpty) {
      _mostrarNotificacion("Nombre y Apellido son obligatorios", esError: true);
      return;
    }
    if (telefono.length != 9) {
      _mostrarNotificacion("El teléfono debe tener 9 dígitos", esError: true);
      return;
    }
    if (password.isEmpty || password.length < 6) {
      _mostrarNotificacion("La clave debe tener al menos 6 caracteres", esError: true);
      return;
    }
    if (password != confirmPassword) {
      _mostrarNotificacion("Las contraseñas no coinciden", esError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await Supabase.instance.client.from('usuarios').insert({
        'dni': dni,
        'nombre': nombre,
        'apellido': apellido,
        'email': email,
        'telefono': telefono,
        'password': password,
      }).select(); 

      if (!mounted) return;
      _mostrarNotificacion("¡Usuario registrado con éxito!", esError: false);
      
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) Navigator.pop(context);
      });

    } on PostgrestException catch (e) {
      _mostrarNotificacion("Error en base de datos: ${e.message}", esError: true);
    } catch (e) {
      _mostrarNotificacion("Error de conexión inesperado", esError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _mostrarNotificacion(String mensaje, {required bool esError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color purpuraAlfin = Color(0xFF8B2BB3);
    const Color naranjaAlfin = Color(0xFFF15A24);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Registrar Asesor", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: purpuraAlfin,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Crear Nueva Cuenta",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: purpuraAlfin),
            ),
            const SizedBox(height: 25),

            _buildInput(controller: _dniController, label: "DNI", icon: Icons.badge_outlined, tipoTeclado: TextInputType.number, limite: 8),
            _buildInput(controller: _nombreController, label: "Nombres", icon: Icons.person_outline, capitalizacion: TextCapitalization.words),
            _buildInput(controller: _apellidoController, label: "Apellidos", icon: Icons.person_outline, capitalizacion: TextCapitalization.words),
            _buildInput(controller: _telefonoController, label: "Teléfono", icon: Icons.phone_android, tipoTeclado: TextInputType.phone, limite: 9),
            _buildInput(controller: _emailController, label: "Correo Electrónico", icon: Icons.email_outlined, tipoTeclado: TextInputType.emailAddress),
            
            // CAMPO CONTRASEÑA CON OJO
            _buildInput(
              controller: _passController, 
              label: "Contraseña", 
              icon: Icons.lock_outline, 
              esPassword: true,
              mostrarClave: !_obscurePassword,
              onToggleVisibility: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),

            // CAMPO CONFIRMAR CON OJO
            _buildInput(
              controller: _confirmPassController, 
              label: "Confirmar Contraseña", 
              icon: Icons.lock_reset, 
              esPassword: true,
              mostrarClave: !_obscureConfirmPassword,
              onToggleVisibility: () {
                setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
              },
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _guardarUsuario,
                style: ElevatedButton.styleFrom(
                  backgroundColor: naranjaAlfin,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("REGISTRAR AHORA", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType tipoTeclado = TextInputType.text,
    TextCapitalization capitalizacion = TextCapitalization.none,
    int? limite,
    bool esPassword = false,
    bool mostrarClave = false,
    VoidCallback? onToggleVisibility,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: tipoTeclado,
        maxLength: limite,
        // Si es password, usamos la variable 'mostrarClave' para decidir si ocultar
        obscureText: esPassword ? !mostrarClave : false,
        textCapitalization: capitalizacion,
        decoration: InputDecoration(
          labelText: label,
          counterText: "", 
          prefixIcon: Icon(icon, color: const Color(0xFF8B2BB3)),
          // BOTÓN DEL OJO (Solo si es password)
          suffixIcon: esPassword 
            ? IconButton(
                icon: Icon(
                  mostrarClave ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey,
                ),
                onPressed: onToggleVisibility,
              )
            : null,
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFF15A24), width: 2),
          ),
        ),
      ),
    );
  }
}