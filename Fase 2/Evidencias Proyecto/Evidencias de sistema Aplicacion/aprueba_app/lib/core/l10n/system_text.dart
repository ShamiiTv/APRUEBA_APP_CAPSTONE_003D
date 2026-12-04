import 'package:flutter/widgets.dart';

import 'l10n.dart';

const _englishSystemText = <String, String>{
  "Demasiados intentos. Intenta más tarde.": "Too many attempts. Please try again later.",
  "Facsímil requiere el plan Acceso completo vigente.":
      "Mock exams require an active Full access plan.",
  "Revisa la prueba, dificultad y cantidad de preguntas.":
      "Check your test, difficulty and question count.",
  "No hay suficientes preguntas disponibles para esta selección.":
      "Not enough questions are available for this selection.",
  "Ya tienes un facsímil en curso. Continúalo o finalízalo antes de comenzar otro.": "You have a mock exam in progress. Resume or finish it before starting another.",
  "No se encontró este facsímil.": "This mock exam was not found.",
  "La pregunta ya cambió. Actualiza el facsímil para continuar.":
      "The question has changed. Refresh your mock exam to continue.",
  "Esta solicitud ya corresponde a otra configuración.":
      "This request already belongs to another configuration.",
  "No se pudo actualizar el facsímil. Intenta nuevamente.":
      "Could not update the mock exam. Please retry.",

  "Arena: entrada": "Arena: entry",
  "Arena: victoria": "Arena: victory",
  "Arena: devolución": "Arena: refund",
  "La meta supera la cuota disponible para las pruebas seleccionadas.":
      "Your goal exceeds the available quota for the selected tests.",
  "Elige al menos una prueba y una meta de entre 1 y 100 preguntas diarias.":
      "Choose at least one test and a daily goal between 1 and 100 questions.",
  "Acceso denegado. Token no proporcionado.": "Access denied. Please sign in.",
  "Alcanzaste el límite de grupos de tu plan":
      "You reached your plan's group limit",
  "Alcanzaste el límite de grupos de tu plan. Puedes salir de un grupo antes de crear otro.": "You reached your plan's group limit. Leave a group before creating another.",
  "Asunto y mensaje son obligatorios": "Subject and message are required",
  "Completa el nivel anterior antes de responder esta dificultad":
      "Complete the previous level before attempting this difficulty",
  "Completa tu configuración inicial para continuar":
      "Complete your initial setup to continue",
  "Confirma tu correo electrónico para continuar.":
      "Verify your email address to continue.",
  "Contactar profesores requiere el plan Todas las pruebas":
      "Contacting tutors requires the Full access plan",
  "Correo y contraseña requeridos": "Email and password are required",
  "Credenciales inválidas. Si tu cuenta es antigua, usa Recuperar contraseña.":
      "Invalid credentials. For an older account, use password recovery.",
  "Cuota diaria agotada": "Your daily quota has been used",
  "Cursor inválido": "Invalid page reference",
  "Código inválido": "Invalid code",
  "Debes seleccionar al menos una prueba PAES": "Select at least one PAES test",
  "Destinatario no disponible": "Recipient unavailable",
  "Destinatario o cantidad inválidos": "Invalid recipient or amount",
  "El comentario ya no está disponible": "This comment is no longer available",
  "El contador de comentarios es inválido": "Invalid comment counter",
  "El contador de reacciones es inválido": "Invalid reaction counter",
  "El contador supera el límite permitido":
      "The counter exceeds the allowed limit",
  "El correo ya se encuentra registrado":
      "This email address is already registered",
  "El enlace expiró o ya fue utilizado. Solicita uno nuevo.":
      "This link expired or has already been used. Request a new one.",
  "El grupo alcanzó su capacidad de 100 miembros":
      "This group reached its capacity of 100 members",
  "El grupo no existe o está cerrado": "This group does not exist or is closed",
  "El pago pendiente requiere revisión. Contacta con soporte.":
      "Your pending payment needs review. Contact support.",
  "Esta pregunta no está disponible para practicar":
      "This question is not available for practice",
  "Esta solicitud ya corresponde a otra operación":
      "This request already belongs to another operation",
  "Este grupo es privado. Necesitas el código completo de invitación.":
      "This group is private. You need the full invitation code.",
  "Estudiante no encontrado": "Student not found",
  "Firma inválida": "Invalid signature",
  "Grupo no encontrado": "Group not found",
  "Habilidad no encontrada": "Skill not found",
  "Identificador de solicitud inválido": "Invalid request identifier",
  "Identificador inválido": "Invalid identifier",
  "Indica si deseas marcar o quitar Me gusta":
      "Choose whether to add or remove your like",
  "Ingresa un correo válido": "Enter a valid email address",
  "Ingresa un enlace válido y una contraseña de entre 8 y 128 caracteres":
      "Provide a valid link and a password between 8 and 128 characters",
  "Ingresa un nombre, correo válido y contraseña de entre 8 y 128 caracteres": "Enter your name, a valid email address and a password between 8 and 128 characters",
  "La alternativa no pertenece a la pregunta":
      "This answer option does not belong to the question",
  "La nueva contraseña debe tener entre 8 y 128 caracteres":
      "Your new password must contain between 8 and 128 characters",
  "La operación cambió. Reintenta.": "The operation changed. Please retry.",
  "La pregunta debe corresponder a la materia del grupo":
      "The question must match the group's subject",
  "La pregunta no está disponible para compartir":
      "This question cannot be shared",
  "La publicación ya no está disponible": "This post is no longer available",
  "Los datos de configuración no son válidos": "Your setup details are invalid",
  "Los pagos todavía no están habilitados": "Payments are not available yet",
  "Materia inválida": "Invalid subject",
  "Motivo o comentario inválido": "Invalid reason or comment",
  "No repitas destinatarios": "Do not repeat recipients",
  "No se pudieron cargar las notificaciones.": "Could not load notifications.",
  "No se pudo actualizar la contraseña. Solicita otro enlace o intenta nuevamente.":
      "Could not update your password. Request another link or try again.",
  "No se pudo cambiar la contraseña. Revisa tu contraseña actual.":
      "Could not change your password. Check your current password.",
  "No se pudo cerrar la sesión en el servidor. Reintenta.":
      "Could not sign out on the server. Please retry.",
  "No se pudo consultar Firebase. Intenta más tarde.":
      "Could not access your data. Please try again later.",
  "No se pudo consultar el catálogo de pruebas.":
      "Could not load the test catalog.",
  "No se pudo consultar la suscripción": "Could not retrieve your subscription",
  "No se pudo crear la cuenta. Intenta nuevamente.":
      "Could not create your account. Please try again.",
  "No se pudo eliminar la cuenta. Intenta nuevamente.":
      "Could not delete your account. Please try again.",
  "No se pudo enviar la verificación. Revisa tu contraseña e intenta nuevamente.":
      "Could not send verification. Check your password and try again.",
  "No se pudo iniciar sesión. Intenta nuevamente.":
      "Could not sign in. Please try again.",
  "No se pudo marcar como leída.": "Could not mark this notification as read.",
  "No se pudo obtener la fecha de la publicación":
      "Could not retrieve the post date",
  "No se pudo preparar la vinculación. Revisa tu contraseña actual.":
      "Could not link your account. Check your current password.",
  "No se pudo procesar la notificación": "Could not process the notification",
  "No se pudo renovar la sesión": "Could not refresh your session",
  "No se pudo solicitar la recuperación. Intenta nuevamente.":
      "Could not request account recovery. Please try again.",
  "No se pudo verificar la sesión. Intenta nuevamente.":
      "Could not verify your session. Please try again.",
  "No se pudo verificar tu configuración inicial":
      "Could not verify your initial setup",
  "Notificación inválida": "Invalid notification",
  "Notificación no encontrada": "Notification not found",
  "Pregunta no encontrada": "Question not found",
  "Prioridad o canal inválido": "Invalid priority or channel",
  "Privacidad inválida": "Invalid privacy setting",
  "Prueba inválida": "Invalid test",
  "Comentario no encontrado": "Comment not found",
  "Solo puedes modificar tus comentarios": "You can only change your own comments",
  "Contador inválido": "Invalid counter",
  "No se pudieron cargar tus solicitudes": "Could not load your requests",
  "Publicación no encontrada": "Post not found",
  "Puedes regalar como máximo 10 bronces al día":
      "You can give up to 10 bronze medals per day",
  "Revisa el consentimiento y el idioma de tu cuenta":
      "Check your account's consent and language settings",
  "Ruta no encontrada": "Page not found",
  "Saldo fuera de límite": "Balance exceeds the allowed limit",
  "Saldo o límite diario insuficiente":
      "Insufficient balance or daily allowance",
  "Selecciona entre 1 y 10 destinatarios": "Select between 1 and 10 recipients",
  "Selecciona un plan mensual y su prueba":
      "Select a monthly plan and its test",
  "Sesión inválida": "Invalid session",
  "Sesión inválida o expirada. Inicia sesión nuevamente.":
      "Your session is invalid or expired. Please sign in again.",
  "Solicitud inválida": "Invalid request",
  "Solo los miembros pueden acceder a esta publicación":
      "Only group members can access this post",
  "Solo los miembros pueden acceder al grupo":
      "Only members can access this group",
  "Solo los miembros pueden publicar en el grupo":
      "Only members can post in this group",
  "Solo los miembros pueden ver este grupo": "Only members can view this group",
  "Solo puedes regalar a integrantes de tus grupos":
      "You can only give medals to members of your groups",
  "Suscripción no encontrada": "Subscription not found",
  "Tutor no disponible": "Tutor unavailable",
  "URL de retorno no configurada":
      "The payment return address is not configured",
  "Usuario no autenticado": "Please sign in to continue",
  "Usuario no encontrado": "Account not found",
  "Webhook no configurado": "Payment notifications are not configured",
  "Ya no perteneces a este grupo": "You are no longer a member of this group",
  "questionId y motivo (reason) son obligatorios":
      "Question and reason are required",
  "No se pudo conectar con el servidor.": "Could not connect to the server.",
  "No se pudo enviar la solicitud.": "Could not submit your request.",
  "No se pudieron cargar los tutores.": "Could not load tutors.",
  "No se pudo cambiar la contraseña.": "Could not change your password.",
  "Servicio temporalmente no disponible.": "Service temporarily unavailable.",
  "Error interno del servidor": "Internal server error",
  "Solicitud demasiado grande": "Request too large",
  "JSON o solicitud inválida": "Invalid request format",
  "Origen no autorizado": "Unauthorized origin",
  "Formato no permitido": "Unsupported format",
  "Demasiadas operaciones. Espera un minuto.":
      "Too many operations. Please wait a minute.",
  "No se pudieron cargar tus saldos. Vuelve a intentar.":
      "Could not load your balances. Please retry.",
  "No se pudo cargar el catálogo de beneficios.":
      "Could not load the benefits catalog.",
  "20% Descuento Arancel Anual": "20% off annual tuition",
  "Válido para matrícula 2026 en cursos intensivos PAES.":
      "Valid for 2026 enrollment in intensive PAES courses.",
  "No se pudo conectar con PayPal. Intenta nuevamente.":
      "Could not connect to PayPal. Please try again.",
  "No se pudo completar el pago. Intenta nuevamente.":
      "Could not complete payment. Please try again.",
  "No se pudo abrir PayPal": "Could not open PayPal",
  "Los pagos todavía no están disponibles": "Payments are not available yet",
  "Los planes todavía no están disponibles": "Plans are not available yet",
  "Solicitud registrada. La entrega del beneficio está pendiente de coordinación con el patrocinador.": "Request recorded. Fulfillment is awaiting coordination with the sponsor.",
  "Publicación eliminada": "Post deleted",
  "Comentario eliminado": "Comment deleted",
  "Estudiante": "Student",
  "Conservas acceso hasta el fin del período. Espera su vencimiento para contratar otro plan.": "Your current access remains until the end of the period. Choose another plan after it expires.",
  "Cancela primero la suscripción existente antes de elegir otro plan.":
      "Cancel your current subscription before choosing another plan.",
  "Hay un pago pendiente. Reintenta la selección original.":
      "A payment is pending. Resume your original selection.",
  "No se pudo completar la operación en PayPal Sandbox":
      "We could not complete your payment. Please try again.",
  "No se pudo abrir PayPal Sandbox":
      "We could not open PayPal. Please try again.",
  "Credenciales inválidas": "Invalid credentials",
  "Ingresa a tu cuenta": "Sign in to your account",
  "Continúa con tu racha de preparación PAES 2026.":
      "Keep your PAES 2026 preparation streak going.",
  "Correo electrónico": "Email address",
  "Contraseña": "Password",
  "Tu contraseña": "Your password",
  "Iniciando sesión...": "Signing in...",
  "Iniciar Sesión": "Sign in",
  "¿Olvidaste tu contraseña?": "Forgot your password?",
  "¿No tienes cuenta?": "Don't have an account?",
  "Regístrate aquí": "Register here",
  "Debes aceptar el tratamiento de tus datos para continuar.":
      "Accept the processing of your data to continue.",
  "Las contraseñas no coinciden.": "Passwords do not match.",
  "Error al crear la cuenta": "Could not create your account",
  "Crea tu cuenta de estudiante": "Create your student account",
  "Prepárate para la PAES con cuota diaria, medallas y grupos de estudio.":
      "Prepare for PAES with daily practice, medals and study groups.",
  "Nombre y Apellido": "Full name",
  "Ej: Sofía Morales": "E.g. Sofia Morales",
  "Mínimo 8 caracteres": "At least 8 characters",
  "Repite tu contraseña": "Confirm your password",
  "Creando cuenta...": "Creating account...",
  "Crear Cuenta Estudiante": "Create student account",
  "Acepto los términos y el tratamiento de mis datos para mi cuenta y práctica en Aprueba. Puedo eliminar mi cuenta desde Ajustes.": "I accept the terms and processing of my data for my account and practice in Aprueba. I can delete my account in Settings.",
  "¿Ya tienes cuenta?": "Already have an account?",
  "Inicia sesión aquí": "Sign in here",
  "Competencia Matemática 1 (M1)": "Mathematics 1 (M1)",
  "Competencia Matemática 2 (M2)": "Mathematics 2 (M2)",
  "Competencia Lectora": "Reading Comprehension",
  "Ciencias (Biología, Física, Química)":
      "Science (Biology, Physics, Chemistry)",
  "Historia y Ciencias Sociales": "History and Social Sciences",
  "Ciencias (Biología)": "Science (Biology)",
  "Historia y C. Soc.": "History and Social Sciences",
  "¿Omitir estos datos?": "Skip these details?",
  "Tendrás tus 10 preguntas diarias base. No se desbloquearán las 10 preguntas extra hasta completar colegio y edad (+5) y después región, comuna y dirección (+5). Puedes hacerlo después en tu perfil.": "You keep your 10 base daily questions. Unlock 10 extra by completing school and age (+5), then region, commune and street address (+5). You can do this later in your profile.",
  "Completar mis datos": "Complete my details",
  "Sí, omitir por ahora": "Yes, skip for now",
  "En el plan gratuito practicas con dificultad aleatoria.": "Free practice mixes difficulty levels.",
  "Paso 1 de 2": "Step 1 of 2",
  "Tu contexto académico": "Your educational background",
  "Personalizamos los ensayos y cuotas según tu institución educativa.":
      "Set up your educational information and practice quota.",
  "Colegio / Liceo / Preuniversitario": "School / College / Preparatory course",
  "Ej: Instituto Nacional": "E.g. Instituto Nacional",
  "Región": "Region",
  "Omitir por ahora": "Skip for now",
  "Siguiente Paso →": "Next step →",
  "Paso 2 de 2": "Step 2 of 2",
  "Pruebas PAES que rendirás": "Your PAES tests",
  "Selecciona las asignaturas que componen tu postulación universitaria.":
      "Select the tests required for your university application.",
  "← Volver": "← Back",
  "Guardando perfil...": "Saving profile...",
  "Comenzar a Practicar 🚀": "Start practicing",
  "Crea tu nueva contraseña": "Create your new password",
  "Recupera tu acceso": "Recover your account",
  "Elige una contraseña de entre 8 y 128 caracteres.":
      "Choose a password between 8 and 128 characters.",
  "Te enviaremos un enlace para establecer una nueva contraseña.":
      "We will send you a link to set a new password.",
  "Este enlace no es válido. Solicita uno nuevo.":
      "This link is invalid. Request a new one.",
  "Nueva contraseña": "New password",
  "Procesando…": "Processing…",
  "Actualizar contraseña": "Update password",
  "Enviar enlace": "Send link",
  "Solicitar otro enlace": "Request another link",
  "Volver al inicio de sesión": "Back to sign in",
  "Invitación inválida": "Invalid invitation",
  "Solicita el enlace completo a un integrante del grupo.":
      "Ask a group member for the complete link.",
  "Te invitaron a un grupo de Aprueba": "You are invited to an Aprueba group",
  "Inicia sesión y confirma tu correo para unirte. Conservaremos la invitación en este navegador mientras completas el acceso.": "Sign in and verify your email to join. We will keep the invitation in this browser while you complete sign in.",
  "También puedes copiar el código y pegarlo en Grupos → Unirme con código en la app Android.": "You can also copy the code and paste it in Groups → Join with code in the Android app.",
  "Comprobando sesión…": "Checking session…",
  "Continuar con mi cuenta": "Continue with my account",
  "Crear una cuenta": "Create an account",
  "Esta prueba aún no tiene preguntas disponibles. Puedes mantenerla en tu plan mientras se amplía el banco.": "This test has no questions yet. You can keep it in your plan while the bank grows.",
  "Ya respondiste todas las preguntas disponibles de esta prueba.":
      "You answered all available questions for this test.",
  "Conviene reforzar: tus aciertos históricos son menores al 60%, con al menos cinco respuestas.": "Recommended for reinforcement: accuracy is below 60% with at least five answers.",
  "Aún hay pocas respuestas para orientar la recomendación. Comienza o continúa explorando esta prueba.": "Not enough answers for a recommendation yet. Start or continue exploring this test.",
  "Continúa avanzando en el banco disponible.":
      "Keep practicing with the available bank.",
  "Tu plan quedó guardado.": "Your plan was saved.",
  "Plan de estudio": "Study plan",
  "Organiza tu práctica diaria según las pruebas que preparas y tu progreso.":
      "Organize your daily practice around your tests and progress.",
  "Actualizar progreso": "Refresh progress",
  "Reintentar": "Retry",
  "Configura tu meta": "Set your goal",
  "Esta propuesta usa tus pruebas seleccionadas. Guarda los cambios para conservar tu plan.":
      "This proposal uses your selected tests. Save changes to keep your plan.",
  "Preguntas diarias (1 a 20)": "Daily questions (1 to 20)",
  "Pruebas que quieres preparar": "Tests you want to prepare",
  "Matemática M1": "Mathematics M1",
  "Matemática M2": "Mathematics M2",
  "Ciencias": "Science",
  "Historia": "History",
  "La meta organiza tu estudio; no modifica tu cuota diaria. La práctica disponible usa dificultad intermedia.": "The goal organizes your study; it does not change your daily quota. Practice uses intermediate difficulty.",
  "Guardando…": "Saving…",
  "Guardar plan": "Save plan",
  "Guarda tus cambios para actualizar las recomendaciones de abajo.":
      "Save changes to update the recommendations below.",
  "Tu objetivo de hoy": "Your goal today",
  "preguntas respondidas en las pruebas de este plan.":
      "questions answered in the tests in this plan.",
  "Avance de la meta diaria": "Daily goal progress",
  "Día de estudio:": "Study day:",
  "· Hora de Chile": "· Chile time",
  "¡Cumpliste tu meta de hoy!": "You reached today's goal!",
  "Tu cuota de hoy está agotada. Podrás continuar al comenzar un nuevo día en Chile.": "You used today's quota. You can continue at the start of a new day in Chile.",
  "No hay preguntas nuevas disponibles en las pruebas de tu plan. Puedes elegir otra prueba con contenido disponible.": "No new questions are available for your plan. You can choose another test with available content.",
  "Te proponemos responder": "We suggest answering",
  "preguntas más hoy": "more questions today",
  ", según tu cuota y el contenido disponible":
      ", based on your quota and available content",
  "Recomendaciones por prueba": "Recommendations by test",
  "Se distribuyen las preguntas pendientes empezando por las pruebas que conviene reforzar. Es una orientación basada en tus respuestas, no una evaluación de dominio ni un puntaje PAES.": "Remaining questions are allocated starting with tests that need reinforcement. This is guidance based on your answers, not a mastery assessment or PAES score.",
  "Historial:": "History:",
  "respuestas": "answers",
  ". Banco actual:": ". Current bank:",
  "respondidas.": "answered.",
  "preguntas propuestas para hoy.": "suggested questions for today.",
  "Practicar": "Practice",
  "El cumplimiento se actualiza con respuestas guardadas. No necesitas marcar tareas manualmente.": "Progress updates with saved answers. You do not need to mark tasks manually.",
  "Ver mi progreso": "View my progress",
  "Creación de cuenta y bienvenida a Aprueba":
      "Account creation and welcome to Aprueba",
  "Bienvenida a Aprueba": "Welcome to Aprueba",
  "Bienvenida a Aprueba. ¡Gracias por crear tu cuenta!":
      "Welcome to Aprueba. Thanks for creating your account!",
  "Inicio de sesión diario": "Daily sign in",
  "+1 Medalla de Bronce": "+1 Bronze Medal",
  "Regalo de un integrante de tu grupo": "Gift from a group member",
  "Regalo a integrantes de tus grupos": "Gift to your group members",
  "Canje de 5 medallas por 1 del siguiente nivel":
      "Exchange of 5 medals for 1 at the next level",
  "pending": "Pending",
  "approved": "Approved",
  "rejected": "Rejected",
  "completed": "Completed",
  "Usuario eliminado": "Deleted user",
  "free": "Free",
  "uni": "One test",
  "all": "All tests",
  "Contraseña incorrecta": "Incorrect password",
  "Tu sesión expiró. Inicia sesión nuevamente.":
      "Your session expired. Please sign in again.",
  "No se pudo renovar la sesión. Intenta nuevamente.":
      "Could not refresh your session. Please retry.",
  "La sesión cambió": "The session changed",
  "Error en la petición al servidor": "Server request failed",
};
String systemText(BuildContext context, String value) =>
    translateSystemText(isEnglish(context) ? 'en' : 'es', value);

