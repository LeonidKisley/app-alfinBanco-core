import 'package:flutter/material.dart';

class AlfinColors {
  static const Color purpura = Color(0xFF8B2BB3);
  static const Color naranja = Color(0xFFFF6A00);
  static const Color naranjaFuerte = Color(0xFFE63900); 
  static const Color fondoGris = Color(0xFFF4F6F9);
}

class MisTarjetasScreen extends StatefulWidget {
  const MisTarjetasScreen({super.key});

  @override
  State<MisTarjetasScreen> createState() => _MisTarjetasScreenState();
}

class _MisTarjetasScreenState extends State<MisTarjetasScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.88);
  int _tarjetaSeleccionadaIndex = 0;

  // Estados de configuración de las tarjetas
  bool _tarjetaPrendida = true;
  bool _comprasInternet = true;
  bool _comprasExtranjero = false;

  // Listado inmutable de tarjetas de prueba vinculadas al cliente Alfin
  final List<Map<String, dynamic>> _tarjetas = const [
    {
      'tipo': 'VISA CRÉDITO ORO',
      'numero': '•••• •••• •••• 4592',
      'vencimiento': '08/29',
      'titular': 'CLIENTE ALFIN CORE',
      'banco': 'Banco Alfin',
      'lineaDisponible': 'S/ 4,500.00',
      'lineaTotal': 'S/ 5,000.00',
      'colores': [AlfinColors.purpura, Color(0xFF4A148C)],
    },
    {
      'tipo': 'VISA DÉBITO PREMIUM',
      'numero': '•••• •••• •••• 8821',
      'vencimiento': '11/31',
      'titular': 'CLIENTE ALFIN CORE',
      'banco': 'Banco Alfin',
      'lineaDisponible': 'S/ 1,250.00',
      'lineaTotal': 'Saldo en Cuenta',
      'colores': [AlfinColors.naranja, AlfinColors.naranjaFuerte],
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double paddingTop = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AlfinColors.fondoGris,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera estilizada con gradiente corporativo
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AlfinColors.naranja, AlfinColors.naranjaFuerte],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                padding: EdgeInsets.only(
                  top: paddingTop + 12,
                  left: 16,
                  right: 16,
                  bottom: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          "Mis Tarjetas",
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                        ),
                        const Spacer(),
                        const Icon(Icons.contactless_rounded, color: Colors.white, size: 24),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        "Desliza para gestionar tus plásticos activos:",
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Carrusel de Tarjetas
              SizedBox(
                height: 210,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _tarjetas.length,
                  onPageChanged: (index) {
                    setState(() {
                      _tarjetaSeleccionadaIndex = index;
                      _tarjetaPrendida = index == 0;
                    });
                  },
                  itemBuilder: (context, index) {
                    return _CreditCardItem(tarjeta: _tarjetas[index]);
                  },
                ),
              ),

              // Indicador de posición (Dots)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_tarjetas.length, (index) {
                  final bool isSelected = _tarjetaSeleccionadaIndex == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                    height: 7,
                    width: isSelected ? 18 : 7,
                    decoration: BoxDecoration(
                      color: isSelected ? AlfinColors.purpura : Colors.grey[400],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Panel de Información Financiera Dinámica
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFEEEEEE)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Monto o Línea Disponible", style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 4),
                              Text(
                                _tarjetas[_tarjetaSeleccionadaIndex]['lineaDisponible'],
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.black87),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text("Línea Total", style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 4),
                              Text(
                                _tarjetas[_tarjetaSeleccionadaIndex]['lineaTotal'],
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Configuración y Seguridad Switches
                    const Text("Configuración de seguridad", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 10),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFF5F5F5)),
                      ),
                      child: Column(
                        children: [
                          _buildConfigSwitch(
                            title: "Encender / Apagar Tarjeta",
                            subtitle: "Bloquea temporalmente transacciones",
                            value: _tarjetaPrendida,
                            icon: Icons.power_settings_new_rounded,
                            iconColor: Colors.redAccent,
                            onChanged: (val) => setState(() => _tarjetaPrendida = val),
                          ),
                          const Divider(height: 1, indent: 55),
                          _buildConfigSwitch(
                            title: "Compras por Internet",
                            subtitle: "Permite transacciones en tiendas online",
                            value: _comprasInternet,
                            icon: Icons.shopping_cart_outlined,
                            iconColor: Colors.blue,
                            onChanged: (val) => setState(() => _comprasInternet = val),
                          ),
                          const Divider(height: 1, indent: 55),
                          _buildConfigSwitch(
                            title: "Uso en el Extranjero",
                            subtitle: "Habilita compras fuera del país",
                            value: _comprasExtranjero,
                            icon: Icons.public_rounded,
                            iconColor: Colors.teal,
                            onChanged: (val) => setState(() => _comprasExtranjero = val),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Módulo de Gestiones Adicionales
                    const Text("Gestiones adicionales", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: _GestionButton(
                            label: "Ver CVV\nDinámico",
                            icon: Icons.pin_rounded,
                            onTap: () => _mostrarAlertaCore(context, "Generando CVV dinámico encriptado..."),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _GestionButton(
                            label: "Bloquear por\nPérdida",
                            icon: Icons.gpp_bad_rounded,
                            onTap: () => _mostrarAlertaCore(context, "Enviando orden de bloqueo definitivo al Core..."),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _GestionButton(
                            label: "Solicitar\nDuplicado",
                            icon: Icons.credit_card_off_rounded,
                            onTap: () => _mostrarAlertaCore(context, "Abriendo flujo de reemisión de tarjeta física..."),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfigSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required IconData icon,
    required Color iconColor,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: iconColor.withOpacity(0.08),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.black87)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
      trailing: Switch(
        value: value,
        activeColor: Colors.white,
        activeTrackColor: AlfinColors.purpura,
        onChanged: onChanged,
      ),
    );
  }

  void _mostrarAlertaCore(BuildContext context, String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AlfinColors.purpura,
        content: Text(mensaje),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// Widget optimizado e independiente para renderizar las tarjetas del carrusel
class _CreditCardItem extends StatelessWidget {
  final Map<String, dynamic> tarjeta;

  const _CreditCardItem({required this.tarjeta});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: tarjeta['colores'],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: tarjeta['colores'][0].withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tarjeta['tipo'],
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5),
              ),
              Text(
                tarjeta['banco'],
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
              ),
            ],
          ),
          Container(
            width: 35,
            height: 26,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)]),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          Text(
            tarjeta['numero'],
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2.5),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("TITULAR", style: TextStyle(color: Colors.white60, fontSize: 8, fontWeight: FontWeight.w600)),
                  Text(tarjeta['titular'], style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text("VENCE", style: TextStyle(color: Colors.white60, fontSize: 8, fontWeight: FontWeight.w600)),
                  Text(tarjeta['vencimiento'], style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}

// Widget de botón optimizado con InkWell táctil responsivo
class _GestionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _GestionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AlfinColors.naranja, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AlfinColors.purpura, size: 22),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AlfinColors.purpura,
                fontWeight: FontWeight.bold,
                fontSize: 10.5,
                height: 1.2,
                letterSpacing: -0.2,
              ),
            )
          ],
        ),
      ),
    );
  }
}