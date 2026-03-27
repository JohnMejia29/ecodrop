import 'package:flutter/material.dart';
import '../../services/database_service.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({Key? key}) : super(key: key);

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  List<Map<String, dynamic>> usuarios = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarUsuarios();
  }

  Future<void> _cargarUsuarios() async {
    try {
      final db = await DatabaseService.database;
      final resultado = await db.query('users');
      setState(() {
        usuarios = resultado;
        cargando = false;
      });
    } catch (e) {
      print('Error cargando usuarios: $e');
      setState(() => cargando = false);
    }
  }

  Future<void> _limpiarBaseDatos() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('⚠️ Advertencia'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar TODOS los usuarios?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado == true) {
      final db = await DatabaseService.database;
      await db.delete('users');
      await _cargarUsuarios();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Base de datos limpiada')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🐛 Panel de Debug'),
        backgroundColor: Colors.deepOrange,
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : usuarios.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No hay usuarios registrados'),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _cargarUsuarios,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Recargar'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _cargarUsuarios,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Recargar'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _limpiarBaseDatos,
                          icon: const Icon(Icons.delete),
                          label: const Text('Limpiar BD'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Total de usuarios: ${usuarios.length}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ...usuarios.asMap().entries.map((entry) {
                    final idx = entry.key + 1;
                    final user = entry.value;
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Usuario #$idx',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepOrange,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildField('ID', user['id'].toString()),
                            _buildField('Nombre', user['name']),
                            _buildField('Email', user['email']),
                            _buildField(
                              'Contraseña Hash',
                              user['password_hash'],
                            ),
                            _buildField('Edad', user['age'].toString()),
                            _buildField('Peso', '${user['weight']} kg'),
                            _buildField(
                              'Nivel Actividad',
                              user['activity_level'],
                            ),
                            _buildField(
                              'Meta diaria (ml)',
                              user['daily_goal_ml'].toString(),
                            ),
                            _buildField('Creado', user['created_at']),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
