# Acceso de Aprueba Web

El registro crea la identidad en Firebase Authentication y el perfil en Firestore con el mismo UID. Firebase almacena la contraseña. El acceso se verifica mediante su API REST; Aprueba emite access tokens de 15 minutos y refresh tokens de 30 días, con tipos y secretos separados. Al restablecer la contraseña, Firebase invalida sesiones anteriores y la API comprueba la fecha de revocación en cada validación de sesión.

## Desarrollo local

1. Configura `.env` con `FIREBASE_PROJECT_ID`, `FIRESTORE_EMULATOR_HOST`, `FIREBASE_AUTH_EMULATOR_HOST`, `JWT_SECRET` y `JWT_REFRESH_SECRET`. Ambos secretos deben ser aleatorios y distintos; usa al menos 32 bytes aleatorios por secreto.
2. Desde la carpeta hermana `database`, ejecuta `firebase emulators:start --only auth,firestore --project <tu-project-id>`. Usa el mismo proyecto que la API.
3. Desde `aprueba_api`, ejecuta `npm run dev`; desde `aprueba_student_web`, `npm run dev`.
4. Registra una cuenta y completa el onboarding. Para probar recuperación, solicita un enlace y consulta la consola del emulador de Auth. El emulador no envía correos reales; su enlace permite completar el restablecimiento. También puedes usar `/restablecer-contrasena?oobCode=...` en la web con el código generado.

## Firebase real

Habilita Email/Password en Firebase Authentication. Configura `FIREBASE_WEB_API_KEY` y las credenciales Admin del proyecto; elimina las variables de emulador y establece `NODE_ENV=production`. Configura la plantilla de recuperación en Firebase. Por defecto Firebase muestra su página alojada para cambiar la contraseña. Para usar la pantalla de Aprueba, configura como URL de acción `https://<tu-web>/restablecer-contrasena`; Firebase añade `oobCode` al enlace. No se necesita un servicio SMTP propio.

Configura `VITE_API_BASE_URL` en la web si la API no está en `http://localhost:4000/api/v1`. Se requiere HTTPS para publicar.

## Cuentas anteriores

Los perfiles creados por el código anterior carecen de contraseña: no se pueden validar las contraseñas que antes se ingresaron, ya que nunca se almacenaron. Recuperar contraseña crea una identidad sin contraseña con el UID existente y permite establecerla únicamente mediante acceso al correo. No se entrega el código de recuperación desde la API. Si existen perfiles duplicados con el mismo correo, la recuperación no selecciona arbitrariamente uno: deben reconciliarse antes. Los tokens antiguos se rechazan; se requiere volver a iniciar sesión.

## Pruebas

`npm test` ejecuta regresiones aisladas sin datos ni cuentas reales. `npm run test:emulator` ejecuta el flujo completo contra emuladores; exige `AUTH_TEST_PROJECT_ID` que empiece con `demo-` y usa solamente cuentas de prueba creadas durante la ejecución.

En `aprueba_student_web`, `npm test` verifica renovación concurrente, rechazo de credenciales, fallo transitorio de red y cierre de sesión durante una renovación. Las rutas de recuperación son `/recuperar-contrasena` y `/restablecer-contrasena`. El onboarding se exige tanto en la navegación web como en los endpoints funcionales de la API.

## Protección progresiva del inicio de sesión

Desde la revisión del 2 de diciembre de 2026, los fallos se registran por correo normalizado en una ventana de 30 minutos.

| Fallos | Espera |
|---|---|
| 1 a 4 | Sin espera adicional |
| 5 | 30 segundos |
| 6 | 1 minuto |
| 7 | 2 minutos |
| 8 | 5 minutos |
| 9 y siguientes | 15 minutos |

Las peticiones durante la espera no verifican la contraseña, no suman fallos y no prolongan el bloqueo. Una espera activa se respeta aunque termine la ventana de 30 minutos. Una vez vencidas ambas, comienza una nueva ventana. Un acceso correcto reinicia el contador.

Los contadores se guardan mediante transacciones en la colección privada `loginAttempts`, con identificadores SHA-256 del correo normalizado. Sobreviven a reinicios de la API. Una reserva de 45 segundos serializa la comprobación por correo; las peticiones simultáneas reciben una espera breve de 1 segundo. Las reservas caducan si una petición se interrumpe y los resultados antiguos no sobrescriben los de una petición posterior. Los errores de infraestructura no cuentan como contraseñas incorrectas.

En producción se permiten además 60 peticiones fallidas por IP cada 15 minutos. Los accesos correctos no consumen ese presupuesto. Este límite por IP reside en la memoria del proceso; el progresivo por correo reside en Firestore. Firebase conserva sus propias protecciones adicionales.

La API responde HTTP 429 con `Retry-After` y `error.details.retryAfterSeconds`. El código del bloqueo por correo es `AUTH_LOGIN_COOLDOWN`, y el del límite por IP es `AUTH_RATE_LIMITED`. Web y móvil muestran una cuenta atrás y deshabilitan el envío. La API aplica la espera aunque se recargue la página, se cierre la aplicación o se modifique el reloj local.

La recuperación de contraseña permanece disponible con su límite independiente. Solicitar un correo no borra los fallos. Completar un restablecimiento válido a través de `/auth/reset-password` elimina el bloqueo del correo confirmado por Firebase. La página alojada de Firebase no pasa por ese endpoint y en ese caso se respeta la espera restante.

Los fallos no deshabilitan permanentemente la cuenta ni fuerzan un cambio de contraseña. Los mismos mensajes y límites se aplican a correos inexistentes. Las reglas globales de Firestore deniegan acceso directo desde clientes a esta colección.

El campo `expiresAt` permite habilitar limpieza TTL en Firestore. La validez de los bloqueos se calcula con fechas del servidor y no depende de esa limpieza.

### Pruebas

- `npm test` incluye las regresiones de los límites por IP.
- `npm run test:login-security:emulator` verifica progresión, persistencia, concurrencia, caducidad de reservas, expiración de ventana y respuesta de espera.
- `npm run test:emulator` incluye cinco contraseñas incorrectas, bloqueo, recuperación y acceso con la contraseña nueva.
- GitHub Actions ejecuta ambos grupos en el proyecto aislado de emuladores.

Las pruebas requieren `AUTH_TEST_PROJECT_ID` con prefijo `demo-`, Firestore en `127.0.0.1:8080` y Auth en `127.0.0.1:9099`. Se utilizan cuentas ficticias.

Referencia de diseño: [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html).
