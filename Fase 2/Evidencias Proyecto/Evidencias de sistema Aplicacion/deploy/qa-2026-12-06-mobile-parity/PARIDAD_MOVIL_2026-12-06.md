# Grupos, comunidad y tema en móvil — 6 de diciembre de 2026

Versión: 1.3.15+202612063. APK: https://aprueba.shamiiplay.com/descargas/Aprueba-1.3.15.apk

## Cambios

- Grupos muestra aciertos del grupo, resultado personal, primeras respuestas del equipo y resultados por miembro, usando los campos `statistics` y `members` de la API existente. La ausencia de práctica se distingue de un 0 % real. No se presenta un puntaje PAES.
- Actualizar estadísticas consulta nuevamente el detalle sin descartar el borrador ni recargar las publicaciones.
- La invitación permite copiar el enlace y el código completos con botones amarillos; los valores no aparecen por defecto. El código se puede desplegar expresamente. Salir del grupo se distingue en rojo y conserva la confirmación previa.
- Grupos y Comunidad comparten formulario y tarjetas de publicación. El título Publicaciones separa el contenido del formulario; se conservan Me gusta/Quitar Me gusta y comentarios.
- Ajustes usa la etiqueta Tema con Sistema, Claro y Oscuro, conservando la preferencia existente.

## Verificación

- 83 pruebas Flutter aprobadas, incluidas cinco pruebas nuevas de estadísticas, actualización del detalle a 320 px, portapapeles y publicación habilitada solo con contenido.
- `flutter analyze --no-pub`: sin incidencias.
- Compilaciones release web móvil y APK completadas.
- Publicación verificada: los SHA-256 descargados de la VPS coinciden con los artefactos locales. API saludable.
- Navegador público: seis visitas web y dos rutas móviles sin errores JavaScript; móvil sin sesión llega a login y muestra 1.3.15+202612063.
- Capturas revisadas con datos ficticios: detalle del grupo a 320 px, estadísticas en ambos temas, invitación y formulario.
- No se modificaron API, permisos, reglas de suscripción ni documentos personales del equipo. Las estadísticas utilizan el cálculo existente del servidor.

## Publicación y alcance

Respaldo VPS: `/opt/shamii/aprueba-backups/frontend-1.3.15-20261206T172631Z`.

APK SHA-256: `08c2c21ffbf7c03e8499f708d822690877ab75685bf3620a77ddf43ca27b4e4b`.

Flutter main.dart.js SHA-256: `cfbd18b1e6590e7b55f1c7ebc2fae67bdad7be2366a3133338357e79e297ae3f`.

Las pruebas de interfaz usan repositorios simulados y datos ficticios. No sustituyen la comprobación en un teléfono físico con cuentas del equipo; esta entrega no afirma haber realizado esa comprobación. Los iconos personalizados pueden aparecer como cuadros en las capturas de widget por las fuentes de pruebas.
