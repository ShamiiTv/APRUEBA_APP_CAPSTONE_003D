# Correcciones de práctica y diseño móvil — 6 de diciembre de 2026

Versión: 1.3.14+202612062. Se aplican a Android y Flutter web, que comparten el código corregido. La política de suscripciones no cambia. Los ajustes del retorno de PayPal y Grupos están en el informe complementario `PAYPAL_Y_GRUPOS_2026-12-06.md`.

## Problemas corregidos

- Cambiar materia o dificultad desde una práctica abierta no sustituía la pregunta hasta responderla. La pantalla solo atendía cambios de preguntas similares. Ahora atiende las tres selecciones, borra la alternativa y el resultado anteriores, reinicia el cronómetro y recarga de inmediato.
- Las cargas se identifican por solicitud. Una respuesta atrasada no puede sobrescribir la selección más reciente; tampoco un envío antiguo puede mostrar su resultado en la pregunta nueva.
- El acceso a niveles abre la materia de la pregunta actual. Durante el envío de una respuesta ese acceso se desactiva.
- El alumno gratuito podía ver niveles bloqueados sin un acceso para practicar la materia elegida. Se añadió «Practicar esta materia», con explicación de dificultad aleatoria, sin habilitar selección de niveles.
- «Cancelar» en edición y eliminación de comentarios ahora es un botón con borde, ancho completo y separación respecto de Guardar/Eliminar.
- Se eliminó la línea bajo el selector de tema en Ajustes.
- Se separaron Cancelar y Eliminar por 12 px en el diálogo de borrado de cuenta. Se comprobó en claro y oscuro con el espacio del teclado abierto.

## Reglas comprobadas

| Acceso a la materia | Elegir materia | Elegir dificultad | Respuestas |
| --- | --- | --- | --- |
| Gratuito | Sí | Aleatoria | Cuota gratuita correspondiente al perfil |
| Una prueba, $990 | Sí | Los tres niveles en la materia contratada | Ilimitadas en esa materia; las demás mantienen acceso gratuito |
| Todas las pruebas, $4.990 | Sí | Los tres niveles en todas | Ilimitadas |

El facsímil sigue requiriendo Acceso completo. Este cambio no amplía sus permisos al plan de una prueba.

## Validación

- **78/78 pruebas Flutter aprobadas**: las 72 anteriores más seis regresiones nuevas.
- Cuatro regresiones de selección: cambio de materia mediante el selector real de niveles sin responder, cambio solo de dificultad con limpieza y cronómetro, dos cargas que terminan en orden inverso y acceso gratuito a una materia sin elegir dificultad.
- Dos regresiones del diálogo: claro y oscuro, ancho de 390 px y espacio de teclado de 280 px. Cancelar no guarda el borrador y tiene el mismo ancho que Guardar, con altura mínima de 48 px.
- Flutter analyze sin incidencias.
- Compilaciones release de Flutter web y APK realizadas.
- Navegador con Flutter compilado, API real y Firebase Auth/Firestore emulados con 1.420 preguntas: cinco comprobaciones aprobadas. Cambio inmediato a M1 básica, cambio inmediato a avanzada, selección de M2 para cuenta gratuita, selección de M1 avanzada para plan de una prueba y acceso mixto a Lectora para ese mismo plan. No se envió ninguna respuesta para activar los cambios de selección.
- Capturas inspeccionadas de diálogo claro/oscuro, Ajustes sin línea y práctica avanzada.

Las cuentas de comprobación son desechables y están en emuladores; no se modificaron cuentas de estudiantes ni se realizaron pagos reales. No se afirma una nueva ejecución en teléfono físico: las comprobaciones de esta entrega se hicieron en tests Flutter y navegador con el mismo código compartido por Android.

Las pruebas anteriores completas del sistema permanecen documentadas en `../qa-2026-12-05/INFORME_QA_2026-12-05.md`. Esta revisión se centra en los casos reportados el 6 de diciembre.
