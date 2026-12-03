# aprueba_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


## Espera por intentos de acceso

Al fallar cinco veces la contraseña, el inicio de sesión muestra una espera de 30 segundos. Los nuevos fallos aumentan la espera hasta 15 minutos. El servidor conserva el bloqueo aunque se cierre la aplicación. La opción de recuperar contraseña permanece disponible. La política completa y las pruebas se describen en [AUTH_SETUP](../aprueba_api/AUTH_SETUP.md#protección-progresiva-del-inicio-de-sesión).
