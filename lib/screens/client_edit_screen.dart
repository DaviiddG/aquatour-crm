import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aquatour/widgets/module_scaffold.dart';
import 'package:aquatour/services/api_service.dart';
import 'package:aquatour/services/storage_service.dart';
import 'package:aquatour/widgets/unsaved_changes_dialog.dart';

/// Modelo de datos para representar un cliente
class ClientModel {
  final String id;
  final String nombres;
  final String apellidos;
  final String email;
  final String telefono;
  final String documento;
  final String tipoDocumento;
  final String nacionalidad;
  final String pasaporte;
  final String estadoCivil;
  final String preferenciasViaje;
  final int satisfaccion;
  final int? idContactoOrigen;
  final String? tipoFuenteDirecta;

  const ClientModel({
    this.id = '',
    required this.nombres,
    required this.apellidos,
    required this.email,
    required this.telefono,
    required this.documento,
    required this.tipoDocumento,
    required this.nacionalidad,
    required this.pasaporte,
    required this.estadoCivil,
    required this.preferenciasViaje,
    required this.satisfaccion,
    this.idContactoOrigen,
    this.tipoFuenteDirecta,
  });

  /// Crea un ClientModel desde un mapa JSON
  factory ClientModel.fromJson(Map<String, dynamic> json) {
    // Función helper para obtener el valor de contacto origen
    int? getContactoOrigen() {
      final value = json['id_contacto_origen'] ?? json['idContactoOrigen'];
      if (value == null) return null;
      if (value is int) return value;
      return int.tryParse(value.toString());
    }
    
    // Función helper para obtener el tipo de fuente directa
    String? getFuenteDirecta() {
      final value = json['tipo_fuente_directa'] ?? json['tipoFuenteDirecta'];
      if (value == null || value.toString().isEmpty) return null;
      return value.toString();
    }
    
    return ClientModel(
      id: json['id']?.toString() ?? '',
      nombres: json['nombres']?.toString() ?? '',
      apellidos: json['apellidos']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      telefono: json['telefono']?.toString() ?? '',
      documento: json['documento']?.toString() ?? '',
      tipoDocumento: json['tipo_documento']?.toString() ?? json['tipoDocumento']?.toString() ?? 'CC',
      nacionalidad: json['nacionalidad']?.toString() ?? 'Perú',
      pasaporte: json['pasaporte']?.toString() ?? '',
      estadoCivil: json['estado_civil']?.toString() ?? 'Soltero/a',
      preferenciasViaje: json['preferencias_viaje']?.toString() ?? '',
      satisfaccion: json['satisfaccion']?.toInt() ?? 3,
      idContactoOrigen: getContactoOrigen(),
      tipoFuenteDirecta: getFuenteDirecta(),
    );
  }

  /// Convierte el ClientModel a un mapa JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombres': nombres,
      'apellidos': apellidos,
      'email': email,
      'telefono': telefono,
      'documento': documento,
      'tipo_documento': tipoDocumento,
      'nacionalidad': nacionalidad,
      'pasaporte': pasaporte,
      'estado_civil': estadoCivil,
      'preferencias_viaje': preferenciasViaje,
      'satisfaccion': satisfaccion,
      'id_contacto_origen': idContactoOrigen,
      'tipo_fuente_directa': tipoFuenteDirecta,
    };
  }
}

/// Pantalla para crear o editar clientes
class ClientEditScreen extends StatefulWidget {
  final ClientModel? clientData;
  final Function(ClientModel) onSave;

  const ClientEditScreen({
    Key? key,
    this.clientData,
    required this.onSave,
  }) : super(key: key);

  @override
  _ClientEditScreenState createState() => _ClientEditScreenState();
}

