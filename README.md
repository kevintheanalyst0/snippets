# Snippets

Catálogo personal de textos (comandos, prompts, plantillas) con copiado de un clic,
organización por categorías y reordenamiento por arrastre. Corre como app instalable
de Windows (PWA), sin depender de una terminal.

## Stack

- Front-end: un solo archivo HTML/CSS/JS, sin build, sin dependencias de npm.
- Backend: [Supabase](https://supabase.com) (Postgres + Auth), vía `@supabase/supabase-js`
  cargado desde CDN.
- Hosting: [Netlify](https://netlify.com) (deploy manual, arrastrar y soltar).
- Instalación: PWA instalada desde Edge/Chrome ("Instalar este sitio como aplicación"),
  ancable a la barra de tareas y buscable desde el menú Inicio de Windows.

## Estructura

- `snippets.html` — la app completa (interfaz + lógica).
- `supabase_setup.sql` — SQL para crear la tabla `snippets` y las políticas de
  seguridad (RLS) en un proyecto nuevo de Supabase.

## Configuración desde cero

1. Crea un proyecto en [supabase.com](https://supabase.com).
2. En el **SQL Editor**, corre todo el contenido de `supabase_setup.sql`.
3. En **Authentication → Users**, crea tu usuario (correo + contraseña), marcando
   "Auto Confirm User".
4. En **Project Settings → API Keys** (o el botón **Connect**), copia el **Project URL**
   (sin `/rest/v1/` al final) y la llave **anon / publishable**.
5. Abre `snippets.html` con un editor de texto y reemplaza las constantes
   `SUPABASE_URL` y `SUPABASE_ANON_KEY` cerca del inicio del `<script>`.
6. Sube `snippets.html` a Netlify (deploy manual, arrastrar y soltar).
7. Abre la URL que te da Netlify, inicia sesión, e instala el sitio como app desde
   el navegador.

## Notas de seguridad

La llave `anon`/`publishable` es segura de dejar visible en el código — es pública
por diseño. El acceso real a los datos está protegido por el login y por las
políticas de RLS (cada usuario solo puede ver y modificar sus propias filas).
Nunca uses aquí la `service_role` / `secret key`, esa sí es privada.
