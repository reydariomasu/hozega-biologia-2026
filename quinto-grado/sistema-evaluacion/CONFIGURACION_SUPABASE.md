# Puesta en marcha de Supabase — HOZEGA Biología 2026

## Estado
El proyecto Supabase fue identificado mediante la Project URL facilitada por el docente. La clave compartida es una **Publishable key**; está diseñada para uso público en clientes, siempre junto con Row Level Security y políticas correctas. No se ha establecido una conexión administrativa desde este repositorio y no se ha ejecutado todavía el esquema SQL.

**No introducir en GitHub, HTML, JavaScript ni mensajes:** contraseña de base de datos, Secret key, ni `service_role`.

## 1. Confirmar proyecto
En el panel de Supabase, abrir el proyecto correspondiente y verificar que su Project URL coincida con la entregada por el docente. No publicar aquí secretos ni capturas que los contengan.

## 2. Crear las tablas
1. Abrir **SQL Editor** en el panel Supabase.
2. Abrir el archivo [schema.sql](./schema.sql) en este repositorio.
3. Copiar su contenido completo y ejecutarlo una sola vez en el proyecto nuevo.
4. Revisar que el editor informe que la ejecución terminó sin errores y comprobar que aparezcan las tablas:
   - admin_users
   - student_roster
   - exam_events
   - question_bank
   - exam_attempts
   - attempt_items
   - attempt_answers

No ejecutar la migración `migrations/20261206_flexible_schedule.sql` en una base recién creada después del esquema actual: esa migración es solo para una base que ya ejecutó una versión anterior del esquema.

## 3. Crear la cuenta del docente
1. En **Authentication → Users**, crear/invitar la cuenta personal del docente.
2. Copiar el UUID del usuario creado.
3. En SQL Editor, ejecutar el siguiente INSERT sustituyendo los dos valores de ejemplo por el UUID y nombre del docente:

```sql
insert into public.admin_users (user_id, display_name)
values ('UUID-DEL-USUARIO-AUTH', 'Docente administrador');
```

No compartir la contraseña ni el enlace de invitación. Mantener protegida la cuenta con una contraseña robusta y, si está disponible, autenticación multifactor.

## 4. Variables de conexión
El docente facilitó:
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`

Son nombres habituales para variables públicas de una aplicación Next.js. GitHub Pages no inyecta automáticamente variables de entorno en un sitio estático: la integración del portal existente deberá implementarse expresamente. La Publishable key puede llegar al navegador; jamás sustituirla por una Secret key o `service_role`.

## 5. Comprobaciones antes de datos reales
- Verificar RLS habilitado en todas las tablas.
- Confirmar que una sesión anónima no puede leer nómina, banco, claves, intentos ni resultados.
- Confirmar que un docente autenticado y registrado en admin_users sí puede administrar los datos.
- Probar únicamente con estudiantes ficticios.
- No cargar la nómina real ni publicar el examen hasta implementar y probar las funciones seguras de servidor para validar códigos, abrir intentos, guardar respuestas, cerrar por tiempo y calificar.

## 6. Lo que todavía falta desarrollar
- Edge Functions para las operaciones de estudiantes y calificación en servidor.
- Panel privado del docente.
- Integración del portal de estudiantes con Supabase.
- Gestión segura de códigos individuales de un solo uso.
- Importación y validación del banco de 420 preguntas y de la nómina.
- Pruebas de extremo a extremo y piloto con datos ficticios.

**La entrega de URL y Publishable key no significa que el sistema ya esté conectado o listo para una evaluación oficial.**
