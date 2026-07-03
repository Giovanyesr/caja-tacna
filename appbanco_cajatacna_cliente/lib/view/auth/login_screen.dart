import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:local_auth/local_auth.dart';
import '../../viewmodel/auth_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardController = TextEditingController();
  final _dniController = TextEditingController();
  final _passController = TextEditingController();
  final _localAuth = LocalAuthentication();
  
  bool _obscurePass = true;
  bool _rememberCard = false;
  bool _rememberDni = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRemembered();
      _checkSession();
    });
  }

  Future<void> _checkSession() async {
    final auth = context.read<AuthViewModel>();
    final prefs = await SharedPreferences.getInstance();
    _biometricEnabled = prefs.getBool('biometric_enabled') ?? false;

    if (!auth.sesionActiva) return;
    if (!_biometricEnabled) {
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
      return;
    }
    final autenticado = await _autenticarConBiometrico();
    if (autenticado && mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  Future<bool> _autenticarConBiometrico() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Usa tu huella o rostro para iniciar sesión',
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> _loadRemembered() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _rememberCard = prefs.getBool('remember_card') ?? false;
      _rememberDni = prefs.getBool('remember_dni') ?? false;
      _biometricEnabled = prefs.getBool('biometric_enabled') ?? false;
      if (_rememberCard) _cardController.text = prefs.getString('saved_card') ?? '';
      if (_rememberDni) _dniController.text = prefs.getString('saved_dni') ?? '';
    });
  }

  Future<void> _saveRemembered(String identificador) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remember_card', _rememberCard);
    await prefs.setBool('remember_dni', _rememberDni);
    if (_rememberCard) await prefs.setString('saved_card', _cardController.text);
    if (_rememberDni) await prefs.setString('saved_dni', _dniController.text);
  }

  @override
  void dispose() {
    _cardController.dispose();
    _dniController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo de la carpeta img
                  Image.asset(
                    'img/logo_cajatacna.png',
                    height: 100,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.account_balance, size: 80, color: AppColors.primaryRed);
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Te damos la bienvenida",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Campo Número de Tarjeta
                        TextFormField(
                          controller: _cardController,
                          decoration: InputDecoration(
                            labelText: "Número de tarjeta",
                            prefixIcon: const Icon(Icons.credit_card),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.accentBlue),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  "VISA",
                                  style: TextStyle(
                                    color: AppColors.accentBlue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v != null && v.length != 16) return 'Debe tener 16 dígitos';
                            return null;
                          },
                        ),
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberCard,
                              onChanged: (value) => setState(() => _rememberCard = value ?? false),
                              activeColor: AppColors.primaryRed,
                            ),
                            const Text("Recordar tarjeta", style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        
                        // Campo DNI
                        TextFormField(
                          controller: _dniController,
                          decoration: const InputDecoration(
                            labelText: "DNI",
                            prefixIcon: Icon(Icons.badge),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v != null && v.isNotEmpty && v.length != 8) return 'Debe tener 8 dígitos';
                            return null;
                          },
                        ),
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberDni,
                              onChanged: (value) => setState(() => _rememberDni = value ?? false),
                              activeColor: AppColors.primaryRed,
                            ),
                            const Text("Recordar documento", style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        
                        // Campo Clave de Internet
                        TextFormField(
                          controller: _passController,
                          obscureText: _obscurePass,
                          decoration: InputDecoration(
                            labelText: "Clave de internet",
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePass ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => _obscurePass = !_obscurePass),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Ingresa tu clave';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Checkbox(
                        value: _biometricEnabled,
                        onChanged: (value) => setState(() => _biometricEnabled = value ?? false),
                        activeColor: AppColors.primaryRed,
                      ),
                      const Text("Recordar huella / rostro", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  if (authViewModel.state == AuthState.error)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        authViewModel.errorMessage ?? "Error",
                        style: const TextStyle(color: AppColors.primaryRed),
                      ),
                    ),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: authViewModel.state == AuthState.loading
                          ? null
                          : () async {
                              if (!_formKey.currentState!.validate()) return;
                              final identificador = _dniController.text.isEmpty ? _cardController.text : _dniController.text;
                              if (identificador.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa DNI o número de tarjeta')));
                                return;
                              }
                              await _saveRemembered(identificador);
                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setBool('biometric_enabled', _biometricEnabled);
                              final success = await authViewModel.login(
                                identificador,
                                _passController.text,
                              );
                              if (success && context.mounted) {
                                Navigator.pushReplacementNamed(context, '/home');
                              }
                            },
                      child: authViewModel.state == AuthState.loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Ingresar"),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          "Olvidé mi clave",
                          style: TextStyle(color: AppColors.primaryRed, fontSize: 13),
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          "Contáctanos",
                          style: TextStyle(color: AppColors.primaryRed, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
