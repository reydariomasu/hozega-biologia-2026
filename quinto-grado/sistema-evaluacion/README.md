# Sistema de Evaluación Digital Automatizada HOZEGA 2026

## Parámetros aprobados
- Evaluación: Examen Final Automático Aleatorio de Biología, 5.º de secundaria.
- Fecha: 18 de diciembre de 2026.
- Hora de inicio y hora de cierre de acceso: programables por el docente; zona horaria `America/Lima`.
- Participantes: 5.º grado, todas las secciones.
- Identificación: selección desde una lista previamente registrada.
- Duración del intento: flexible, programable por el docente en minutos.
- Intentos: uno por estudiante.
- Examen: 40 preguntas aleatorias del banco de 420; 4 alternativas; 0,5 puntos por acierto; nota máxima 20.

## Estado de esta etapa
Este directorio contiene el diseño inicial de datos y seguridad. **Todavía no está conectado a un proyecto Supabase ni habilitado para recibir exámenes reales.** No se han creado credenciales, no se ha importado la nómina de estudiantes y no se ha publicado una versión de examen conectada.

## Arquitectura
- GitHub Pages: interfaz pública del portal y del examen.
- Supabase Auth: acceso del docente al panel administrativo.
- Supabase Postgres: nómina, programación, intentos, preguntas asignadas y respuestas.
- Supabase Edge Functions: inicio de intento, entrega/guardado, cierre por vencimiento y calificación del lado servidor.
- Panel privado: consulta y exportación de resultados.

## Archivos
- `schema.sql`: tablas iniciales, restricciones, índices y políticas RLS administrativas.

## Reglas técnicas obligatorias
1. El navegador nunca recibe el banco completo con claves correctas. Las preguntas se asignan desde el servidor y se envía al navegador solo el enunciado y las alternativas ya ordenadas.
2. La selección de nombre en una lista, por sí sola, no acredita identidad. Para evitar que un estudiante se haga pasar por otro, el flujo recomendado es: el docente carga la nómina; el estudiante selecciona su registro; luego ingresa un código individual de un solo uso entregado por el docente. El código se valida en servidor y no se guarda en texto plano.
3. La restricción `unique(exam_id, student_id)` impide un segundo intento para el mismo examen y estudiante.
4. El docente configura la fecha, la hora de apertura, la hora de cierre de acceso y la duración individual del intento. El servidor valida la ventana común (`scheduled_start` a `scheduled_end`) y fija `deadline_at` como el menor valor entre `started_at + duration_minutes` y `scheduled_end`. El reloj del dispositivo no es autoridad.
5. Guardar cada respuesta al seleccionarla y al cambiar de pregunta. Al recuperar conexión, sincronizar sin permitir cambios después del vencimiento.
6. Al llegar al vencimiento, el servidor cierra el intento, califica y conserva las respuestas registradas.
7. La clave y la calificación se calculan en servidor; el estudiante no recibe resultados ni claves antes de que termine el periodo oficial, según la decisión docente.
8. El panel docente requiere autenticación; la clave `service_role` solo se configura como secreto de Edge Functions, nunca en HTML/JavaScript público.
9. Hacer pruebas con datos ficticios y dos secciones antes de cargar datos reales.

## Pendientes para pasar a integración
- Crear el proyecto Supabase y facilitar únicamente el Project URL y la anon/publishable key (no enviar service_role ni contraseñas por el chat).
- Crear la cuenta de administración docente en Supabase Auth.
- Entregar la nómina de estudiantes de 5.º grado de todas las secciones, preferentemente CSV con código institucional interno, apellidos y nombres, grado y sección. Evitar DNI y datos sensibles innecesarios.
- El docente configurará desde el panel la fecha, hora de apertura, hora de cierre de acceso y duración del intento; podrá modificarlas mientras el examen permanezca en borrador o programado y antes de que comience la aplicación.
- Aprobar el mecanismo de código individual de un solo uso junto a la selección de la lista.

## Criterio de fecha y hora
La fecha inicialmente prevista es 2026-12-18, pero el docente podrá modificarla desde el panel antes de iniciar la aplicación. La hora de apertura, la hora de cierre de acceso y la duración individual serán configurables, almacenadas como timestamps con zona horaria de Perú (`America/Lima`) cuando corresponda. El docente podrá ajustar la programación mientras el evento esté en borrador o programado; una vez iniciada la aplicación, los parámetros quedan bloqueados para proteger la equidad. No publicar la evaluación como abierta hasta probar la hora del servidor.