String translateSystemText(String locale, String value) {
  final reward = RegExp(
    r'^Respuesta correcta en ítem [A-Za-z0-9_-]+ \((m1|m2|lectora|cien|hist)\)$',
  ).firstMatch(value);
  if (reward != null) {
    final id = reward.group(1)!;
    final labels = locale == 'en'
        ? {
            'm1': 'Mathematics M1',
            'm2': 'Mathematics M2',
            'lectora': 'Reading',
            'cien': 'Science',
            'hist': 'History',
          }
        : {
            'm1': 'Matemática M1',
            'm2': 'Matemática M2',
            'lectora': 'Competencia Lectora',
            'cien': 'Ciencias',
            'hist': 'Historia',
          };
    return '${locale == 'en' ? 'Correct practice answer' : 'Respuesta correcta de práctica'} · ${labels[id]}';
  }
  if (locale != 'en') {
    return {
          'pending': 'Pendiente',
          'approved': 'Aprobada',
          'rejected': 'Rechazada',
          'completed': 'Completada',
        }[value] ??
        value;
  }
  return _englishSystemText[value] ??
      value
          .replaceAllMapped(
            RegExp(r'^Inicio de sesión diario \(día (\d+) seguido\)$'),
            (m) => 'Daily sign in (${m[1]} consecutive days)',
          )
          .replaceAllMapped(
            RegExp(r'^Inicio de sesión diario · ¡Día (\d+) seguido!$'),
            (m) => 'Daily sign in · Day ${m[1]} in a row!',
          )
          .replaceFirst(
            'Respuesta correcta en ítem ',
            'Correct answer to question ',
          );
}
