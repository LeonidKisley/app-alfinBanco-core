import 'package:flutter/material.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> with SingleTickerProviderStateMixin {
  // CONTROLADORES Y ESTADO
  final _amountController = TextEditingController();
  String _selectedType = 'A cuenta propia';
  
  // VARIABLES PARA LA ANIMACIÓN DEL DESTELLO (SHIMMER)
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;

  // COLORES DE IDENTIDAD ALFIN BANCO
  static const Color naranjaAlfin = Color(0xFFF15A24);
  static const Color purpuraAlfin = Color(0xFF8B2BB3);
  static const Color purpuraOscuro = Color(0xFF4A148C);

  // LISTA DE CONTACTOS FRECUENTES
  final List<Map<String, String>> _contactosFrecuentes = [
    {'nombre': 'Juan P.', 'inicial': 'JP', 'cuenta': '...4512'},
    {'nombre': 'María L.', 'inicial': 'ML', 'cuenta': '...7891'},
    {'nombre': 'Carlos R.', 'inicial': 'CR', 'cuenta': '...3264'},
    {'nombre': 'Ana K.', 'inicial': 'AK', 'cuenta': '...9012'},
  ];

  @override
  void initState() {
    super.initState();
    
    // 1. Configuramos el controlador para el bucle continuo del destello (2.5 segundos por ciclo)
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // 2. Definimos la trayectoria matemática del movimiento de izquierda a derecha
    _shimmerAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOutSine),
    );

    // 3. Iniciamos la animación en bucle infinito de forma segura
    _shimmerController.repeat();
  }

  @override
  void dispose() {
    // Liberación de recursos para prevenir fugas de memoria (Memory Leaks)
    _amountController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // CABECERA UNIFICADA
      appBar: AppBar(
        title: const Text(
          "Transferencias y Pagos",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
        ),
        backgroundColor: purpuraOscuro,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              purpuraOscuro, // Fondo degradado premium usando tu constante
              Color(0xFFF5F5F5), // Transición suave hacia gris claro
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 20.0, bottom: 50.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // --- 1. SECCIÓN: CUENTA ORIGEN (CON EFECTO SHIMMER ANIMADO) ---
                const Text(
                  "Desde cuenta de origen",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 10),
                AnimatedBuilder(
                  animation: _shimmerAnimation,
                  builder: (context, child) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: const [
                            naranjaAlfin,
                            Color(0xFFE04E1B),
                            Colors.white30, // Línea de luz blanca semi-transparente
                            Color(0xFFE04E1B),
                            naranjaAlfin,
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
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: naranjaAlfin.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("AhorroMeta", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              Icon(Icons.account_balance_wallet_outlined, color: Colors.white70, size: 22),
                            ],
                          ),
                          Text("Cuenta Individual • N° 210-XXXX890", style: TextStyle(color: Colors.white70, fontSize: 12)),
                          SizedBox(height: 18),
                          Text("Saldo disponible", style: TextStyle(color: Colors.white70, fontSize: 11)),
                          Text("S/ 1,250.00", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 25),

                // --- 2. SECCIÓN: SELECTOR DE TIPO DE OPERACIÓN ---
                const Text(
                  "Tipo de operación",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _buildTabOption('A cuenta propia'),
                        const SizedBox(width: 4),
                        _buildTabOption('A terceros'),
                        const SizedBox(width: 4),
                        _buildTabOption('Pago de préstamo'),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // --- 3. SECCIÓN: DESTINATARIOS FRECUENTES ---
                const Text(
                  "Destinatarios frecuentes",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _contactosFrecuentes.length,
                    itemBuilder: (context, index) {
                      final contacto = _contactosFrecuentes[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3.0), // Controla el grosor del borde
                              decoration: const BoxDecoration(
                                color: purpuraOscuro, // Contorno morado oscuro
                                shape: BoxShape.circle,
                              ),
                              child: CircleAvatar(
                                radius: 24,
                                backgroundColor: const Color.fromARGB(255, 173, 129, 231).withOpacity(0.9), // Fondo lila claro
                                child: Text(
                                  contacto['inicial']!, // Iniciales dinámicas de la lista
                                  style: const TextStyle(
                                    color: purpuraOscuro,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(contacto['nombre']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 15),

                // --- 4. SECCIÓN: CAMPO COMPLEMENTARIO DINÁMICO ---
                if (_selectedType != 'A cuenta propia') ...[
                  const Text(
                    "Datos del destinatario",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _selectedType == 'A terceros' ? "Número de cuenta o CCI" : "Código de Préstamo",
                      prefixIcon: const Icon(Icons.tag, color: naranjaAlfin, size: 20),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: naranjaAlfin, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                ],

                // --- 5. SECCIÓN: MONTO UNIFICADO ---
                const Text(
                  "Monto a transferir",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  decoration: BoxDecoration(
                    color: purpuraOscuro,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: purpuraOscuro.withOpacity(0.25),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "¿Cuánto deseas enviar?",
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          const Text("S/", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 180,
                            child: TextField(
                              controller: _amountController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white),
                              cursorColor: naranjaAlfin,
                              decoration: const InputDecoration(
                                hintText: "0.00",
                                hintStyle: TextStyle(color: Colors.white24),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // --- 6. SECCIÓN: BANNER DE SEGURIDAD ---
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9), // Verde ultra claro de fondo para éxito/seguridad
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color.fromARGB(255, 43, 165, 6)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_outlined, color: Color.fromARGB(255, 8, 185, 32), size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Verifica bien los datos antes de transferir. Tu dinero está protegido con token digital activo.",
                          style: TextStyle(fontSize: 11, color: const Color.fromARGB(255, 60, 153, 7), fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // --- 7. SECCIÓN: BOTÓN PRINCIPAL DE ACCIÓN ---
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purpuraOscuro,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 5,
                      shadowColor: purpuraOscuro.withOpacity(0.4),
                    ),
                    onPressed: () => _confirmTransfer(),
                    child: const Text(
                      "CONFIRMAR OPERACIÓN", 
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5),
                    ),
                  ),
                ),
                
                const SizedBox(height: 40), // Espaciador de seguridad para evitar solapamientos con la barra del celular
              ],
            ),
          ),
        ),
      ),
    );
  }

  // WIDGET AUXILIAR: Selector de pestañas superiores (Tabs)
  Widget _buildTabOption(String typeName) {
    final bool isSelected = _selectedType == typeName;
    return InkWell(
      onTap: () => setState(() => _selectedType = typeName),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? naranjaAlfin : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected 
              ? [BoxShadow(color: naranjaAlfin.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))]
              : [],
        ),
        child: Text(
          typeName,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }

  // LOGICA: Confirmación y animación del Loading
  void _confirmTransfer() {
    if (_amountController.text.isEmpty || _amountController.text == "0") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor ingrese un monto válido"), backgroundColor: Colors.redAccent),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(naranjaAlfin),
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pop(context); // Cierra el diálogo de carga
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Operación realizada con éxito"), backgroundColor: Colors.green),
      );
      Navigator.pop(context); // Regresa a la pantalla anterior
    });
  }
}