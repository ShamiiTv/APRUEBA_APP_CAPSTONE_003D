# Revisión integral de Aprueba — 5 de diciembre de 2026

Estado: pruebas terminadas con las limitaciones indicadas abajo. Versión de entrega: 1.3.12+202612052. Base revisada: 2d9b414, más las correcciones de esta entrega.

## Alcance y método

Se revisaron React web, Flutter web y Android, la API, permisos, autenticación, cuotas, suscripciones, facsímiles, comunidad, grupos, medallas y Arena. Las operaciones con escritura se ejecutaron en emuladores de Firebase con proyectos `demo-*` y cuentas desechables. Las comprobaciones de producción fueron de lectura; no se hicieron compras reales ni cambios en cuentas de estudiantes.

Las pruebas automatizadas, la navegación por pantallas y la inspección visual son evidencias diferentes. Abrir una pantalla no demuestra todos sus flujos. Ningún resultado permite asegurar que la aplicación carece de errores.

## Resultados automatizados

| Capa | Resultado | Cobertura principal |
| --- | --- | --- |
| API, pruebas unitarias | 80/80 aprobadas | Lógica, contratos y regresiones del servidor |
| Web React, pruebas unitarias | 21/21 aprobadas | Estados, permisos y comportamiento del cliente |
| Flutter, pruebas automatizadas | 72/72 aprobadas | Repositorios, componentes y regresiones de interfaz |
| API con Firebase Auth y Firestore emulados | 89/89 aprobadas | 13 suites: auth, loginSecurity, accountDeletion, practice, quota, facsimile, medals, arena, paypal, social, security, parity e improvements |
| Análisis estático | Aprobado | ESLint web y Flutter analyze sin incidencias |
| Auditoría de dependencias | Aprobada | API de producción y política de auditoría web sin vulnerabilidades reportadas en la consulta realizada |
| Compilación | Aprobada | React de producción, Flutter web release y APK release |

Total: **262 pruebas automatizadas aprobadas**, sin sumar visitas a pantallas ni mediciones visuales como pruebas unitarias.

## Navegación y aspecto

- React: 11 vistas en español claro, español oscuro e inglés oscuro: 33 visitas. Inicio, plan de estudio, tutores, análisis, suscripción, medallas, grupos, comunidad, ajustes, notificaciones y práctica.
- React en ancho de 390 px: ocho vistas sin desbordamiento horizontal. No se detectaron errores de JavaScript en las pasadas.
- Las mediciones de contraste no produjeron incidencias en los elementos que el comprobador pudo medir. Esto no equivale a una certificación WCAG: gradientes, contenido dibujado en canvas y estados no recorridos quedan fuera de esa medición.
- Arena web: dos navegadores contra la API real en emuladores, cinco rondas, revisión de cinco respuestas y liquidación de la apuesta una sola vez. Se comprobó que encontrar rival no descuenta la entrada antes del inicio y que cancelar el aviso de salida mantiene la partida. Confirmar la salida liquida el premio al rival.
- Arena: cuatro combinaciones de idioma, tema y ancho, sin desbordamientos ni errores de JavaScript detectados.
- Navegador público: seis visitas React a login, registro y práctica protegida; dos visitas Flutter web a `/movil/` y `/movil/#/home`. Sin sesión, la app mostró el login y no quedó en blanco.
- Flutter web compilado: inicio de sesión con cuenta aislada y 19 rutas autenticadas. Se verificó que renderizan y conservan la sesión; los estados vacíos también se revisaron. No se interpreta esta pasada como ejecución completa de todas las acciones de cada pantalla.
- Android API 35 emulado: instalación del APK, acceso al login y registro, mostrar/ocultar contraseña, rechazo de formulario vacío, acceso a recuperación y respuesta al modo oscuro del sistema. Se inspeccionaron capturas en tamaño normal y reducido. No se envió un correo real de recuperación.

## Seguridad y servicios

