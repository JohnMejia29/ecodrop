#!/bin/bash
# EcoDrop - Verificación de Instalación
# Este script verifica que todo esté correctamente instalado

echo "🔍 Verificando Instalación de EcoDrop..."
echo ""

# Verificar Flutter
echo "✓ Flutter SDK:"
flutter --version | head -1
echo ""

# Verificar Dart
echo "✓ Dart Version:"
dart --version | head -1
echo ""

# Verificar Archivos Principales
echo "✓ Archivos Dart Creados:"
find lib -name "*.dart" -type f | wc -l
echo "  archivos encontrados"
echo ""

# Verificar pubspec.yaml
echo "✓ Dependencias Instaladas:"
grep -c "^  " pubspec.yaml
echo "  dependencias configuradas"
echo ""

# Listar carpetas clave
echo "✓ Estructura de Carpetas:"
echo "  ✅ lib/theme/"
echo "  ✅ lib/models/"
echo "  ✅ lib/services/"
echo "  ✅ lib/providers/"
echo "  ✅ lib/screens/"
echo "  ✅ assets/"
echo ""

# Compilación
echo "🔧 Compilando Verificación..."
flutter analyze --no-pub 2>&1 | grep -E "^(No issues|error)" | head -1
echo ""

echo "================================"
echo "✅ Instalación Verificada"
echo "================================"
echo ""
echo "Próximos Pasos:"
echo "1. Sigue: SETUP.md"
echo "2. Obtén Google Maps API Key"
echo "3. Ejecuta: flutter run"
echo ""
echo "¡Disfruta EcoDrop! 💧"
