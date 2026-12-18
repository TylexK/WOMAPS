# Configurar GG Mapeadores en Supabase y Vercel

La aplicación utiliza Google OAuth para el acceso general y Supabase Auth para el inicio de sesión separado del administrador `ADMIN`. Supabase también guarda el catálogo y las fotos; RLS limita los cambios a las cuentas autorizadas. No se necesita ni se incluye una clave `service_role` en el sitio.

## 1. Crear el proyecto de Supabase

1. Crea un proyecto en tu propia cuenta de Supabase y guarda la contraseña del proyecto en un gestor de contraseñas.
2. En **SQL Editor**, ejecuta el contenido de `supabase/schema.sql`.
3. En **Authentication → Providers**, habilita **Google**, **Discord**, **Phone** y **Email**. Email sigue siendo necesario para autenticar la cuenta administrativa `ADMIN`.
4. Crea un cliente OAuth en Google Cloud Console. En su URI de redirección autorizada, agrega la dirección callback que muestra Supabase, normalmente `https://<project-ref>.supabase.co/auth/v1/callback`.
5. Copia el Client ID y Client Secret de Google en la configuración del proveedor Google de Supabase. No los agregues al código del sitio.
6. Para Discord, crea una aplicación en el [Portal de Desarrolladores de Discord](https://discord.com/developers/applications), agrega el callback exacto de Supabase en **OAuth2 → Redirects** y copia el Application ID y Client Secret en el proveedor Discord de Supabase. No uses la clave pública de Discord como Client Secret ni publiques el Client Secret.
7. Para Phone, configura un proveedor SMS compatible (por ejemplo, Twilio) y sus credenciales en la configuración del proveedor **Phone** de Supabase. El envío de SMS puede tener costo; deja el acceso por teléfono deshabilitado hasta que el proveedor SMS esté correctamente configurado.
8. En **Authentication → URL Configuration**, configura la URL de producción de Vercel y agrega `https://womapsy.vercel.app/mapeadores.html` a la lista de redirecciones permitidas para recuperar contraseñas. Agrega también las URL de desarrollo que necesites, por ejemplo `http://localhost:5173/**`.

El cuadro de acceso general permite Google, Discord o teléfono mediante un código SMS. El acceso telefónico requiere que Phone y el proveedor SMS estén configurados en Supabase. El panel de administración acepta los alias `ADMIN`, `AZKELINO`, `RYZV`, `GONX4` y `GUNIEL`; las contraseñas se validan con Supabase Auth y nunca se incluyen en el JavaScript.

En el acceso de administración, **¿Olvidaste tu clave?** envía un enlace de recuperación al correo asociado a la cuenta. El enlace regresa a `mapeadores.html`, donde se establece una nueva contraseña (mínimo 8 caracteres).

## 2. Asignar los administradores

Los usuarios de administración deben existir primero en `auth.users`. En Supabase, crea la cuenta `ryzv@womaps.com` y establece su contraseña desde Authentication; para iniciar sesión en el sitio se escribe solo `RYZV`. Para Guniel, crea o invita `guniel@w.com` en **Authentication → Users** y establece su contraseña desde Supabase. No guardes contraseñas en el repositorio. En el SQL Editor, ejecuta `supabase/assign-admins.sql` para las cuentas Google de Gonx4 y Onyx, `supabase/admin-username-login.sql` para la configuración existente de RYZV y `supabase/assign-guniel-admin.sql` para otorgar el rol a Guniel sin modificar otros administradores. El usuario antiguo de Supabase Auth no se elimina automáticamente.

## 3. Conectar Vercel

1. Importa el repositorio en Vercel.
2. En **Project Settings → Environment Variables**, agrega:
   - `VITE_SUPABASE_URL`: URL del proyecto Supabase.
   - `VITE_SUPABASE_ANON_KEY`: clave pública/anon de Supabase.
3. Asigna ambas variables a Production y Preview, guarda y vuelve a desplegar.

La clave anon/publishable está diseñada para estar en el navegador; la seguridad depende de las políticas RLS incluidas en `supabase/schema.sql`. **Nunca** configures una clave `service_role` como `VITE_*` ni la publiques en el repositorio.

Para desarrollo local, copia `.env.example` a `.env.local`, reemplaza sus valores por la URL y la clave pública de tu proyecto, y ejecuta `npm install` seguido de `npm run dev`.

Este proyecto usa Vite, así que los nombres de variables son `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY`. Si Supabase muestra los nombres `NEXT_PUBLIC_SUPABASE_URL` y `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`, usa sus mismos valores con los nombres `VITE_` indicados aquí. Los ejemplos de `@supabase/ssr`, `cookies()` y middleware de Next.js no aplican a este sitio HTML/Vite.

## 4. Publicar el catálogo inicial

Después de configurar los administradores, entra a **Mapeadores → Acceso de administrador → Continuar con Google**. Si la base de datos aún está vacía, pulsa **Publicar catálogo inicial**. Esto copia las carpetas y mapeadores actuales a Supabase; después, las modificaciones se guardan en la base de datos y se muestran a todos los visitantes.

Los enlaces `http`/`https` son obligatorios tanto en el formulario como en la base de datos; la base inicial del catálogo también tiene enlaces.

Las imágenes de perfil se guardan en el bucket `avatars`, con límite de 5 MB. Los visitantes pueden ver los avatares públicos, pero cada usuario solo puede subir o cambiar archivos dentro de su propia carpeta.
