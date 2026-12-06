# Diseño funcional y técnico — Sistema de Evaluación Digital Automatizada HOZEGA 2026

## 1. Objetivo
Aplicar el Examen Final Automático Aleatorio de Biología de 5.º de secundaria, registrar cada respuesta de forma centralizada y producir un consolidado confiable por estudiante, sección y grado.

Este documento define el comportamiento esperado. No significa que el sistema esté conectado o listo para rendir una evaluación real.

## 2. Parámetros de la evaluación
- Institución: IES Secundaria JEC “Horacio Zevallos Gámez” (HOZEGA).
- Área: Ciencia y Tecnología — Biología.
- Grado: 5.º de secundaria, todas las secciones.
- Banco: 420 preguntas pertenecientes a 21 temas.
- Aplicación: 40 preguntas seleccionadas aleatoriamente por intento.
- Alternativas: 4 por pregunta, con orden aleatorio.
- Puntaje: 0,5 por respuesta correcta; máximo 20 puntos.
- Intentos: uno por estudiante para cada evento de examen.
- Identificación: selección del estudiante en nómina y validación adicional mediante código individual de un solo uso.
- Programación: fecha, hora de apertura, hora límite de ingreso y duración individual configurables por el docente.
- Zona horaria: America/Lima.

## 3. Roles y permisos
### Docente / administrador
- Inicia sesión en un panel privado.
- Registra o importa estudiantes y secciones.
- Crea un evento de examen y define su programación.
- Revisa el resumen de configuración antes de publicarlo.
- Puede editar fecha, hora de apertura, hora límite de ingreso y duración mientras el evento esté en borrador o programado, siempre antes de que comience.
- Puede abrir, cerrar o cancelar según las reglas del evento.
- Consulta resultados y descarga reportes.

### Estudiante
- Accede al portal del examen.
- Selecciona su nombre de la lista correspondiente a su sección.
- Introduce su código individual de un solo uso.
- Visualiza las instrucciones y confirma el inicio.
- Responde el examen y observa el tiempo restante.
- Envía el examen o queda cerrado automáticamente al vencer el tiempo.

La nómina y los resultados nunca deben quedar disponibles mediante consultas públicas.

## 4. Programación flexible y control del tiempo
El panel de programación debe permitir:
1. Fecha de aplicación.
2. Hora de apertura del examen.
3. Hora límite hasta la cual se permite iniciar un intento.
4. Duración individual en minutos.

Reglas:
- El docente podrá modificar estos campos en estados draft o scheduled.
- Al primer inicio válido, el evento pasa a open y su programación queda bloqueada.
- El servidor registra started_at y calcula deadline_at como el menor valor entre started_at + duration_minutes y scheduled_end.
- scheduled_end representa la hora límite global de cierre; después de esa hora no se aceptan nuevos inicios y los intentos activos se cierran.
- El reloj del navegador es solo visual. La autoridad es el reloj del servidor.
- Si el estudiante pierde conexión, las respuestas guardadas previamente permanecen. Al reconectar, se sincronizan; no se aceptan cambios después del vencimiento.
- La duración no debe reiniciarse al actualizar o cerrar el navegador.
- Una vez iniciado un examen real, el docente no debe cambiar retroactivamente los límites que afecten intentos activos. Si se requiere reprogramar, debe cancelarse el evento sin intentos o crearse un nuevo evento.

## 5. Flujo de aplicación
1. El estudiante abre el enlace oficial.
2. El sistema verifica si existe un evento publicado y si está dentro de la ventana de acceso.
3. El estudiante selecciona grado/sección y su registro en la nómina.
4. Introduce su código individual de un solo uso.
5. El servidor valida código, estado del evento y ausencia de intento previo.
6. El servidor crea un intento único, selecciona 40 preguntas, aleatoriza el orden de preguntas y alternativas y guarda una copia de la asignación.
7. El estudiante responde. Cada respuesta se guarda en el servidor.
8. El estudiante puede revisar sus respuestas antes de entregar, mientras el tiempo siga vigente.
9. Al pulsar “Finalizar examen”, el servidor valida el tiempo y califica.
10. Si vence el plazo, el servidor cierra automáticamente el intento con las respuestas que estén guardadas.
11. Se registra resultado y estado final. El panel docente actualiza el consolidado.

## 6. Estados
### Evento de examen
- draft: configuración en preparación; no visible al estudiante.
- scheduled: publicado y esperando la fecha/hora; configuración editable antes de iniciar.
- open: aplicación iniciada; programación bloqueada.
- closed: ventana de aplicación finalizada.
- cancelled: evento cancelado por el docente.

### Intento individual
- in_progress: intento iniciado.
- submitted: entregado por el estudiante.
- timed_out: cerrado por vencimiento.
- interrupted: reservado para incidencias administradas; no debe asignarse automáticamente por una simple pérdida de conexión.

