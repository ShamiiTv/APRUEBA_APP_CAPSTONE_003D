# Retorno de PayPal y detalle de grupos — 6 de diciembre de 2026

Entrega: Aprueba 1.3.14+202612062. Incluye las correcciones de selección de materia/dificultad, Cancelar, selector de tema y separación entre Cancelar/Eliminar documentadas en `CORRECCIONES_2026-12-06.md`.

## Retorno de PayPal

El retorno anterior era genérico. Cuando PayPal abría otra pestaña o perdía la referencia a la ventana de origen, el enlace llevaba a una ruta web protegida. En Android ese navegador no tiene la sesión privada de la APK, por lo que aparecía otro login de Aprueba.

Ahora el cliente comunica un destino cerrado: web, móvil web o Android. La API genera las dos direcciones de retorno desde el dominio configurado. No acepta direcciones arbitrarias enviadas por el alumno.

- En web se conserva un identificador del checkout en la dirección de retorno. Esto permite avisar a la ventana original aunque se pierdan `window.opener` y el almacenamiento de la pestaña que vuelve. El botón regresa a la ventana original; no abre otro login protegido.
- En Android el retorno ofrece un enlace dirigido al paquete instalado de Aprueba y a su pantalla de suscripción. Se intenta abrirlo automáticamente; si el navegador exige un gesto del usuario, el botón «Volver a la app Aprueba» permanece disponible. La sesión de la APK no se copia al navegador.
- Volver desde PayPal, abrir un enlace o recibir una notificación de ventana **no activa un plan**. La API sigue verificando suscripción, titular, pago completado, moneda, importe y período. La correlación de ventana no es una credencial.
- Los clientes anteriores siguen siendo admitidos: el destino por defecto es web. Los pagos que ya estaban pendientes pueden conservar la dirección de retorno creada antes de esta actualización; su estado se sigue consultando desde Aprueba.
- El inicio de sesión propio de PayPal puede seguir siendo necesario para autorizar la suscripción. El cambio evita pedir otra sesión de Aprueba en la ventana de retorno.

## Diseño de grupos

Se conservan datos, permisos y operaciones del grupo. Cambia su presentación:

- Cabecera con nombre, materia, cantidad de integrantes y privacidad.
- Botones superiores separados y con jerarquía secundaria.
- Invitación en una tarjeta destacada. El código completo se puede copiar y desplegar sin ocupar permanentemente toda la vista. Si falla el portapapeles, el código se despliega para seleccionarlo.
- Tres tarjetas de métricas: aciertos del grupo, resultado personal y cantidad de primeras respuestas.
- Integrantes con iniciales y rol visible. En pantalla estrecha se presentan como tarjetas.
- Salida del grupo separada de la acción principal y con contraste comprobado en ambos temas.
- Se mantiene la aclaración: los datos incluyen práctica anterior al ingreso y no representan un puntaje PAES.

La comprobación visual detectó además que el primer cambio de tema desde la cabecera no se aplicaba cuando el navegador usaba «Sistema». Se corrigió para aplicar la elección explícita después de guardarla, siguiendo el comportamiento existente de Ajustes.

## Evidencias

| Capa | Resultado |
| --- | ---: |
| API, tests unitarios | 83/83 |
| Web, tests unitarios | 25/25 |
| Flutter | 78/78 |
| Firebase Auth/Firestore emulados, 13 suites | 90/90 |
| Total automatizado | 276/276 |

ESLint y Flutter analyze finalizaron sin incidencias. Se compilaron React, Flutter web y APK release.

En un navegador con la aplicación real y API aislada se abrió un proveedor simulado, se regresó en una pestaña sin opener ni almacenamiento previo y se verificó que la ventana original seguía autenticada. El retorno solo no activó el plan; una confirmación de pago del proveedor simulado sí lo activó mediante la comprobación del servidor.

Grupos se recorrió en ocho combinaciones: español/inglés, claro/oscuro y 1440/390 px. Se comprobaron los valores efectivos de idioma y tema, ausencia de desbordamiento horizontal, tres integrantes, copia íntegra de invitación/código, actualización de datos y cancelación de salida sin perder la membresía. No hubo errores de JavaScript. No hubo fallos de contraste en los elementos medibles del recorrido; no es una certificación de accesibilidad ni incluye todos los gradientes.

En Android API 35 emulado se instaló el APK release y se abrió el enlace de retorno con la aplicación cerrada y abierta. Se comprobó que resuelve a MainActivity, conserva el proceso al regresar y sigue pidiendo autenticación cuando no existe sesión. Esa prueba no equivale a una compra autenticada completa en un teléfono físico.

Los casos con escritura usaron cuentas desechables y Firebase Emulator. El proveedor de pago del recorrido automatizado fue simulado: **no se hicieron cobros reales ni una compra manual nueva en PayPal Sandbox**. Se requiere la comprobación final del recorrido con la cuenta de prueba de PayPal en el teléfono del equipo, especialmente cuando el navegador exige tocar el enlace para regresar a la APK.

## Referencias técnicas

- [PayPal: integración de suscripciones](https://developer.paypal.com/platforms/subscriptions/integrate/).
- [Flutter: navegación con enlaces profundos](https://docs.flutter.dev/ui/navigation/deep-linking).
- [Android: creación de enlaces a la aplicación](https://developer.android.com/training/app-links/create-deeplinks).

Los JSON, capturas y totales guardados junto a este informe corresponden a datos de prueba. No incluyen claves, tokens de alumnos ni invitaciones reales de grupos.

El recorrido de navegador se conserva en `aprueba_student_web/test/checkoutGroups.browser.mjs`. Requiere emuladores de Firebase con un proyecto `demo-*`, puertos 4000/5179 libres, Chrome y `PLAYWRIGHT_MODULE` apuntando a Playwright. El script rechaza proyectos que no sean de demostración.
