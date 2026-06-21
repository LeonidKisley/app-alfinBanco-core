import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:alfinbancoapp/features/dashboard/dashboardscreen.dart'; 

// Paleta de colores institucional centralizada
class AlfinColors {
  static const Color purpura = Color(0xFF8B2BB3);
  static const Color naranja = Color(0xFFFF4E00);
  static const Color naranjaFuerte = Color.fromARGB(255, 245, 75, 2);
  static const Color fondo = Color(0xFFF4F6F9);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dniController = TextEditingController();
  final _passwordController = TextEditingController();
  final supabase = Supabase.instance.client;
  
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _recordarUsuario = false;

  void _iniciarSesion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final dniIngresado = _dniController.text.trim();
      final passwordIngresada = _passwordController.text.trim();

      // 1. CONSULTA DIRECTA A LA TABLA 'perfiles_clientes' VALIDANDO DNI Y CONTRASEÑA
      final clienteEncontrado = await supabase
          .from('perfiles_clientes')
          .select()
          .eq('dni', dniIngresado)
          .eq('contraseña', passwordIngresada)
          .maybeSingle();

      // 2. VERIFICACIÓN DE CREDENCIALES EXITOSA
      if (clienteEncontrado != null) {
        final String nombreUsuario = clienteEncontrado['nombres'] ?? 'Cliente';
        final String apellidoUsuario = clienteEncontrado['apellidos'] ?? '';

        // ✨ SOLUCIÓN AQUÍ: Forzamos la inyección del 'dni' ingresado dentro del mapa que va al Dashboard
        Map<String, dynamic> perfilMapeado = {
          ...clienteEncontrado,
          'dni': dniIngresado, // Garantiza que viaje el DNI real a las siguientes pantallas
          'nombres': '$nombreUsuario $apellidoUsuario'.trim(), 
        };

        if (!mounted) return;
        setState(() { _isLoading = false; });

        // 🎯 REQUERIMIENTO: Mensaje flotante personalizado que aparece y luego desaparece lentamente
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "¡Bienvenido, $nombreUsuario! 👋",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: AlfinColors.purpura,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            margin: const EdgeInsets.only(bottom: 24, left: 16, right: 16),
            duration: const Duration(milliseconds: 2500), // Desaparece automáticamente de forma fluida
            elevation: 3,
          ),
        );

        // 🎯 REQUERIMIENTO: Transición interactiva sutil y fluida al cambiar de pantalla (Fade & Scale)
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => DashboardScreen(
              clientePerfil: perfilMapeado, // Enviamos el perfil con el DNI incluido
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              // Efecto de escala suave (va desde el 96% al 100% de su tamaño)
              var scaleAnimation = Tween<double>(begin: 0.96, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
              );
              // Efecto de desvanecimiento gradual para que se sienta vivo
              var fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOut),
              );
              
              return FadeTransition(
                opacity: fadeAnimation,
                child: ScaleTransition(
                  scale: scaleAnimation,
                  child: child,
                ),
              );
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      } else {
        setState(() { _isLoading = false; });
        _mostrarAlerta('Error de acceso: El DNI o la contraseña son incorrectos.');
      }
    } catch (error) {
      setState(() { _isLoading = false; });
      _mostrarAlerta('Error interno del sistema: $error');
    }
  }

  void _mostrarAlerta(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.redAccent),
    );
  }

  @override
  void dispose() {
    _dniController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AlfinColors.fondo,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          top: false, 
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(),
                Transform.translate(
                  offset: const Offset(0, -30),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      children: [
                        _buildLoginForm(),
                        const SizedBox(height: 35),
                        _buildOpcionesCorporativas(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 65, bottom: 55),
      decoration: const BoxDecoration(
        color: AlfinColors.naranjaFuerte,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/alfinbancologo.png',
            height: 65,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Text(
                "alfin",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          const Text(
            "nuestro banco",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "INGRESO DE USUARIOS / CLIENTES",
              style: TextStyle(color: AlfinColors.purpura, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1),
            ),
            const SizedBox(height: 20),
            
            const Text(
              "Documento Nacional de Identidad (DNI)",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12),
            ),
            TextFormField(
              controller: _dniController,
              keyboardType: TextInputType.number, 
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: const InputDecoration(
                hintText: "Ingresa tus 8 dígitos numéricos",
                hintStyle: TextStyle(color: Colors.black38, fontSize: 15),
                prefixIcon: Icon(Icons.badge_outlined, color: Colors.black45),
                border: UnderlineInputBorder(),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black12)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AlfinColors.naranja, width: 2)),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Por favor, ingrese su número de DNI.";
                }
                if (value.trim().length != 8) {
                  return "El DNI debe tener obligatoriamente 8 dígitos.";
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            
            const Text(
              "Contraseña",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12),
            ),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: "Tu clave de acceso",
                hintStyle: const TextStyle(color: Colors.black38, fontSize: 15),
                prefixIcon: const Icon(Icons.lock_open_outlined, color: Colors.black45),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.black45),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                border: const UnderlineInputBorder(),
                enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black12)),
                focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AlfinColors.naranja, width: 2)),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Por favor, ingrese su contraseña.";
                }
                if (value.length < 4) {
                  return "La contraseña es demasiado corta.";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            
            Row(
              children: [
                Transform.scale(
                  scale: 0.85,
                  child: Switch(
                    value: _recordarUsuario,
                    activeColor: Colors.white,
                    activeTrackColor: Colors.orange,
                    inactiveTrackColor: Colors.grey[300],
                    onChanged: (value) => setState(() => _recordarUsuario = value),
                  ),
                ),
                Text(
                  "Recordar usuario", 
                  style: TextStyle(
                    color: Colors.black.withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _iniciarSesion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AlfinColors.purpura,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : const Text("CONTINUAR", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpcionesCorporativas() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildMenuInferior(Icons.vpn_key_outlined, "Token", () {}),
        _buildMenuInferior(Icons.location_on_outlined, "Sucursales", () {}),
        _buildMenuInferior(Icons.headset_mic_outlined, "Contacto", () {}),
      ],
    );
  }

  Widget _buildMenuInferior(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AlfinColors.purpura.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AlfinColors.purpura, size: 26),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(color: AlfinColors.purpura, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.3),
            ),
          ],
        ),
      ),
    );
  }
}