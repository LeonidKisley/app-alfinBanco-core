import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TokenScreen extends StatefulWidget {
  const TokenScreen({super.key});

  @override
  State<TokenScreen> createState() => _TokenScreenState();
}

// Usamos TickerProviderStateMixin para manejar la animación del Shimmer de forma segura
class _TokenScreenState extends State<TokenScreen> with TickerProviderStateMixin {
  // COLORES DE IDENTIDAD ALFIN BANCO
  static const Color naranjaAlfin = Color(0xFFF15A24);
  static const Color purpuraOscuro = Color(0xFF4A148C);
  static const Color fondoSeguridad = Color(0xFF140526);

  // CONTROLADORES DE ANIMACIÓN
  AnimationController? _shimmerController;
  late Animation<double> _shimmerAnimation;

  // LOGICA DEL TOKEN DINÁMICO
  String _tokenCode = "358 294";
  int _secondsRemaining = 30;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();

    // 1. Inicialización de la Animación del Brillo (Shimmer)
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _shimmerAnimation = Tween<double>(begin: -1.2, end: 2.2).animate(
      CurvedAnimation(parent: _shimmerController!, curve: Curves.easeInOutSine),
    );

    _shimmerController?.repeat();

    // 2. Inicialización del Contador del Token (30 segundos)
    _startTokenSimulation();
  }

  void _startTokenSimulation() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 1) {
          _secondsRemaining--;
        } else {
          _secondsRemaining = 30;
          // Simula la generación aleatoria de un nuevo token de 6 dígitos
          final randomValue = (100000 + (899999 * (DateTime.now().millisecond / 1000))).toInt();
          final rawStr = randomValue.toString();
          _tokenCode = "${rawStr.substring(0, 3)} ${rawStr.substring(3, 6)}";
          
          // Hacemos una pequeña vibración sutil en el dispositivo al cambiar de código (opcional)
          HapticFeedback.lightImpact();
        }
      });
    });
  }

  @override
  void dispose() {
    // Apagamos controladores y timers para evitar fugas de memoria o cierres inesperados
    _shimmerController?.stop();
    _shimmerController?.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoSeguridad,
      appBar: AppBar(
        title: const Text(
          "Token Digital",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // --- 1. ICONO DE TOKEN BANCARIO CON EFECTO DE ONDAS ---
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: naranjaAlfin.withOpacity(0.05),
                      border: Border.all(color: naranjaAlfin.withOpacity(0.15), width: 1),
                    ),
                  ),
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: naranjaAlfin.withOpacity(0.08),
                      border: Border.all(color: naranjaAlfin.withOpacity(0.25), width: 1.5),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: const BoxDecoration(
                      color: Color(0xFF250B40),
                      shape: BoxShape.circle,
                    ),
                    // Combinación de escudo + llave/reloj (Metáfora perfecta de token bancario)
                    child: const Icon(
                      Icons.gpp_good_outlined, 
                      size: 50, 
                      color: naranjaAlfin
                    ),
                  ),
                  // Pequeño indicador parpadeante en la esquina del icono
                  Positioned(
                    right: 18,
                    top: 18,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.greenAccent, blurRadius: 6, spreadRadius: 1)
                        ]
                      ),
                    ),
                  )
                ],
              ),
              
              const SizedBox(height: 35),
              
              // --- 2. TEXTOS INFORMATIVOS ---
              const Text(
                "Código de Seguridad",
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  "Este código cambia automáticamente y sirve para autorizar todas tus operaciones sin salir de casa.",
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13, height: 1.4),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 45),

              // --- 3. CONTENEDOR DEL TOKEN CON ANIMACIÓN SHIMMER ---
              AnimatedBuilder(
                animation: _shimmerAnimation,
                builder: (context, child) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 26),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                      boxShadow: [
                        BoxShadow(
                          color: purpuraOscuro.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8)
                        )
                      ]
                    ),
                    child: Column(
                      children: [
                        // CÓDIGO NUMÉRICO AFECTADO POR EL GRADIENTE ANIMADO
                        ShaderMask(
                          shaderCallback: (bounds) {
                            return LinearGradient(
                              colors: const [
                                Colors.white,
                                Colors.white,
                                naranjaAlfin, // El haz de luz toma color corporativo
                                Colors.white,
                                Colors.white,
                              ],
                              stops: [
                                0.0,
                                (_shimmerAnimation.value - 0.2).clamp(0.0, 1.0),
                                _shimmerAnimation.value.clamp(0.0, 1.0),
                                (_shimmerAnimation.value + 0.2).clamp(0.0, 1.0),
                                1.0,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds);
                          },
                          child: Text(
                            _tokenCode,
                            style: const TextStyle(
                              fontSize: 46,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 6,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),

                        // --- 4. RELOJ CIRCULAR DE EXPIRACIÓN ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    value: _secondsRemaining / 30, // Se vacía progresivamente
                                    strokeWidth: 3,
                                    valueColor: AnimatedValueColor(
                                      // Cambia a rojo si quedan menos de 5 segundos
                                      _secondsRemaining <= 5 ? Colors.redAccent : naranjaAlfin
                                    ),
                                    backgroundColor: Colors.white.withOpacity(0.08),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Text(
                              "Vence en $_secondsRemaining segundos",
                              style: TextStyle(
                                color: _secondsRemaining <= 5 ? Colors.redAccent : Colors.white38,
                                fontSize: 12,
                                fontWeight: FontWeight.bold
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),

              // --- 5. BOTÓN DE ACCIÓN COPIAR ---
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.white.withOpacity(0.12))
                  ),
                ),
                onPressed: () {
                  // Limpia el espacio en blanco y copia los 6 dígitos planos
                  Clipboard.setData(ClipboardData(text: _tokenCode.replaceAll(' ', '')));
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 10),
                          Text("Código copiado correctamente", style: TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      backgroundColor: purpuraOscuro,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      duration: const Duration(milliseconds: 1500),
                    ),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 18, color: naranjaAlfin),
                label: const Text(
                  "COPIAR CÓDIGO",
                  style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
              ),

              const Spacer(),

              // --- 6. PIE DE PÁGINA DE CONFIANZA ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, color: Colors.white.withOpacity(0.2), size: 14),
                  const SizedBox(width: 6),
                  Text(
                    "Operación 100% segura certificada por Alfin Banco",
                    style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 11, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

// Clase auxiliar para animar el color del CircularProgressIndicator suavemente
class AnimatedValueColor extends AlwaysStoppedAnimation<Color> {
  const AnimatedValueColor(super.value);
}