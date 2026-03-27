import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';

// ══════════════════════════════════════════════
// LOGIN SCREEN — diseño como imagen de referencia
// ══════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_emailCtrl.text.trim(), _passwordCtrl.text);
    if (mounted) {
      if (ok) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/home', (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(auth.error ?? 'Error al iniciar sesión'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo verde naturaleza
          const _NatureBackground(),

          // Botella fotográfica un poco más abajo (ahora de fondo)
          Positioned(
            left: 0,
            right: 0,
            bottom: -30,
            child: IgnorePointer(
              child: Image.asset(
                'assets/images/ecodrop_bottle.png',
                height: size.height * 0.45,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // Contenido
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: SizedBox(
                height: size.height - MediaQuery.of(context).padding.top,
                child: Column(
                  children: [
                    const Spacer(flex: 2),

                    // Card animada
                    SlideTransition(
                      position: _slideAnim,
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: _LoginCard(
                            emailCtrl: _emailCtrl,
                            passwordCtrl: _passwordCtrl,
                            obscure: _obscure,
                            onToggleObscure: () =>
                                setState(() => _obscure = !_obscure),
                            onLogin: _login,
                            onRegister: () =>
                                Navigator.pushNamed(context, '/register'),
                          ),
                        ),
                      ),
                    ),

                    const Spacer(flex: 1),

                    // Barra stats inferior
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(28, 0, 28, 24),
                        child: _StatsBar(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Fondo naturaleza ──────────────────────────────

class _NatureBackground extends StatelessWidget {
  const _NatureBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Fondo con la imagen generada
        Image.asset('assets/images/login_bg.png', fit: BoxFit.cover),

        // Efecto de desenfoque adicional para que el fondo no distraiga tanto
        BackdropFilter(
          filter: ColorFilter.mode(
            Colors.black.withOpacity(0.2), // Oscurecido ligeramente
            BlendMode.darken,
          ),
          child: const SizedBox.expand(),
        ),

        // Luz superior
        Positioned(
          top: -80,
          right: -60,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF6BFFC4).withOpacity(0.20),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Luz inferior
        Positioned(
          bottom: -60,
          left: -40,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF1565C0).withOpacity(0.28),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Borde izquierdo verde
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: Container(
            width: 5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF00E676), Color(0xFF1565C0)],
              ),
            ),
          ),
        ),

        // Borde derecho azul
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: Container(
            width: 5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1565C0), Color(0xFF00E676)],
              ),
            ),
          ),
        ),

        // Puntos decorativos
        Positioned(
          top: 52,
          left: 16,
          child: Column(
            children: List.generate(
              4,
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  children: List.generate(
                    4,
                    (col) => Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Container(
                        width: 3.5,
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // Estrella decorativa
        Positioned(
          top: 46,
          left: 62,
          child: Text(
            '✦',
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 14,
            ),
          ),
        ),
        Positioned(
          top: 104,
          right: 26,
          child: Text(
            '✦',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Card de Login ─────────────────────────────────

class _LoginCard extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  const _LoginCard({
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.obscure,
    required this.onToggleObscure,
    required this.onLogin,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(
              0.55,
            ), // Un poco más blanco para el contraste
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 40,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(26, 26, 26, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo EcoDrop
              _EcoDropLogo(),
              const SizedBox(height: 18),

              // Título
              const Text(
                'INICIA SESIÓN EN EcoDrop',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A2E2A),
                  letterSpacing: 0.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Campo email
              _EcoField(
                controller: emailCtrl,
                hint: 'Usuario o Correo electrónico',
                icon: Icons.person_outline_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),

              // Campo contraseña
              _EcoField(
                controller: passwordCtrl,
                hint: 'Contraseña',
                icon: Icons.lock_outline_rounded,
                obscureText: true,
                obscure: obscure,
                onToggleObscure: onToggleObscure,
              ),
              const SizedBox(height: 20),

              // Botón ENTRAR
              SizedBox(
                width: double.infinity,
                height: 50,
                child: Consumer<AuthProvider>(
                  builder: (_, auth, __) => ElevatedButton(
                    onPressed: auth.loading ? null : onLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shadowColor: const Color(0xFF22C55E).withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: auth.loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'ENTRAR',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ¿Olvidaste contraseña?
              const Text(
                '¿Olvidaste tu contraseña?',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF334155), // Más oscuro y legible
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              // Registrarse
              GestureDetector(
                onTap: onRegister,
                child: const Text.rich(
                  TextSpan(
                    text: '¿No tienes cuenta? ',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF334155), // Más oscuro
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      TextSpan(
                        text: 'Regístrate',
                        style: TextStyle(
                          color: Color(0xFF1D9E75), // Verde prominente
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Logo EcoDrop ──────────────────────────────────

class _EcoDropLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF1D9E75), Color(0xFF0D6B50)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Text('💧', style: TextStyle(fontSize: 20)),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'EcoDrop',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A2E2A),
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

// ── Campo de texto estilizado ─────────────────────

class _EcoField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool? obscure;
  final VoidCallback? onToggleObscure;

  const _EcoField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.obscure,
    this.onToggleObscure,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9), // Más blanco y sólido
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFC0CAC6),
          width: 1.8,
        ), // Borde más marcado
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText && (obscure ?? true),
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF1A2E2A),
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 14,
          ), // Gris más oscuro para legibilidad
          prefixIcon: Icon(
            icon,
            color: const Color(0xFF475569),
            size: 20,
          ), // Icono oscuro
          suffixIcon: obscureText && onToggleObscure != null
              ? IconButton(
                  icon: Icon(
                    (obscure ?? true)
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: const Color(0xFF475569),
                    size: 20,
                  ),
                  onPressed: onToggleObscure,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}

// ── Barra de estadísticas inferior ───────────────

class _StatsBar extends StatelessWidget {
  const _StatsBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.13),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.22), width: 1),
      ),
      child: Row(
        children: [
          // Círculo de progreso
          SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: 0.6,
                  strokeWidth: 5,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF22C55E),
                  ),
                ),
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '1.5L',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '2.5L',
                      style: TextStyle(color: Colors.white60, fontSize: 8),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Barra lineal
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Día 1 · hydración',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: 0.6,
                    minHeight: 7,
                    backgroundColor: Colors.white.withOpacity(0.18),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF22C55E),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Botellas ahorradas
          Column(
            children: [
              const Text('♻️', style: TextStyle(fontSize: 22)),
              const SizedBox(height: 2),
              const Text(
                '150',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'botellas\nahorradas',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 9,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════
// REGISTER SCREEN
// ══════════════════════════════════════════════
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  int _age = 25;
  double _weight = 70;
  String _activity = 'moderado';
  int _step = 0;

  final List<Map<String, String>> _activityOptions = [
    {'value': 'sedentario', 'label': 'Sedentario', 'desc': 'Poco ejercicio'},
    {'value': 'moderado', 'label': 'Moderado', 'desc': '2–3 días/semana'},
    {'value': 'activo', 'label': 'Activo', 'desc': '4–5 días/semana'},
    {'value': 'muy_activo', 'label': 'Muy activo', 'desc': 'Runner diario'},
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      age: _age,
      weight: _weight,
      activityLevel: _activity,
    );
    if (mounted) {
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cuenta creada excitósamente. Inicia sesión.'),
            backgroundColor: Color(0xFF1D9E75),
          ),
        );
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/login', (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(auth.error ?? 'Error'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  int _calcMeta() {
    double base = _weight * 35;
    switch (_activity) {
      case 'moderado':
        base *= 1.1;
        break;
      case 'activo':
        base *= 1.2;
        break;
      case 'muy_activo':
        base *= 1.35;
        break;
    }
    return base.round();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Text('💧', style: TextStyle(fontSize: 18)),
            SizedBox(width: 6),
            Text(
              'Crear cuenta',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A2E2A),
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A2E2A)),
          onPressed: () {
            if (_step > 0)
              setState(() => _step--);
            else
              Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  2,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _step ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _step
                          ? const Color(0xFF1D9E75)
                          : const Color(0xFFD4EDE5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(child: _step == 0 ? _stepOne() : _stepTwo()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepOne() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Tus datos básicos',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A2E2A),
        ),
      ),
      const SizedBox(height: 24),
      _EcoField(
        controller: _nameCtrl,
        hint: 'Nombre completo',
        icon: Icons.person_outline_rounded,
      ),
      const SizedBox(height: 14),
      _EcoField(
        controller: _emailCtrl,
        hint: 'Email',
        icon: Icons.email_outlined,
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 14),
      _EcoField(
        controller: _passwordCtrl,
        hint: 'Contraseña (mín. 6 caracteres)',
        icon: Icons.lock_outline_rounded,
        obscureText: true,
        obscure: true,
      ),
      const Spacer(),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            if (_nameCtrl.text.isEmpty ||
                _emailCtrl.text.isEmpty ||
                _passwordCtrl.text.length < 6) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Completa todos los campos correctamente'),
                ),
              );
              return;
            }
            setState(() => _step = 1);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1D9E75),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Continuar',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ],
  );

  Widget _stepTwo() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Tu perfil físico',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A2E2A),
        ),
      ),
      const SizedBox(height: 6),
      const Text(
        'Usamos estos datos para calcular tu meta diaria.',
        style: TextStyle(color: Color(0xFF4A6B63), fontSize: 13),
      ),
      const SizedBox(height: 20),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Edad',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A2E2A),
            ),
          ),
          Text('$_age años', style: const TextStyle(color: Color(0xFF1D9E75))),
        ],
      ),
      Slider(
        value: _age.toDouble(),
        min: 14,
        max: 65,
        divisions: 51,
        activeColor: const Color(0xFF1D9E75),
        onChanged: (v) => setState(() => _age = v.round()),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Peso',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A2E2A),
            ),
          ),
          Text(
            '${_weight.round()} kg',
            style: const TextStyle(color: Color(0xFF1D9E75)),
          ),
        ],
      ),
      Slider(
        value: _weight,
        min: 40,
        max: 120,
        divisions: 80,
        activeColor: const Color(0xFF1D9E75),
        onChanged: (v) => setState(() => _weight = v),
      ),
      const SizedBox(height: 8),
      const Text(
        'Nivel de actividad',
        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A2E2A)),
      ),
      const SizedBox(height: 4),
      ...(_activityOptions.map(
        (opt) => RadioListTile<String>(
          value: opt['value']!,
          groupValue: _activity,
          title: Text(
            opt['label']!,
            style: const TextStyle(color: Color(0xFF1A2E2A), fontSize: 14),
          ),
          subtitle: Text(opt['desc']!, style: const TextStyle(fontSize: 11)),
          activeColor: const Color(0xFF1D9E75),
          contentPadding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          onChanged: (v) => setState(() => _activity = v!),
        ),
      )),
      const Spacer(),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE1F5EE),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD4EDE5)),
        ),
        child: Row(
          children: [
            const Text('💧', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tu meta diaria estimada',
                  style: TextStyle(fontSize: 11, color: Color(0xFF4A6B63)),
                ),
                Text(
                  '${(_calcMeta() / 1000).toStringAsFixed(1)} L / día',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D9E75),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Consumer<AuthProvider>(
        builder: (_, auth, __) => SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: auth.loading ? null : _register,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1D9E75),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: auth.loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Crear mi cuenta',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ),
    ],
  );
}
