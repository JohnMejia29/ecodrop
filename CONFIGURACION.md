# 🌍 Guía de Configuración - EcoDrop

## 📋 Requisitos Previos

- Flutter SDK 3.x o superior
- Android Studio o VS Code con extensión Flutter
- Dispositivo físico o emulador Android/iOS
- Cuenta de Google Cloud

## 🗂️ Estructura del Proyecto

```
lib/
├── main.dart                       # Entry point + navegación
├── theme/
│   └── app_theme.dart              # Colores, tipografía, estilos
├── models/
│   └── models.dart                 # UserModel, HydrationLog, EcoPoint, Achievement
├── services/
│   ├── database_service.dart       # SQLite (sqflite)
│   ├── auth_service.dart           # Login, registro, sesión
│   └── notification_service.dart   # Recordatorios locales
├── providers/
│   └── providers.dart              # AuthProvider, HydrationProvider, AchievementsProvider
└── screens/
    ├── auth/
    │   └── auth_screens.dart       # LoginScreen, RegisterScreen
    ├── dashboard/
    │   └── dashboard_screen.dart   # Pantalla principal con progreso
    ├── history/
    │   └── history_screen.dart     # Historial + gráficos
    ├── map/
    │   └── map_screen.dart         # Mapa Google Maps + eco puntos
    └── achievements/
        └── achievements_screen.dart # Logros y gamificación
```

## 🚀 Pasos de Configuración

### 1. Instalar Dependencias

```bash
flutter pub get
```

### 2. Configurar Google Maps - ANDROID

#### 2.1 Obtener API Key

1. Ve a [Google Cloud Console](https://console.cloud.google.com/)
2. Crea un proyecto nuevo o selecciona uno existente
3. Habilita las siguientes APIs:
   - Maps SDK for Android
   - Maps SDK for iOS
   - Places API
4. Ve a "Credenciales" → "Crear credenciales" → "Clave de API"
5. Copia tu API Key

#### 2.2 Configurar Android

Edita `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    
    <application>
        <!-- Agrega esto dentro de <application> -->
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="TU_API_KEY_AQUI"/>
        
        <!-- Tus otras actividades -->
    </application>
</manifest>
```

#### 2.3 Configurar Gradle (si es necesario)

Abre `android/app/build.gradle.kts` y verifica que tengas:

```gradle
android {
    compileSdkVersion 33
    
    defaultConfig {
        applicationId "com.example.ecodrop"
        minSdkVersion 21
        targetSdkVersion 33
    }
}
```

### 3. Configurar Google Maps - iOS

#### 3.1 Actualizar AppDelegate.swift

Edita `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("TU_API_KEY_AQUI")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

#### 3.2 Actualizar Info.plist

Edita `ios/Runner/Info.plist` y agrega:

```xml
<dict>
    <!-- Permisos de ubicación -->
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>EcoDrop necesita tu ubicación para mostrar puntos de recarga cercanos</string>
    
    <key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
    <string>EcoDrop necesita tu ubicación para mostrar puntos de recarga cercanos</string>
</dict>
```

### 4. Configurar Permisos de Ubicación

#### Android (ya está en AndroidManifest.xml)

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

#### iOS (ya está en Info.plist)

Ver paso 3.2

### 5. Crear Carpetas de Assets

```bash
mkdir -p assets/images
mkdir -p assets/lottie
```

### 6. Ejecutar la Aplicación

```bash
flutter run
```

## 📱 Funcionalidades Principales

### ✅ Implementadas

- ✅ Autenticación (Login/Registro)
- ✅ Dashboard con progreso circular
- ✅ Registro rápido de agua (150ml, 250ml, 350ml, 500ml)
- ✅ Cantidad personalizada de agua
- ✅ Historial con gráficos (fl_chart)
- ✅ Mapa de puntos eco (geolocator)
- ✅ Sistema de logros
- ✅ Notificaciones locales
- ✅ Base de datos SQLite
- ✅ Persistencia con shared_preferences

### 🔄 Próximos Pasos (V2)

- [ ] Integración Bluetooth con sensores
- [ ] Backend con API REST (Node.js + PostgreSQL)
- [ ] Sincronización en la nube
- [ ] Sistema de suscripción Premium
- [ ] Comunidad y retos entre usuarios
- [ ] Modo oscuro

## 🐛 Solución de Problemas

### Google Maps no aparece

1. Verifica que tu API Key sea correcta
2. Asegúrate de haber habilitado "Maps SDK for Android" y "Maps SDK for iOS"
3. En Android, verifica que la firma de la aplicación sea la correcta
4. Limpia el cache: `flutter clean && flutter pub get`

### Permisos de ubicación no funcionan

1. Verifica que AndroidManifest.xml tenga los permisos
2. En iOS, verifica Info.plist
3. En Android 6.0+, los permisos se solicitan en tiempo de ejecución
4. Acepta los permisos cuando la app los solicite

### Error de compilación

```bash
flutter clean
flutter pub get
flutter run
```

## 📊 Stack Tecnológico

| Tecnología | Uso |
|---|---|
| Flutter 3.x | Framework principal |
| Provider 6 | State management |
| sqflite | Base de datos local SQLite |
| shared_preferences | Sesión de usuario |
| fl_chart | Gráficos de historial |
| google_maps_flutter | Mapa interactivo |
| geolocator | GPS y distancias |
| flutter_local_notifications | Recordatorios |
| percent_indicator | Barras de progreso |
| crypto | Hash de contraseñas |

## 📝 Notas Importantes

- La app usa SQLite para almacenamiento local
- Las contraseñas se hashean con SHA-256 (crypto)
- Los puntos eco están pre-cargados en la BD
- Para agregar más puntos eco, edita `_insertDefaultEcoPoints()` en `database_service.dart`
- Los logros se verifican automáticamente según el progreso del usuario

## 🎨 Colores de Tema

- Primario: `#00B4DB` (Azul)
- Acento: `#0083B0` (Azul oscuro)
- Éxito: `#4CAF50` (Verde)
- Error: `#F44336` (Rojo)

## 📞 Contacto y Referencias

- [Google Maps API Documentation](https://developers.google.com/maps)
- [Flutter Documentation](https://flutter.dev/docs)
- [SQLite in Flutter](https://flutter.dev/docs/development/data-and-backend/sqlite)
