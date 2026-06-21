import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:supabase_flutter/supabase_flutter.dart'; 
import 'package:alfinbancoapp/features/dashboard/data/solicitudservicescreen.dart';
import 'package:alfinbancoapp/features/dashboard/data/detallecreditosscreen.dart';

class AlfinColors {
  static const Color purpura = Color(0xFF8B2BB3);
  static const Color naranja = Color(0xFFFF6A00);
  static const Color naranjaFuerte = Color(0xFFE63900); 
  static const Color fondoGris = Color(0xFFF4F6F9);
}

class SolicitungPrestamoScreen extends StatefulWidget {
  final String? dniLogueado;

  const SolicitungPrestamoScreen({
    super.key, 
    this.dniLogueado,
  });

  @override
  State<SolicitungPrestamoScreen> createState() => _SolicitungPrestamoScreenState();
}

class _SolicitungPrestamoScreenState extends State<SolicitungPrestamoScreen> {
  final _formKey = GlobalKey<FormState>();
  final SolicitudPrestamoService _prestamoService = SolicitudPrestamoService();

  static const Color naranjaAlfin = AlfinColors.naranja;

  // Variables de perfil dinámicas
  String? _dniCliente;
  String _nombresCliente = "Cargando...";
  String _apellidosCliente = "Cargando...";
  String _tipoNegocio = "Cargando...";
  String _ubicacionCliente = "Cargando ubicación...";
  bool _cargandoPerfil = true;

  // Atributos de la Solicitud de Crédito
  double _montoSolicitado = 3000.0; 
  String _frecuenciaPago = 'MENSUAL'; 
  int _plazoCuotas = 6; // Plazo ingresado en meses
  String _destinoPrestamo = 'CAPITAL_TRABAJO'; 
  String _situacionLaboral = 'INDEPENDIENTE'; 
  String _tipoVivienda = 'PROPIA';
  String _garantiaSeleccionada = 'A_SOLA_FIRMA';

  final TextEditingController _ingresoController = TextEditingController(text: "0.0"); 
  final TextEditingController _referenciaController = TextEditingController(); 
  
