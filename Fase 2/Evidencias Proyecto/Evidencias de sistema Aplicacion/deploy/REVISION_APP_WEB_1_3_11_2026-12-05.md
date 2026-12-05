# Correcciones del informe de app y web · 1.3.11

Revisión del archivo «app, y algunas cosas de web.docx», recibido el 5 de diciembre de 2026.

- El aviso web de finalizar ensayo quedó centrado en la corrección ac81deb.
- Práctica móvil: mayor separación entre explicación y práctica similar; acceso al facsímil con color de marca y texto contrastado.
- Facsímil móvil: acciones de confirmación apiladas, resultado destacado y revisión con tarjetas y colores por acierto.
- Comentarios de grupos: tarjetas, avatar y jerarquía de texto. Las reacciones incorporan el símbolo de Aprueba y distinguen quitar Me gusta.
- Compartir al grupo: cada borrador conserva un identificador propio. Reintentar el mismo contenido reutiliza su identificador; una pregunta distinta no queda bloqueada por otro borrador. Se liberan los envíos rechazados de forma definitiva. La migración reutiliza los identificadores antiguos cuando coincide el contenido.
- Compartir a comunidad: acceso desde práctica móvil. En web se muestra la pregunta adjunta y se admite publicar sin comentario. La pregunta se referencia por su identificador y la publicación requiere confirmación del estudiante; navegar no publica automáticamente.
- La opción Sistema ya estaba implementada en ajustes y el arranque toma la preferencia local, con Sistema para instalaciones sin preferencia. Se incluye en el APK nuevo; las capturas muestran el ajuste anterior.

Validación: flutter analyze sin incidencias, 72 pruebas Flutter aprobadas (incluidas tres de borradores), 21 pruebas web aprobadas, lint web y compilaciones de web, Flutter web y APK. Chrome verificó el formulario adjunto sin comentario en escritorio claro y móvil oscuro, con fixtures aislados y sin publicar en la comunidad real. El diálogo web se comprobó en diez combinaciones de pantalla y tema.

Versión generada: 1.3.11+202612051. Estas comprobaciones no sustituyen la prueba del APK en un teléfono físico ni certifican cada combinación de dispositivo y teclado.