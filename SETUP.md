# 🚀 Setup Guía Paso a Paso - EcoDrop

## 📋 Tabla de Contenidos
1. [Requisitos Previos](#requisitos-previos)
2. [Instalación Inicial](#instalación-inicial)
3. [Configurar Google Maps](#configurar-google-maps)
4. [Configurar Android](#configurar-android)
5. [Configurar iOS](#configurar-ios)
6. [Probar la Aplicación](#probar-la-aplicación)

---

## 📦 Requisitos Previos

### Software Necesario
- **Flutter SDK**: Version 3.10.3 o superior
  - [Descargar Flutter](https://flutter.dev/docs/get-started/install)
- **Android Studio**: Para desarrollo Android
  - [Descargar Android Studio](https://developer.android.com/studio)
- **Xcode**: Para desarrollo iOS (macOS)
  - Descargar desde App Store
- **Git**: Para clonar repositorios
  - [Descargar Git](https://git-scm.com)

### Verificar Instalación
```bash
flutter --version
dart --version
android studio --version
```

### Dependencias del Sistema
- Java 11 o superior (para Android)
- Emulador Android o dispositivo físico
- iOS Simulator o dispositivo físico

---

## ⚙️ Instalación Inicial

### Paso 1: Clonar el Repositorio
```bash
git clone https://github.com/tu-usuario/ecodrop.git
cd ecodrop
```

### Paso 2: Instalar Dependencias Flutter
```bash
flutter pub get
```

### Paso 3: Actualizar Flutter
```bash
flutter upgrade
```

### Paso 4: Limpiar Cache (Si tienes problemas)
```bash
flutter clean
flutter pub get
```

---

## 🗺️ Configurar Google Maps

### Paso 1: Crear Proyecto en Google Cloud

1. Ve a [Google Cloud Console](https://console.cloud.google.com/)
2. Si no tienes cuenta, créala (necesitas tarjeta de crédito pero es gratis con límites)
3. Crea un nuevo proyecto:
   - Click en selector de proyecto (arriba)
   - Click "NEW PROJECT"
   - Nombre: "EcoDrop"
   - Click "CREATE"

### Paso 2: Habilitar APIs Necesarias

1. En la barra de búsqueda, busca "Maps SDK for Android"
2. Click en el resultado
3. Click "ENABLE"
4. Repite para "Maps SDK for iOS"
5. Repite para "Places API" (opcional pero recomendado)

### Paso 3: Crear API Key

1. Ve a "Credenciales" en el panel izquierdo
2. Click "CREATE CREDENTIALS" > "API Key"
3. Se generará una API Key (ej: `AIzaSyD_...`)
4. **Guarda esto en un lugar seguro** ⚠️

### Paso 4: Restringir tu API Key (Recomendado)

1. En la página de Credenciales, haz click en tu API Key
2. Ve a "Application restrictions"
3. Selecciona:
   - Android apps
   - iOS apps
4. En "Key restrictions", selecciona "Maps SDK"
5. Click "SAVE"

---

## 🤖 Configurar Android

### Opción 1: Automático

```bash
flutter pub add google_maps_flutter
```

### Opción 2: Manual - AndroidManifest.xml

Abre: `android/app/src/main/AndroidManifest.xml`

Busca `<application>` y **adentro** agrega:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="AIzaSyD_..."/>
```

Reemplaza `AIzaSyD_...` con tu API Key real.

También asegúrate que tengas estos permisos (antes de `</manifest>`):
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
```

### Configuración build.gradle (si es necesario)

Abre: `android/app/build.gradle.kts`

Verifica que tengas:
```gradle
android {
    compileSdkVersion 33
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 33
    }
}
```

---

## 🍎 Configurar iOS

### Paso 1: Editar AppDelegate.swift

Abre: `ios/Runner/AppDelegate.swift`

Reemplaza el contenido con:
```swift
import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("AIzaSyD_...")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

Reemplaza `AIzaSyD_...` con tu API Key real.

### Paso 2: Editar Info.plist

Abre: `ios/Runner/Info.plist`

Dentro de `<dict>` agrega:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>EcoDrop necesita tu ubicación para mostrar puntos de recarga cercanos</string>

<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>EcoDrop necesita tu ubicación para mostrar puntos de recarga cercanos</string>
```

### Paso 3: Actualizar Pods (iOS)

```bash
cd ios
pod repo update
pod install
cd ..
```

---

## 🧪 Probar la Aplicación

### Paso 1: Verificar Errores

```bash
flutter analyze
```

Deberías ver `No issues found!`

### Paso 2: Crear Configuración Debug

```bash
flutter create . --platforms=android,ios
```

### Paso 3: Ejecutar en Android

**En Emulador:**
```bash
flutter emulators --launch Nexus_5X_API_30
flutter run
```

**En Dispositivo Físico:**
```bash
flutter devices  # Verifica que tu dispositivo aparezca
flutter run -d <device-id>
```

### Paso 4: Ejecutar en iOS

**En Simulador:**
```bash
open -a Simulator
flutter run -d iPhone
```

**En Dispositivo Físico:**
```bash
flutter run -d ios
```

### Paso 5: Probar Funcionalidades

1. **Pantalla de Login**
   - Completa el registro con email y contraseña
   - Deberías ver el Dashboard

2. **Dashboard**
   - Haz click en los botones de agua (150ml, 250ml, etc.)
   - Verifica que el progreso se actualice
   - Prueba la cantidad personalizada

3. **Historial**
   - Ve a la pestaña "Historial"
   - Deberías ver un gráfico semanal
   - Verifica los registros recientes

4. **Mapa** ⚠️ (Si incluyes Google Maps más tarde)
   - Ve a la pestaña "Mapa"
   - Deberías ver los puntos eco
   - Verifica que se muestre tu ubicación

5. **Logros**
   - Ve a la pestaña "Logros"
   - Completa acciones para desbloquear logros

---

## 🐛 Solución de Problemas

### Error: "google_maps_flutter not found"
```bash
flutter pub get
flutter clean
flutter pub get
```

### Error: "API Key not valid"
- Verifica que tu API Key sea correcta
- Verifica que Google Maps APIs estén habilitadas
- Espera 5-10 minutos después de crear la key

### Error de Compilación en Android
```bash
android/gradlew clean  # O .\gradlew.bat clean en Windows
flutter clean
flutter pub get
flutter run
```

### Error de Compilación en iOS
```bash
cd ios
rm -rf Pods
rm Podfile.lock
pod install
cd ..
flutter run
```

### Permisos de Ubicación no Funcionan
**Android:**
- Ejecuta: `flutter run --release`
- Acepta permisos cuando se soliciten

**iOS:**
- Verifica Info.plist
- En Simulator: Settings > Privacy > Location

---

## 📱 Dispositivos Soportados

### Android
- Mínimo: API 21 (5.0)
- Recomendado: API 28 o superior

### iOS
- Mínimo: 11.0
- Recomendado: 14.0 o superior

---

## 🔑 Seguridad Importante

⚠️ **NUNCA comitas tu API Key en el repositorio!**

### Opción 1: Variables de Entorno
```bash
# .env (no lo subas a git)
GOOGLE_MAPS_API_KEY=AIzaSyD_...
```

### Opción 2: Archivo de Configuración Ignorado
```bash
# Crea android/key.properties (ignorado por git)
MAPS_API_KEY=AIzaSyD_...
```

---

## 📝 Checklist de Setup

- [ ] Flutter y Dart instalados
- [ ] Android Studio / Xcode instalados
- [ ] Proyecto clonado
- [ ] `flutter pub get` ejecutado
- [ ] Google Cloud Console account creada
- [ ] Google Maps API Key obtenida
- [ ] AndroidManifest.xml actualizado
- [ ] AppDelegate.swift actualizado (iOS)
- [ ] Info.plist actualizado (iOS)
- [ ] App compilada sin errores
- [ ] App ejecutada en emulador/dispositivo
- [ ] Funcionalidades probadas

---

## 🎉 ¡Listo!

Tu proyecto EcoDrop está configurado y listo para usar.

### Próximos Pasos
1. Personaliza los colores en `lib/theme/app_theme.dart`
2. Agrega más puntos eco en `lib/services/database_service.dart`
3. Configura notificaciones personalizadas
4. Prueba con datos reales

### Documentación Útil
- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Google Maps Documentation](https://developers.google.com/maps/documentation)
- [SQLite Documentation](https://www.sqlite.org/lang.html)

---

¿Problemas? Abre un issue en GitHub o contacta al desarrollador.

**¡Disfruta de EcoDrop! 💧**
