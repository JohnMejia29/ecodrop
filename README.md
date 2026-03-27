# EcoDrop 💧

App móvil Flutter para hidratación inteligente y sostenible. Registra tu consumo de agua diario, alcanza tus metas y contribuye al cuidado del medio ambiente.

## ✨ Características Principales

### 🎯 Dashboard Inteligente
- Progreso circular en tiempo real de tu meta diaria de hidratación
- Registro rápido de agua (150ml, 250ml, 350ml, 500ml)
- Cantidad personalizada
- Mensajes motivacionales personalizados
- Estadísticas diarias, semanales y mensuales

### 📊 Historial y Análisis
- Gráfico semanal interactivo (FL Chart)
- Registros detallados de consumo
- Estadísticas de promedio semanal
- Contador de botellas plásticas ahorradas

### 🗺️ Mapa Eco Puntos
- Ubicación GPS en tiempo real
- Puntos de recarga de agua cercanos
- Puntos de reciclaje
- Distancia calculada automáticamente
- Integración con Google Maps

### 🏆 Sistema de Logros
- 7 logros personalizados
- Desbloques automáticos según progreso
- Sistema de gamificación
- Motivación e incentivos

## 🛠️ Stack Tecnológico

| Tecnología | Versión | Uso |
|---|---|---|
| Flutter | 3.x | Framework principal |
| Dart | 3.x | Lenguaje de programación |
| Provider | 6.0 | State Management |
| SQLite | - | Base de datos local |
| Google Maps | 2.5 | Geolocalización |
| fl_chart | 0.63 | Gráficos |

## 📁 Estructura del Proyecto

```
lib/
├── main.dart
├── theme/
│   └── app_theme.dart
├── models/
│   └── models.dart
├── services/
│   ├── database_service.dart
│   ├── auth_service.dart
│   └── notification_service.dart
├── providers/
│   └── providers.dart
└── screens/
    ├── auth/
    │   └── auth_screens.dart
    ├── dashboard/
    │   └── dashboard_screen.dart
    ├── history/
    │   └── history_screen.dart
    ├── map/
    │   └── map_screen.dart
    └── achievements/
        └── achievements_screen.dart
```

## 🚀 Instalación Rápida

### 1. Requisitos
- Flutter SDK 3.x
- Android Studio o VS Code
- Google Maps API Key

### 2. Clonar y Instalar
```bash
git clone https://github.com/tu-usuario/ecodrop.git
cd ecodrop
flutter pub get
```

### 3. Configurar Google Maps (⚠️ IMPORTANTE)

**Android:** Edita `android/app/src/main/AndroidManifest.xml`
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="TU_API_KEY_AQUI"/>
```

**iOS:** Edita `ios/Runner/AppDelegate.swift`
```swift
GMSServices.provideAPIKey("TU_API_KEY_AQUI")
```

Ver [CONFIGURACION.md](CONFIGURACION.md) para instrucciones detalladas.

### 4. Ejecutar
```bash
flutter run
```

## 🎮 Uso

1. **Registrarse o Iniciar Sesión**
2. **Registrar Agua** - Usa los botones rápidos o cantidad personalizada
3. **Ver Progreso** - Dashboard en tiempo real
4. **Explorar Mapas** - Encuentra puntos eco cercanos
5. **Ganar Logros** - Completa desafíos

## 📊 Principales Módulos

### `main.dart` - Punto de Entrada
- Configuración de rutas y navegación
- Inicialización de Providers
- Manejo de autenticación

### `theme/app_theme.dart` - Diseño
- Paleta de colores
- Tipografía
- Estilos globales

### `models/models.dart` - Estructura de Datos
- `UserModel` - Información de usuario
- `HydrationLog` - Registro de consumo
- `EcoPoint` - Puntos ecológicos
- `Achievement` - Logros

### `services/` - Lógica de Negocio
- `database_service.dart` - Operaciones SQLite
- `auth_service.dart` - Autenticación
- `notification_service.dart` - Notificaciones

### `providers/` - State Management
- `AuthProvider` - Estado de autenticación
- `HydrationProvider` - Estado de hidratación
- `AchievementsProvider` - Estado de logros

### `screens/` - Interfaz de Usuario
- `auth/` - Login y Registro
- `dashboard/` - Pantalla principal
- `history/` - Historial y gráficos
- `map/` - Mapa con puntos eco
- `achievements/` - Sistema de logros

## 🔐 Seguridad

- Contraseñas hasheadas con SHA-256
- Base de datos local SQLite
- Sesiones persistentes
- Sin almacenamiento en texto plano

## 🐛 Troubleshooting

```bash
# Problemas de compilación
flutter clean
flutter pub get
flutter run

# Regenerar archivos
flutter pub get
```

## 📈 Próximas Versiones

- [ ] Bluetooth con sensores
- [ ] Sincronización en la nube
- [ ] Premium Features
- [ ] Retos comunitarios
- [ ] Modo oscuro

## 📞 Contacto

- 📧 Email: [tu-email@example.com]
- 🐙 GitHub: [@tu-usuario]

## 📄 Licencia

MIT License - Libre para usar y modificar

---

**¡Únete a la revolución de la hidratación sostenible! 💧♻️**