## 7. Panel docente: pantallas
1. **Acceso docente:** autenticación segura.
2. **Inicio:** próximos exámenes, eventos activos, cantidad de estudiantes y resumen de participación.
3. **Nómina:** importar CSV, revisar duplicados, filtrar por grado/sección, activar o desactivar registros.
4. **Programar examen:** formulario con fecha, hora de apertura, hora límite de ingreso y duración en minutos; resumen antes de guardar.
5. **Supervisión:** total habilitados, iniciados, en curso, entregados, vencidos y pendientes. No mostrar claves de respuestas.
6. **Resultados:** estudiante, sección, correctas, incorrectas, sin responder, nota vigesimal, hora de inicio, hora de entrega y estado.
7. **Consolidado:** totales por sección y grado, promedio, nota máxima/mínima y distribución de calificaciones.
8. **Exportación:** CSV y Excel para consolidado; PDF para acta o informe imprimible. Proteger archivos descargados por contener datos personales.

## 8. Reglas de calificación
- Correctas: número de respuestas coincidentes con la clave.
- Incorrectas: respuestas marcadas que no coinciden con la clave.
- Sin responder: preguntas sin selección.
- Nota: correctas × 0,5, con dos decimales.
- Nota máxima: 20.
- No penalizar respuestas en blanco.
- La clave se consulta y aplica exclusivamente en servidor.
- No revelar claves ni explicaciones de respuesta antes del cierre general definido por el docente.

## 9. Datos mínimos
- Nómina: código interno, apellidos y nombres, grado, sección, estado activo.
- Evento: título, fecha, apertura, cierre global, duración, cantidad de preguntas, puntaje máximo y estado.
- Intento: estudiante, evento, inicio, vencimiento, entrega, estado, correctas, incorrectas y nota.
- Asignación: posición, pregunta y orden de alternativas.
- Respuesta: alternativa seleccionada y momento de guardado.
- Código de acceso: almacenar solo un hash; invalidarlo después de su uso.

Evitar DNI, dirección, teléfonos, datos de salud u otros datos que no sean necesarios para la evaluación.

## 10. Seguridad y privacidad
- Activar Row Level Security en todas las tablas.
- Solo administradores autenticados acceden a nómina, claves y resultados.
- Las operaciones de estudiantes pasan por funciones de servidor que validan cada paso.
- Nunca colocar service_role ni contraseñas en archivos del repositorio o JavaScript público.
- La clave de respuestas nunca se envía al navegador.
- Limitar intentos por estudiante y evento con una restricción única en la base de datos.
- Validar códigos de acceso en servidor y evitar que se puedan adivinar fácilmente.
- Registrar eventos importantes de auditoría: inicio, guardado, entrega, vencimiento, cambios de programación y cancelación.
- Aplicar acceso mínimo necesario y definir quién puede consultar o exportar los resultados.

## 11. Pruebas de aceptación antes de usar con estudiantes
- El docente puede configurar distintas fechas, horas y duraciones.
- Un evento programado puede editarse antes del inicio.
- La programación queda bloqueada al iniciar.
- No se puede ingresar antes de la apertura ni después del cierre global.
- Cada estudiante solo puede iniciar un intento.
- Se asignan exactamente 40 preguntas sin duplicados dentro del intento.
- El orden de preguntas y alternativas se aleatoriza sin alterar la clave.
- Las respuestas se conservan al recargar la página o perder conexión.
- El vencimiento se aplica usando hora del servidor.
- La nota se calcula correctamente y nunca supera 20.
- Los estudiantes no pueden consultar la nómina completa, respuestas ajenas ni claves.
- El docente puede exportar un consolidado completo.
- Se prueba con cuentas y estudiantes ficticios de al menos dos secciones.

## 12. Etapas de construcción
1. Crear y configurar el proyecto Supabase.
2. Aplicar el esquema SQL y las migraciones.
3. Crear usuario docente administrador.
4. Implementar funciones seguras de servidor.
5. Construir el panel docente.
6. Construir el flujo de examen para estudiantes.
7. Importar nómina y banco de preguntas, después de validar su estructura.
8. Ejecutar pruebas integrales con datos ficticios.
9. Realizar una prueba piloto controlada.
10. Autorizar la evaluación oficial solo cuando se hayan superado todas las pruebas.

## 13. Estado actual
El repositorio contiene el README y el esquema SQL inicial. La programación flexible ya está reflejada en la documentación y en la tabla de eventos. Este diseño funcional sirve como especificación para la implementación. Supabase todavía no está conectado, no se han cargado datos reales y no debe utilizarse aún para registrar exámenes oficiales.
