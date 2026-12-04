# Correcciones del informe Web_Aprueba — versión 1.3.10

Fecha: 3 de diciembre de 2026. Versión Android: 1.3.10, código 202612031.

## Comportamiento corregido

- Plan de estudio y Ajustes muestran una confirmación flotante durante 4,2 segundos, con cierre manual y adaptación a tema/idioma. Los errores permanecen visibles para permitir su resolución.
- Práctica coloca dificultad y materia en la cabecera del ítem. La medalla ganada aparece durante 2,2 segundos; se retiró la promesa de recompensa repetida en esa cabecera. Android conserva su aviso temporal y elimina la tarjeta duplicada de recompensa del resultado.
- Los botones para completar datos y consultar planes mantienen separación y se distribuyen en pantallas estrechas.
- Edad en el alta web tiene etiqueta asociada, ancho completo, estilo y foco visibles; se mantienen los límites de 10 a 99 años.
- El canje de medallas conserva el tipo de resultado y el nivel recibido; su texto se calcula en el idioma actual, incluso si se cambia de idioma después de canjear.
- PayPal vuelve a la pestaña original mediante mensaje o evento de almacenamiento local. El segundo mecanismo funciona aunque el proveedor haya separado window.opener. La ventana de retorno cierra, en lugar de cargar el panel completo dentro de ella. Una salida de PayPal no se presenta por sí sola como pago fallido.
- La comprobación automática de PayPal se mantiene hasta 15 minutos y se repite al recuperar el foco; una actualización manual también puede confirmar el panel. Android mantiene la consulta al reanudar la app y amplía la espera. La activación requiere el estado ACTIVE y el acceso vigente devueltos por el servidor: los mensajes del navegador solo solicitan consultar ese estado.

## Orden de alternativas

El banco conserva sus respuestas fuente. En el banco local, 399 de 423 reactivos M1 tenían A como identificador correcto y 241 de 256 en M2. Esto producía una pista sistemática al mostrar las alternativas siempre en el orden de origen.

La API presenta las alternativas de práctica en un orden seudoaleatorio estable por estudiante y contenido. Cada opción incluye `id` para la corrección y `label` para la letra visible. Web y Flutter muestran `label`, pero envían `id`. No cambian la clave correcta, el texto de la opción elegida ni la identidad del contenido, y no se reinician cuotas, respuestas ni medallas. Las respuestas repetidas siguen devolviendo el primer resultado sin premio adicional.

Se conserva el orden en preguntas o explicaciones que remiten a alternativas concretas o a todas/ninguna de las anteriores. El cambio afecta la práctica, incluidos los ítems similares; no reordena facsímiles ni duelos existentes. Los clientes anteriores siguen recibiendo los identificadores compatibles, pero requieren actualización para mostrar las nuevas etiquetas correlativas.

En una comprobación con identidad de prueba, las posiciones correctas visibles M1 quedaron A=77, B=104, C=96, D=81, E=65; M2 A=55, B=63, C=55, D=51, E=32. No se fuerza una distribución idéntica ni se afirma calibración psicométrica.

## Validación

- API: 80 pruebas unitarias aprobadas.
- Web: 21 pruebas aprobadas; compilación de producción correcta.
- Flutter: análisis sin incidencias y 69 pruebas aprobadas; compilaciones web y APK correctas.
- Firebase emulado: 11 pruebas aprobadas de práctica y PayPal. Incluyen corrección con letras visibles diferentes del identificador, cuota, concurrencia, una sola recompensa por pregunta y estados de pago verificados.
- Integraciones adicionales: 10 pruebas sociales y 24 de Arena/facsímiles aprobadas. Se actualizó la expectativa antigua que consideraba Lectora deshabilitada en Arena; el límite diario se aplica a todas las pruebas habilitadas.
- Auditorías de dependencias API/web sin vulnerabilidades y ESLint web sin errores. Se actualizaron websocket-driver y websocket-extensions en API, y React Router y cross-spawn en web.
- Chrome: guardado y desaparición de avisos, cierre manual, selección/corrección y bloqueo posterior, separación de botones, cambio de idioma después del canje, campo Edad y pantallas claras/oscuras de ancho móvil. No se observaron errores JavaScript en ese recorrido.
- Chrome con proveedor simulado y window.opener eliminado: el retorno cierra la ventana de pago y el panel original confirma la suscripción después de consultar la respuesta autenticada del servidor.
- APK: versión y código verificados; firma válida con el certificado de desarrollo existente. SHA-256: ca1863823c2f6b18125f8532e13eb985927c1d05d10806ae0373aabf444f3cac.

No se realizó una nueva compra contra el proveedor PayPal durante esta revisión, ni instalación en un teléfono físico. Los casos de pago citados utilizaron respuestas simuladas y emuladores; PayPal continúa en Sandbox. El enlace público y los hashes del contenido se comprueban tras el despliegue.

## Descargas y acceso

- [APK 1.3.10](https://aprueba.shamiiplay.com/descargas/Aprueba-1.3.10.apk)
- [Web](https://aprueba.shamiiplay.com/)
- [Interfaz móvil web](https://aprueba.shamiiplay.com/movil/)

El despliegue conserva las versiones anteriores de APK y un respaldo de la API y web sustituidas. No se modifica el banco de producción ni se ejecuta una migración de datos.

La comprobación de correspondencia detectó cuatro archivos previos de comentarios y solicitudes de revisión aún no sincronizados en la VPS. Se publicaron después de las pruebas sociales; los ocho archivos fuente API de esta versión coinciden con Git. Los HTML de arranque y retorno de pago incluyen referencias versionadas para evitar scripts antiguos en caché.
