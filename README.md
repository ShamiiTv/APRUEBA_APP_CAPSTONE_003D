# Aprueba — Proyecto Capstone

Proyecto de Camilo Bernal, Javiera Villablanca y Claudio Valverde. Incluye la web React, la aplicación Flutter y una API Node/Express compartida con Firebase Authentication y Cloud Firestore.

## Entrega académica

La [lista de comprobación de la entrega](Revision%20de%20entrega/README.md) identifica cada documento requerido, su ubicación, procedencia y pendientes. Las presentaciones de las tres fases y las versiones grupales actualizadas se incorporaron desde Drive sin modificar la carpeta compartida.

```text
Fase 1/
  Evidencias Individuales/
  Evidencias Grupales/
Fase 2/
  Evidencias Individuales/
  Evidencias Grupales/
  Evidencias Proyecto/
    Presentación Proyecto.pptx
    Evidencias de documentación/
    Evidencias de sistema Aplicacion/
    Base de datos/
Fase 3/
  Evidencias Individuales/
  Evidencias Grupales/
```

Faltan localizar las planillas docentes de avance/final de Fase 2 y evaluación de Fase 3. La revisión detallada también registra correcciones pendientes en la planificación Scrum y algunos criterios de prueba. La existencia de archivos no equivale a la aprobación de su contenido.

## Sistema

En [Evidencias de sistema Aplicacion](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema%20Aplicacion):

- `aprueba_api`: API, autenticación, reglas del negocio, banco de preguntas y pruebas.
- `aprueba_student_web`: interfaz React/Vite.
- `aprueba_app`: aplicación Flutter para Android e interfaz móvil web.
- `database`: reglas e índices Firestore.
- `deploy`: procedimientos y registros de despliegue.

Instalar dependencias con `npm ci` en API y web; en Flutter, `flutter pub get`. Configurar la API mediante `.env.example`, con credenciales propias o emuladores. Consultar los README de cada componente antes de ejecutar. Las claves privadas y datos personales no se incluyen en Git.

Validación del código: `npm test` en API/web; `flutter analyze` y `flutter test` en la app. Esta reorganización documental no vuelve a ejecutar ni certifica todas las pruebas del sistema.

## Accesos publicados

- [Web](https://aprueba.shamiiplay.com/)
- [Interfaz móvil web](https://aprueba.shamiiplay.com/movil/)
- [APK 1.3.15](https://aprueba.shamiiplay.com/descargas/Aprueba-1.3.15.apk), actualización del 6 de diciembre de 2026.

Los registros técnicos de cada publicación están en `deploy`. PayPal está integrado en entorno Sandbox. El [historial anterior del README](Revision%20de%20entrega/Historial%20README%20hasta%202026-12-02.md) conserva los estados y versiones históricos; no describe necesariamente el estado actual.

### Verificación integral del 5 de diciembre de 2026

[Informe de pruebas web, móvil, API y seguridad](<Fase 2/Evidencias Proyecto/Evidencias de sistema Aplicacion/deploy/qa-2026-12-05/INFORME_QA_2026-12-05.md>). Incluye 262 pruebas automatizadas aprobadas, revisión en navegadores y Android emulado, evidencias y límites de cobertura.

[Correcciones móviles del 6 de diciembre](<Fase 2/Evidencias Proyecto/Evidencias de sistema Aplicacion/deploy/qa-2026-12-06/CORRECCIONES_2026-12-06.md>): cambio inmediato de materia y dificultad, acceso gratuito con dificultad aleatoria y ajustes visuales. 78 pruebas Flutter aprobadas.

[Retorno de PayPal y diseño de grupos](<Fase 2/Evidencias Proyecto/Evidencias de sistema Aplicacion/deploy/qa-2026-12-06/PAYPAL_Y_GRUPOS_2026-12-06.md>): entrega 1.3.14, 276 pruebas automatizadas aprobadas y evidencias de navegador y Android emulado.

[Paridad de Grupos, Comunidad y Tema en móvil](<Fase 2/Evidencias Proyecto/Evidencias de sistema Aplicacion/deploy/qa-2026-12-06-mobile-parity/PARIDAD_MOVIL_2026-12-06.md>): entrega 1.3.15, estadísticas completas y 83 pruebas Flutter aprobadas.