/// Estado de la pantalla de edición de clientes
class _ClientEditScreenState extends State<ClientEditScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nombresController;
  late TextEditingController _apellidosController;
  late TextEditingController _emailController;
  late TextEditingController _telefonoController;
  late TextEditingController _documentoController;
  late TextEditingController _nacionalidadController;
  late TextEditingController _pasaporteController;
  late TextEditingController _preferenciasViajeController;

  // Estado del formulario
  String _estadoCivil = 'Soltero/a';
  int _satisfaccion = 3; // Valor por defecto para satisfacción (escala 1-5)
  String _tipoDocumento = 'CC';
  // Origen del cliente
  String _tipoOrigen = 'fuente_directa'; // 'contacto' o 'fuente_directa'
  int? _idContactoSeleccionado;
  String _fuenteDirecta = 'Página Web';
  List<Map<String, dynamic>> _contactosDisponibles = [];
  bool _isLoadingContacts = false;
  
  // Control de cambios sin guardar
  bool _hasUnsavedChanges = false;

  // Validaciones remotas
  String? _emailError;
  String? _phoneError;
  String? _documentError;
  bool _isCheckingEmail = false;
  bool _isCheckingPhone = false;
  bool _isCheckingDocument = false;
  bool _isSaving = false;

  final StorageService _storageService = StorageService();
  final String _emailHelperText = 'Validamos duplicados en todo el sistema.';
  
  // Lista de opciones para los selectores
  final List<String> _estadosCiviles = [
    'Soltero/a',
    'Casado/a',
    'Divorciado/a',
    'Viudo/a',
    'Unión Libre'
  ];
  
  final List<String> _nacionalidades = [
    'Perú',
    'Argentina',
    'Chile',
    'Colombia',
    'Ecuador',
    'Estados Unidos',
    'España',
    'México',
    'Brasil',
    'Otro'
  ];
  
  final List<String> _fuentesDirectas = [
    'Página Web',
    'Redes Sociales',
    'Email',
    'WhatsApp',
    'Llamada Telefónica',
    'Referido',
    'Otro'
  ];

  @override
  void initState() {
    super.initState();
    
    // Inicializar controladores con datos existentes o valores por defecto
    _nombresController = TextEditingController(text: widget.clientData?.nombres ?? '');
    _apellidosController = TextEditingController(text: widget.clientData?.apellidos ?? '');
    _emailController = TextEditingController(text: widget.clientData?.email ?? '');
    _telefonoController = TextEditingController(text: widget.clientData?.telefono ?? '');
    _documentoController = TextEditingController(text: widget.clientData?.documento ?? '');
    _nacionalidadController = TextEditingController(text: widget.clientData?.nacionalidad ?? 'Perú');
    _pasaporteController = TextEditingController(text: widget.clientData?.pasaporte ?? '');
    _preferenciasViajeController = TextEditingController(text: widget.clientData?.preferenciasViaje ?? '');
    
    // Inicializar valores de estado
    _estadoCivil = widget.clientData?.estadoCivil ?? 'Soltero/a';
    _satisfaccion = widget.clientData?.satisfaccion ?? 3;
    _tipoDocumento = widget.clientData?.tipoDocumento ?? 'CC';
    
    // Inicializar valores de origen del cliente
    if (widget.clientData != null) {
      if (widget.clientData!.idContactoOrigen != null) {
        _tipoOrigen = 'contacto';
        _idContactoSeleccionado = widget.clientData!.idContactoOrigen;
      } else if (widget.clientData!.tipoFuenteDirecta != null && 
                 widget.clientData!.tipoFuenteDirecta!.isNotEmpty) {
        _tipoOrigen = 'fuente_directa';
        _fuenteDirecta = widget.clientData!.tipoFuenteDirecta!;
      }
    }
    
    // Cargar contactos disponibles
    _loadContacts();
    
    // Agregar listeners para detectar cambios
    _nombresController.addListener(_markAsChanged);
    _apellidosController.addListener(_markAsChanged);
    _emailController.addListener(() {
      _markAsChanged();
      _debounceEmailCheck();
    });
    _telefonoController.addListener(() {
      _markAsChanged();
      _debouncePhoneCheck();
    });
    _documentoController.addListener(() {
      _markAsChanged();
      _debounceDocumentCheck();
    });
    _nacionalidadController.addListener(_markAsChanged);
    _pasaporteController.addListener(_markAsChanged);
    _preferenciasViajeController.addListener(_markAsChanged);
  }
  
  void _markAsChanged() {
    if (!_hasUnsavedChanges) {
      setState(() {
        _hasUnsavedChanges = true;
      });
    }
  }
  
  Future<void> _loadContacts() async {
    setState(() => _isLoadingContacts = true);
    try {
      final token = await StorageService.getToken();
      final contacts = await ApiService().getContacts(token);
      if (mounted) {
        setState(() {
          _contactosDisponibles = contacts.whereType<Map<String, dynamic>>().toList();
          _isLoadingContacts = false;
        });
      }
    } catch (e) {
      print('Error cargando contactos: $e');
      if (mounted) {
        setState(() => _isLoadingContacts = false);
      }
    }
  }

  @override
  void dispose() {
    // Liberar controladores para evitar memory leaks
    _nombresController.dispose();
    _apellidosController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _documentoController.dispose();
    _nacionalidadController.dispose();
    _pasaporteController.dispose();
    _preferenciasViajeController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  Timer? _debounceTimer;

  void _debounce(void Function() action) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), action);
  }

  void _debounceEmailCheck() => _debounce(_checkEmailExists);
  void _debouncePhoneCheck() => _debounce(_checkPhoneExists);
  void _debounceDocumentCheck() => _debounce(_checkDocumentExists);

  String _buildDuplicateMessage(String fieldLabel, Map<String, dynamic>? conflict) {
    final entity = conflict?['displayName'] ?? conflict?['entity'] ?? 'otra entidad';
    final owner = (conflict?['ownerName'] ?? '').toString().trim();

    if (owner.isNotEmpty) {
      return 'Este $fieldLabel ya está registrado por $owner ($entity)';
    }

    final data = conflict?['data'];
    if (data is Map) {
      final firstName = (data['nombre'] ?? data['nombres'] ?? '').toString();
      final lastName = (data['apellido'] ?? data['apellidos'] ?? '').toString();
      final fullName = '$firstName $lastName'.trim();
      if (fullName.isNotEmpty) {
        return 'Este $fieldLabel ya está registrado por $fullName ($entity)';
      }
    }

    return 'Este $fieldLabel ya está registrado como $entity';
  }

  Future<void> _checkEmailExists() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _emailError = null;
        _isCheckingEmail = false;
      });
      return;
    }

    setState(() => _isCheckingEmail = true);

    try {
      final result = await _storageService.emailExists(
        email,
        excludeId: int.tryParse(widget.clientData?.id ?? ''),
        excludeTable: 'Cliente',
      );

      if (mounted) {
        setState(() {
          if (result['exists'] == true) {
            final conflict = result['conflict'] as Map<String, dynamic>?;
            _emailError = _buildDuplicateMessage('correo electrónico', conflict);
          } else {
            _emailError = null;
          }
          _isCheckingEmail = false;
        });
        _formKey.currentState?.validate();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _emailError = null;
          _isCheckingEmail = false;
        });
      }
    }
  }

  Future<void> _checkPhoneExists() async {
    final phone = _telefonoController.text.trim();
    if (phone.isEmpty) {
      setState(() {
        _phoneError = null;
        _isCheckingPhone = false;
      });
      return;
    }

    setState(() => _isCheckingPhone = true);

    try {
      final result = await _storageService.phoneExists(
        phone,
        excludeId: int.tryParse(widget.clientData?.id ?? ''),
        excludeTable: 'Cliente',
      );

      if (mounted) {
        setState(() {
          _phoneError = result['exists'] == true
              ? _buildDuplicateMessage('teléfono', result['conflict'] as Map<String, dynamic>?)
              : null;
          _isCheckingPhone = false;
        });
        _formKey.currentState?.validate();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _phoneError = null;
          _isCheckingPhone = false;
        });
      }
    }
  }

  Future<void> _checkDocumentExists() async {
    final doc = _documentoController.text.trim();
    if (doc.isEmpty) {
      setState(() {
        _documentError = null;
        _isCheckingDocument = false;
      });
      return;
    }

    setState(() => _isCheckingDocument = true);

    try {
      final result = await _storageService.documentExists(
        doc,
        excludeId: int.tryParse(widget.clientData?.id ?? ''),
        excludeTable: 'Cliente',
      );

      if (mounted) {
        setState(() {
          _documentError = result['exists'] == true
              ? _buildDuplicateMessage('documento de identidad', result['conflict'] as Map<String, dynamic>?)
              : null;
          _isCheckingDocument = false;
        });
        _formKey.currentState?.validate();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _documentError = null;
          _isCheckingDocument = false;
        });
      }
    }
  }

  String _cleanErrorMessage(Object error) {
    var message = error.toString();
    if (message.startsWith('Exception:')) {
      message = message.replaceFirst('Exception:', '').trim();
    }
    return message.trim();
  }

  void _applyBackendError(String message) {
    final normalized = message.toLowerCase();
    setState(() {
      if (normalized.contains('document')) {
        _documentError = message;
      }
      if (normalized.contains('correo') || normalized.contains('email')) {
        _emailError = message;
      }
      if (normalized.contains('teléfono') || normalized.contains('telefono')) {
        _phoneError = message;
      }
    });
    _formKey.currentState?.validate();
  }

  /// Guarda los datos del formulario
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    // Ejecutar validaciones remotas antes de intentar guardar
    await Future.wait([
      _checkEmailExists(),
      _checkPhoneExists(),
      _checkDocumentExists(),
    ]);

    if (_emailError != null || _phoneError != null || _documentError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resuelve los conflictos de duplicidad antes de guardar.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validar formulario - verifica que todos los campos requeridos estén llenos
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa los campos requeridos.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    try {
      final client = ClientModel(
        id: widget.clientData?.id ?? '',
        nombres: _nombresController.text.trim(),
        apellidos: _apellidosController.text.trim(),
        email: _emailController.text.trim(),
        telefono: _telefonoController.text.trim(),
        documento: _documentoController.text.trim(),
        tipoDocumento: _tipoDocumento,
        nacionalidad: _nacionalidadController.text.trim(),
        pasaporte: _pasaporteController.text.trim(),
        estadoCivil: _estadoCivil,
        preferenciasViaje: _preferenciasViajeController.text.trim(),
        satisfaccion: _satisfaccion,
        idContactoOrigen: _tipoOrigen == 'contacto' ? _idContactoSeleccionado : null,
        tipoFuenteDirecta: _tipoOrigen == 'fuente_directa' ? _fuenteDirecta : null,
      );

      await widget.onSave(client);

      if (mounted) {
        Navigator.of(context).pop();
        setState(() {
          _hasUnsavedChanges = false;
        });
      }
    } catch (e) {
      final message = _cleanErrorMessage(e);
      if (mounted) {
        Navigator.of(context).pop();
        _applyBackendError(message);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChangesHandler(
      hasUnsavedChanges: _hasUnsavedChanges,
      onSave: _submit,
      child: ModuleScaffold(
      title: widget.clientData == null ? 'Nuevo Cliente' : 'Editar Cliente',
      subtitle: 'Gestión de clientes',
      icon: Icons.person_outline,
      actions: [],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : _submit,
        backgroundColor: const Color(0xFF3D1F6E),
        label: Text(_isSaving ? 'Guardando...' : 'Guardar', style: const TextStyle(color: Colors.white)),
        icon: _isSaving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
              )
            : const Icon(Icons.save, color: Colors.white),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('Información Personal'),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Nombres',
                controller: _nombresController,
                isRequired: true,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                label: 'Apellidos',
                controller: _apellidosController,
                isRequired: true,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                label: 'Email',
                controller: _emailController,
                isRequired: true,
                keyboardType: TextInputType.emailAddress,
                helperText: _emailHelperText,
                errorText: _emailError,
                suffix: _isCheckingEmail
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                label: 'Teléfono',
                controller: _telefonoController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                errorText: _phoneError,
                suffix: _isCheckingPhone
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      value: _tipoDocumento,
                      decoration: InputDecoration(
                        labelText: 'Tipo Doc',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'CC', child: Text('C.C.')),
                        DropdownMenuItem(value: 'TI', child: Text('T.I.')),
                        DropdownMenuItem(value: 'PP', child: Text('Pasaporte')),
                        DropdownMenuItem(value: 'CE', child: Text('C.E.')),
                        DropdownMenuItem(value: 'NIT', child: Text('NIT')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _tipoDocumento = value);
                        }
                        _markAsChanged();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _buildTextField(
                      label: 'Documento de Identidad',
                      controller: _documentoController,
                      isRequired: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      errorText: _documentError,
                      suffix: _isCheckingDocument
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDropdownField<String>(
                label: 'Nacionalidad',
                value: _nacionalidadController.text.isNotEmpty ? _nacionalidadController.text : 'Perú',
                items: _nacionalidades.map((nacionalidad) {
                  return DropdownMenuItem(
                    value: nacionalidad,
                    child: Text(nacionalidad),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _nacionalidadController.text = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              _buildTextField(
                label: 'Número de Pasaporte',
                controller: _pasaporteController,
                inputFormatters: [FilteringTextInputFormatter(RegExp(r'[a-zA-Z0-9]'), allow: true)],
              ),
              const SizedBox(height: 12),
              _buildDropdownField<String>(
                label: 'Estado Civil',
                value: _estadoCivil,
                items: _estadosCiviles.map((estado) {
                  return DropdownMenuItem(
                    value: estado,
                    child: Text(estado),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _estadoCivil = value;
                      _hasUnsavedChanges = true;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Origen del Cliente'),
              const SizedBox(height: 16),
              _buildOrigenSection(),
              const SizedBox(height: 24),
              _buildSectionTitle('Preferencias de Viaje'),
              const SizedBox(height: 16),
              _buildTextField(
                label: 'Preferencias de Viaje',
                controller: _preferenciasViajeController,
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              _buildDropdownField<int>(
                label: 'Nivel de Satisfacción (1-5)',
                value: _satisfaccion,
                items: List.generate(5, (index) {
                  final value = index + 1;
                  return DropdownMenuItem(
                    value: value,
                    child: Text('$value ${'⭐' * value}'),
                  );
                }),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _satisfaccion = value;
                      _hasUnsavedChanges = true;
                    });
                  }
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      ),
    );
  }

  /// Construye un título de sección
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  /// Construye un campo de texto con estilos personalizados
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? helperText,
    String? errorText,
    Widget? suffix,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      decoration: _buildInputDecoration(
        label: label,
        helperText: helperText,
        errorText: errorText,
        suffix: suffix,
      ),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (isRequired && trimmed.isEmpty) {
          return 'Campo obligatorio';
        }
        if (keyboardType == TextInputType.emailAddress && trimmed.isNotEmpty) {
          final emailRegExp = RegExp(r'^[^@]+@[^@]+\.[^@]+');
          if (!emailRegExp.hasMatch(trimmed)) {
            return 'Formato de correo no válido.';
          }
        }
        return null;
      },
    );
  }

  InputDecoration _buildInputDecoration({
    required String label,
    String? helperText,
    String? errorText,
    Widget? suffix,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;
    final borderRadius = BorderRadius.circular(12.0);

    Widget? suffixIcon;
    if (hasError) {
      suffixIcon = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (suffix != null) suffix,
          if (suffix != null) const SizedBox(width: 6),
          const Icon(Icons.error_outline, color: Colors.red),
        ],
      );
    } else {
      suffixIcon = suffix;
    }

    return InputDecoration(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: borderRadius),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(
          color: hasError ? Colors.red : const Color(0xFF3D1F6E),
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      suffixIcon: suffixIcon,
    );
  }

  /// Construye un campo desplegable con estilos personalizados
  Widget _buildDropdownField<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isRequired ? '$label *' : label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: BorderSide(color: Colors.grey[400]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: BorderSide(color: Colors.grey[400]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: const BorderSide(color: Color(0xFF3D1F6E), width: 2.0),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: const BorderSide(color: Colors.red, width: 1.0),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: const BorderSide(color: Colors.red, width: 2.0),
              ),
            ),
            validator: (value) {
              if (isRequired && (value == null || value.toString().isEmpty)) {
                return 'Este campo es obligatorio';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
  
  /// Construye la sección de origen del cliente
  Widget _buildOrigenSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '¿De dónde proviene este cliente?',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF3D1F6E),
            ),
          ),
          const SizedBox(height: 12),
          
          // Selector de tipo de origen
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('Contacto Existente'),
                  value: 'contacto',
                  groupValue: _tipoOrigen,
                  onChanged: (value) {
                    setState(() {
                      _tipoOrigen = value!;
                      _hasUnsavedChanges = true;
                    });
                  },
                  activeColor: const Color(0xFF3D1F6E),
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('Fuente Directa'),
                  value: 'fuente_directa',
                  groupValue: _tipoOrigen,
                  onChanged: (value) {
                    setState(() {
                      _tipoOrigen = value!;
                      _hasUnsavedChanges = true;
                    });
                  },
                  activeColor: const Color(0xFF3D1F6E),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Mostrar selector según el tipo de origen
          if (_tipoOrigen == 'contacto') ...[
            if (_isLoadingContacts)
              const Center(child: CircularProgressIndicator())
            else if (_contactosDisponibles.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No hay contactos disponibles. Crea contactos primero en el módulo de Contactos.',
                        style: TextStyle(color: Colors.orange[900]),
                      ),
                    ),
                  ],
                ),
              )
            else
              DropdownButtonFormField<int>(
                value: _idContactoSeleccionado,
                decoration: InputDecoration(
                  labelText: 'Seleccionar Contacto',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                items: _contactosDisponibles.map((contacto) {
                  final id = contacto['id'] ?? contacto['id_contacto'];
                  final nombre = contacto['nombre'] ?? contacto['name'] ?? 'Sin nombre';
                  final empresa = contacto['empresa'] ?? contacto['company'] ?? '';
                  return DropdownMenuItem<int>(
                    value: id is int ? id : int.tryParse(id.toString()),
                    child: Text('$nombre${empresa.isNotEmpty ? " - $empresa" : ""}'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _idContactoSeleccionado = value;
                    _hasUnsavedChanges = true;
                  });
                },
              ),
          ] else ...[
            DropdownButtonFormField<String>(
              value: _fuenteDirecta,
              decoration: InputDecoration(
                labelText: 'Tipo de Fuente',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              items: _fuentesDirectas.map((fuente) {
                IconData icon;
                switch (fuente) {
                  case 'Página Web':
                    icon = Icons.language;
                    break;
                  case 'Redes Sociales':
                    icon = Icons.share;
                    break;
                  case 'Email':
                    icon = Icons.email;
                    break;
                  case 'WhatsApp':
                    icon = Icons.chat;
                    break;
                  case 'Llamada Telefónica':
                    icon = Icons.phone;
                    break;
                  case 'Referido':
                    icon = Icons.people;
                    break;
                  default:
                    icon = Icons.contact_page;
                }
                return DropdownMenuItem<String>(
                  value: fuente,
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: const Color(0xFF3D1F6E)),
                      const SizedBox(width: 12),
                      Text(fuente),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _fuenteDirecta = value;
                    _hasUnsavedChanges = true;
                  });
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}