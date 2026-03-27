# ⚡ Inicio Rápido - EcoDrop

## En 5 Minutos

### 1️⃣ Instalar Dependencias
```bash
flutter pub get
```

### 2️⃣ Obtener Google Maps API Key
Sigue estas instrucciones (toma ~5 minutos):
- Ve a [Google Cloud Console](https://console.cloud.google.com/)
- Crea proyecto: "_Proyecto nuevo_ → _EcoDrop_"
- Busca y habilita: "Maps SDK for Android" + "Maps SDK for iOS"
- Ve a Credenciales → "Crear credenciales" → "Clave API"
- Copia tu API Key

### 3️⃣ Configurar API Key

**Android:**
```bash
# Edita: android/app/src/main/AndroidManifest.xml
# Dentro de <application> agrega:
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="TU_API_KEY_AQUI"/>
```

**iOS:**
```bash
# Edita: ios/Runner/AppDelegate.swift
# Busca: GMSServices.provideAPIKey("")
# Reemplaza: GMSServices.provideAPIKey("TU_API_KEY_AQUI")
```

### 4️⃣ Ejecutar la App

```bash
# En Android
flutter run

# O en iOS (macOS)
flutter run -d iphone
```

### 5️⃣ Probar

✅ Deberías ver la pantalla de Login
✅ Registrate con email/contraseña
✅ Deberías ver el Dashboard
✅ ¡Disfruta! 💧

---

## 🚨 Si Tienes Problemas

### Error en Android
```bash
flutter clean
flutter pub get
flutter run
```

### Error en iOS
```bash
cd ios && pod install && cd ..
flutter run -d iphone
```

### Google Maps no aparece
- ✅ Verifica que tu API Key sea correcta
- ✅ Espera 5-10 minutos después de crear la key
- ✅ Limpia el app y reconstruye

---

## 📖 Documentación Completa

- [SETUP.md](SETUP.md) - Guía detallada de configuración
- [CONFIGURACION.md](CONFIGURACION.md) - Configuración avanzada
- [README.md](README.md) - Descripción general

---

## 🎯 Funcionalidades

✅ Autenticación  
✅ Dashboard con progreso  
✅ Registro de agua  
✅ Historial y gráficos  
✅ Mapa con puntos eco  
✅ Sistema de logros  
✅ Notificaciones  

---

**¡Primera ejecución completada! 🎉**

Próximo paso: Personaliza los colores en `lib/theme/app_theme.dart`