Producción respondió correctamente al health check con Firebase conectado. Las rutas privadas consultadas sin credenciales devolvieron 401; un origen no permitido devolvió 403. Las rutas `/.env` y `/.git/config` devolvieron 404 sin exponer sus contenidos. Se observaron HSTS, `nosniff`, `X-Frame-Options: DENY`, CSP y política de referencia; las respuestas privadas consultadas no se cachean.

Los emuladores cubrieron restricciones de acceso, recuperación de sesión, límites de intentos de login, cuotas 10/15/20, planes por prueba, facsímiles, operaciones sociales, borrado de cuenta, medallas y liquidación de Arena. PayPal se verificó mediante escenarios automatizados, sin cobrar a una persona.

La estructura del banco publicado se comprobó sin incidencias de formato:

| Prueba | Básica | Intermedia | Avanzada | Total |
| --- | ---: | ---: | ---: | ---: |
| M1 | 20 | 370 | 33 | 423 |
| M2 | 32 | 192 | 32 | 256 |
| Competencia Lectora | 74 | 478 | 6 | 558 |
| Ciencias | 55 | 61 | 7 | 123 |
| Historia | 20 | 20 | 20 | 60 |
| Total | 201 | 1121 | 98 | 1420 |

La validación estructural no certifica la exactitud pedagógica de las 1420 soluciones ni la dificultad asignada a cada pregunta.

## Hallazgos corregidos

1. Dependencia `minimatch` 11.0.9: actualización a 11.0.10 en los lockfiles de API y web. La auditoría inicial reportó GHSA-3924-r96c-gp9w, de severidad baja. Tras actualizar, las auditorías consultadas quedaron sin incidencias; no se relajó su política.
2. Flutter: bloque condicional sin llaves en edición de comentarios. Se añadieron llaves para cumplir el análisis estático, sin cambiar el comportamiento.
3. Registro móvil: la ayuda decía que letra y número eran obligatorios, pero la política efectiva es de 8 a 128 caracteres. Se corrigió la ayuda en español e inglés para reflejar la validación existente.
4. Práctica móvil sin preguntas: se eliminó un mensaje antiguo que afirmaba que solo existía nivel intermedio; ahora explica que no hay contenido para la selección actual.

## Incidencias de la infraestructura de pruebas

Las primeras ejecuciones tuvieron fallos de preparación: identificadores de proyecto Firebase incompatibles, selección de proyecto Auth distinta de Firestore, bloqueo del servidor por un proceso síncrono y entradas de texto Flutter que no notificaban al controlador con `fill`. Se corrigió el entorno y se repitieron las pruebas. También se corrigió el lector de colores CSS modernos para evitar falsos positivos de contraste. Esos fallos no se contabilizan como errores del producto ni se ocultaron rebajando sus aserciones.

## Límites y revisiones pendientes

- No hubo prueba autenticada completa en un teléfono físico ni en iOS. Android se verificó en emulador; Flutter web y sus pruebas aportan cobertura adicional, pero no sustituyen dispositivos físicos.
- No se efectuaron cobros ni reembolsos reales de PayPal, entrega de beneficios de patrocinadores o recepción real de todos los correos.
- No se hizo una prueba de carga sostenida, auditoría de penetración externa ni certificación de accesibilidad.
- Quedan fuera baterías, segundo plano, avisos del sistema con la app cerrada, cortes prolongados de red y combinaciones de fabricantes de Android.
- No se releyeron pedagógicamente todas las preguntas ni todas las traducciones.
- No se realizó una restauración real de respaldo de producción; el despliegue conserva respaldo y mecanismo de reversión.

## Evidencias

Los logs, JSON y capturas completos están en la carpeta local `qa-completo-2026-12-05` del espacio de trabajo. Se conserva en Git una selección de resultados sin credenciales ni datos de estudiantes, junto con este informe. Los primeros logs fallidos de preparación permanecen en la carpeta local para trazabilidad.

La publicación se verifica comparando SHA-256 del APK y de los artefactos Flutter con la VPS, además de revisar las rutas públicas y la salud de la API. El APK de esta entrega es `Aprueba-1.3.12.apk`.