  bool _deseaAsignarAsesor = false;
  String? _asesorSeleccionadoId; 
  String _asesorNombreCompleto = ""; 

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _obtenerPerfilPorDniAutomatico();
    });
  }

  void _obtenerPerfilPorDniAutomatico() async {
    if (!mounted) return;
    setState(() => _cargandoPerfil = true);

    String? dniBusqueda = widget.dniLogueado?.trim();

    if (dniBusqueda == null || dniBusqueda.isEmpty) {
      try {
        final usuarioActual = Supabase.instance.client.auth.currentUser;
        if (usuarioActual != null) {
          final metadata = usuarioActual.userMetadata;
          if (metadata != null && metadata['dni'] != null) {
            dniBusqueda = metadata['dni'].toString().trim();
          } 

          if ((dniBusqueda == null || dniBusqueda.isEmpty) && usuarioActual.email != null) {
            final partesEmail = usuarioActual.email!.split('@');
            if (partesEmail.isNotEmpty) {
              final prefijo = partesEmail[0].trim();
              if (RegExp(r'^\d+$').hasMatch(prefijo)) {
                dniBusqueda = prefijo;
              }
            }
          }

          if (dniBusqueda == null || dniBusqueda.isEmpty) {
            final perfilPorId = await Supabase.instance.client
                .from('perfiles_clientes')
                .select('dni')
                .eq('user_id', usuarioActual.id) 
                .maybeSingle();
                
            if (perfilPorId != null && perfilPorId['dni'] != null) {
              dniBusqueda = perfilPorId['dni'].toString().trim();
            }
          }
        }
      } catch (e) {
        debugPrint("Error crítico al recuperar DNI de la sesión activa: $e");
      }
    }

    if (dniBusqueda == null || dniBusqueda.isEmpty) {
      if (!mounted) return;
      setState(() {
        _nombresCliente = "No identificado";
        _apellidosCliente = "Usuario Anónimo";
        _tipoNegocio = "Desconocido";
        _ubicacionCliente = "Sin Ubicación";
        _cargandoPerfil = false;
      });
      _mostrarSnack("Error: No se detectó un DNI activo en la sesión actual de la app.", Colors.redAccent);
      return;
    }

    try {
      final perfil = await _prestamoService.obtenerPerfilCliente(dniBusqueda);
      
      if (!mounted) return;

      if (perfil != null) {
        setState(() {
          _dniCliente = dniBusqueda;
          _nombresCliente = perfil['nombres']?.toString() ?? 'No registrado';
          _apellidosCliente = perfil['apellidos']?.toString() ?? 'No registrado';
          _tipoNegocio = perfil['tipo_negocio']?.toString() ?? 'No registrado';
          
          String distrito = perfil['distrito']?.toString() ?? '';
          String provincia = perfil['provincia']?.toString() ?? '';
          if (distrito.isNotEmpty || provincia.isNotEmpty) {
            _ubicacionCliente = "$distrito, $provincia".trim();
          } else {
            _ubicacionCliente = "No especificada";
          }
          
          _cargandoPerfil = false;
        });
      } else {
        setState(() {
          _dniCliente = dniBusqueda;
          _nombresCliente = "Cliente Nuevo";
          _apellidosCliente = "Sin Historial";
          _tipoNegocio = "No especificado";
          _ubicacionCliente = "No registrada";
          _cargandoPerfil = false;
        });
        _mostrarSnack("El DNI de la sesión ($dniBusqueda) no está registrado en perfiles_clientes.", Colors.orange);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _nombresCliente = "Error de Conexión";
        _apellidosCliente = "Reintente";
        _cargandoPerfil = false;
      });
      _mostrarSnack("Error de comunicación con la base de datos.", Colors.red);
    }
  }

  @override
  void dispose() {
    _ingresoController.dispose();
    _referenciaController.dispose();
    super.dispose();
  }

  void _mostrarSnack(String mensaje, Color fondo) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), 
        backgroundColor: fondo,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _irAVerDetalle() {
    if (_cargandoPerfil || _dniCliente == null) {
      _mostrarSnack("Por favor, espere a que carguen los datos de su cuenta.", Colors.orange);
      return;
    }

    if (_deseaAsignarAsesor && _asesorSeleccionadoId == null) {
      _mostrarSnack("Por favor, selecciona un asesor válido.", Colors.orange);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    double ingresoMapeado = double.tryParse(_ingresoController.text.trim()) ?? 0.0;
    
    double teaOficial = 55.0; 

    double diasDelPeriodo = 30.0;
    int numeroTotalCuotas = _plazoCuotas; 

    String frec = _frecuenciaPago.toUpperCase();
    if (frec == "SEMANAL") {
      diasDelPeriodo = 7.0;
      numeroTotalCuotas = _plazoCuotas * 4; 
    } else if (frec == "QUINCENAL") {
      diasDelPeriodo = 15.0;
      numeroTotalCuotas = _plazoCuotas * 2; 
    }

    double tasaPeriodoEfectiva = pow(1 + (teaOficial / 100), diasDelPeriodo / 360) - 1;

    double montoPorCuota = 0.0;
    if (tasaPeriodoEfectiva > 0) {
      montoPorCuota = (_montoSolicitado * tasaPeriodoEfectiva * pow(1 + tasaPeriodoEfectiva, numeroTotalCuotas)) / 
                      (pow(1 + tasaPeriodoEfectiva, numeroTotalCuotas) - 1);
    } else {
      montoPorCuota = _montoSolicitado / numeroTotalCuotas;
    }

    double montoTotalAPagar = montoPorCuota * numeroTotalCuotas;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleCreditosScreen(
          dniCliente: _dniCliente!,
          nombres: _nombresCliente,
          apellidos: _apellidosCliente,
          tipoNegocio: _tipoNegocio,
          ubicacion: _ubicacionCliente,
          montoSolicitado: _montoSolicitado,
          frecuenciaPago: _frecuenciaPago,
          plazoCuotas: _plazoCuotas,
          destinoPrestamo: _destinoPrestamo,
          situacionLaboral: _situacionLaboral,
          ingresoMensual: ingresoMapeado,
          tipoVivienda: _tipoVivienda,
          referenciaUbicacion: _referenciaController.text.trim(),
          asesorId: _deseaAsignarAsesor ? _asesorSeleccionadoId : null,
          asesorNombre: _deseaAsignarAsesor ? _asesorNombreCompleto : "Sin asesor asignado",
          tasaInteresAnual: teaOficial, 
          montoCuotaEstimado: montoPorCuota,
          montoTotalPagar: montoTotalAPagar,
          garantia: _garantiaSeleccionada, 
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AlfinColors.fondoGris,
      appBar: AppBar(
        title: const Text(
          "Solicitud de Crédito", 
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white, letterSpacing: 0.5)
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AlfinColors.naranja, AlfinColors.naranjaFuerte],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        bottom: true, 
        child: _cargandoPerfil 
          ? const Center(child: CircularProgressIndicator(color: AlfinColors.purpura))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Mis Datos Registrados", 
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AlfinColors.purpura, letterSpacing: 0.3)
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: naranjaAlfin.withOpacity(0.5), width: 1.5),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                        ]
                      ),
                      child: Column(
                        children: [
                          _buildClienteDatoRow(Icons.badge_outlined, "DNI / Identificación", _dniCliente ?? '-'),
                          const Divider(height: 20, color: Color(0xFFEBEBEB)),
                          _buildClienteDatoRow(Icons.person_outline, "Nombres", _nombresCliente),
                          const Divider(height: 20, color: Color(0xFFEBEBEB)),
                          _buildClienteDatoRow(Icons.person_pin_outlined, "Apellidos", _apellidosCliente),
                          const Divider(height: 20, color: Color(0xFFEBEBEB)),
                          _buildClienteDatoRow(Icons.storefront_outlined, "Giro o Negocio Comercial", _tipoNegocio),
                          const Divider(height: 20, color: Color(0xFFEBEBEB)),
                          _buildClienteDatoRow(Icons.location_on_outlined, "Zona / Ubicación", _ubicacionCliente),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 25),
                    const Text("Condiciones del Crédito solicitado", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AlfinColors.purpura)),
                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: naranjaAlfin.withOpacity(0.5), width: 1.5),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                        ]
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "¿Cuánto necesitas?   S/. ${_montoSolicitado.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}", 
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.black87)
                          ),
                          Slider(
                            value: _montoSolicitado, 
                            min: 500, 
                            max: 40000, 
                            divisions: 79, 
                            activeColor: naranjaAlfin, 
                            inactiveColor: naranjaAlfin.withOpacity(0.15),
                            onChanged: (val) => setState(() => _montoSolicitado = val)
                          ),
                          
                          const SizedBox(height: 15),
                          const Text("Frecuencia de Pago:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _buildSegmentedChip("MENSUAL", _frecuenciaPago, (val) => setState(() => _frecuenciaPago = val)),
                              const SizedBox(width: 8),
                              _buildSegmentedChip("QUINCENAL", _frecuenciaPago, (val) => setState(() => _frecuenciaPago = val)),
                              const SizedBox(width: 8),
                              _buildSegmentedChip("SEMANAL", _frecuenciaPago, (val) => setState(() => _frecuenciaPago = val)),
                            ],
                          ),

                          const SizedBox(height: 20),
                          Text(
                            "Plazo seleccionado: $_plazoCuotas ${_plazoCuotas == 1 ? 'Mes' : 'Meses'}", 
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54)
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 48,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              itemCount: 12,
                              itemBuilder: (context, index) {
                                int cuotaNumero = index + 1;
                                bool estaSeleccionado = _plazoCuotas == cuotaNumero;
                                return GestureDetector(
                                  onTap: () => setState(() => _plazoCuotas = cuotaNumero),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 44,
                                    margin: const EdgeInsets.only(right: 9),
                                    decoration: BoxDecoration(
                                      color: estaSeleccionado ? naranjaAlfin : Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: naranjaAlfin, width: 1.5),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "$cuotaNumero",
                                        style: TextStyle(
                                          color: estaSeleccionado ? Colors.white : naranjaAlfin,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 25),
                    const Text("Información Comercial y Residencia", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AlfinColors.purpura)),
                    const SizedBox(height: 12),

                    const Text("Destino de la inversión:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildSegmentedChip("CAPITAL_TRABAJO", _destinoPrestamo, (val) => setState(() => _destinoPrestamo = val), labelAlternativo: "Capital de Trabajo"),
                        const SizedBox(width: 8),
                        _buildSegmentedChip("VIVIENDA", _destinoPrestamo, (val) => setState(() => _destinoPrestamo = val), labelAlternativo: "Mejora Vivienda"),
                      ],
                    ),
                    const SizedBox(height: 20),

                    const Text("Garantía del Crédito:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _garantiaSeleccionada,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                      decoration: const InputDecoration(
                        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: naranjaAlfin, width: 1.5), borderRadius: BorderRadius.all(Radius.circular(10))),
                        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: naranjaAlfin, width: 1.5), borderRadius: BorderRadius.all(Radius.circular(10))),
                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                        prefixIcon: Icon(Icons.security_outlined, color: naranjaAlfin),
                        fillColor: Colors.white,
                        filled: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'A_SOLA_FIRMA', child: Text('A Sola Firma (Sin Aval)')),
                        DropdownMenuItem(value: 'HIPOTECARIA', child: Text('Garantía Hipotecaria (Inmueble)')),
                        DropdownMenuItem(value: 'VEHICULAR', child: Text('Garantía Vehicular (Auto/Moto)')),
                        DropdownMenuItem(value: 'PRENDARIA', child: Text('Garantía Prendaria (Maquinaria)')),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _garantiaSeleccionada = val!;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    const Text("Situación Laboral actual:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildSegmentedChip("INDEPENDIENTE", _situacionLaboral, (val) => setState(() => _situacionLaboral = val)),
                        const SizedBox(width: 8),
                        _buildSegmentedChip("DEPENDIENTE", _situacionLaboral, (val) => setState(() => _situacionLaboral = val)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    TextFormField(
                      controller: _ingresoController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: const InputDecoration(
                        labelText: "Ingreso Mensual Neto Promedio (S/.)", 
                        labelStyle: TextStyle(color: Colors.black54, fontSize: 13),
                        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: naranjaAlfin, width: 1.5)),
                        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: naranjaAlfin, width: 1.5)),
                        border: OutlineInputBorder(), 
                        prefixIcon: Icon(Icons.monetization_on_outlined, color: naranjaAlfin)
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return "Campo obligatorio";
                        if (double.tryParse(val) == null) return "Ingresa un monto decimal válido";
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    const Text("Régimen de Vivienda:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildSegmentedChip("PROPIA", _tipoVivienda, (val) => setState(() => _tipoVivienda = val)),
                        const SizedBox(width: 8),
                        _buildSegmentedChip("ALQUILADA", _tipoVivienda, (val) => setState(() => _tipoVivienda = val)),
                      ],
                    ),
                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _referenciaController,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: const InputDecoration(
                        labelText: "Referencia detallada de Domicilio", 
                        labelStyle: TextStyle(color: Colors.black54, fontSize: 13),
                        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: naranjaAlfin, width: 1.5)),
                        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: naranjaAlfin, width: 1.5)),
                        border: OutlineInputBorder(), 
                        prefixIcon: Icon(Icons.explore_outlined, color: naranjaAlfin)
                      ),
                      validator: (val) => val!.isEmpty ? "Campo obligatorio" : null,
                    ),
                    
                    const SizedBox(height: 25),
                    const Text("Asignación de Personal Corporativo", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AlfinColors.purpura)),
                    const SizedBox(height: 5),

                    SwitchListTile(
                      activeColor: AlfinColors.purpura,
                      title: const Text(
                        "¿Deseas asignar un asesor específico?",
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      subtitle: const Text(
                        "Si se desactiva, el sistema asignará uno automáticamente",
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      value: _deseaAsignarAsesor,
                      onChanged: (bool value) {
                        setState(() {
                          _deseaAsignarAsesor = value;
                          if (!value) {
                            _asesorSeleccionadoId = null;
                            _asesorNombreCompleto = "";
                          }
                        });
                      },
                    ),

                    if (_deseaAsignarAsesor) ...[
                      const SizedBox(height: 10),
                      Autocomplete<Map<String, dynamic>>(
                        displayStringForOption: (option) => "${option['nombres']} ${option['apellidos']}",
                        optionsBuilder: (TextEditingValue textEditingValue) async {
                          if (textEditingValue.text.isEmpty || textEditingValue.text.length < 2) {
                            return const Iterable<Map<String, dynamic>>.empty();
                          }
                          return await _prestamoService.buscarAsesoresPorNombre(textEditingValue.text);
                        },
                        onSelected: (Map<String, dynamic> selection) {
                          setState(() {
                            _asesorSeleccionadoId = selection['dni'].toString();
                            _asesorNombreCompleto = "${selection['nombres']} ${selection['apellidos']}";
                          });
                        },
                        fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
                          return TextFormField(
                            controller: textController,
                            focusNode: focusNode,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            decoration: const InputDecoration(
                              labelText: "Escribe el apellido o nombre de tu Asesor",
                              labelStyle: TextStyle(color: Colors.black54, fontSize: 13),
                              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: naranjaAlfin, width: 1.5)),
                              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: naranjaAlfin, width: 1.5)),
                              prefixIcon: Icon(Icons.person_search_outlined, color: naranjaAlfin),
                              border: OutlineInputBorder(),
                            ),
                            validator: (val) {
                              if (_deseaAsignarAsesor && (_asesorSeleccionadoId == null || val!.isEmpty)) {
                                return "Debes seleccionar un asesor válido de la lista predictiva.";
                              }
                              return null;
                            },
                          );
                        },
                        optionsViewBuilder: (context, onSelected, options) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 5.0,
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white,
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width - 40, 
                                height: 180,
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount: options.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    final option = options.elementAt(index);
                                    return ListTile(
                                      leading: const Icon(Icons.account_circle, color: AlfinColors.purpura),
                                      title: Text("${option['nombres']} ${option['apellidos']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                                      subtitle: Text("DNI Asesor: ${option['dni']}", style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                      onTap: () {
                                        onSelected(option);
                                        FocusScope.of(context).unfocus(); 
                                      },
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 35),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(
                            colors: [AlfinColors.naranja, AlfinColors.naranjaFuerte],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          boxShadow: [
                            BoxShadow(color: AlfinColors.naranjaFuerte.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))
                          ]
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: _irAVerDetalle,
                          child: const Text(
                            "VER DETALLE DE CRÉDITO", 
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.5)
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildSegmentedChip(String valorId, String valorActual, ValueChanged<String> onSelected, {String? labelAlternativo}) {
    bool seleccionado = valorId == valorActual;
    return Expanded(
      child: GestureDetector(
        onTap: () => onSelected(valorId),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: seleccionado ? naranjaAlfin : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: naranjaAlfin, width: 1.5),
          ),
          child: Center(
            child: Text(
              labelAlternativo ?? valorId,
              style: TextStyle(
                color: seleccionado ? Colors.white : naranjaAlfin,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClienteDatoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AlfinColors.purpura, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
        ),
      ],
    );
  }
}