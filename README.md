# Análisis de Datos · Cuarto de GITI

Academia de Análisis de Datos (4.º GITI, ETSII-UPM) con inicio de sesión con Google y progreso guardado en Cloudflare.

## Qué hay en esta carpeta

| Carpeta o archivo | Para qué sirve |
|---|---|
| `public/` | La web: temas, simulacros, apuntes en PDF, datos y código R |
| `functions/` | El "servidor" (Cloudflare Pages Functions): inicio de sesión con Google y guardado del progreso |
| `schema.sql` | Las tablas de la base de datos (usuarios, sesiones, progreso) |
| `wrangler.toml` | La configuración del proyecto. Aquí pegas el ID de la base de datos y el ID de cliente de Google |
| `package.json` | Solo para probar en tu ordenador (opcional) |

Cómo funciona el progreso:
- Si el alumno no inicia sesión, su progreso se queda en su navegador, como hasta ahora.
- Si entra con Google, lo que llevara en ese navegador se une con lo que tenga guardado en su cuenta.
- Desde ese momento, cada cambio se guarda en la base de datos y lo recupera en cualquier dispositivo.

---

## Guía de puesta en marcha (desde cero)

Tardarás unos 30–40 minutos. Hay que hacerlo en este orden, porque cada paso usa algo del anterior.

### Paso 1 · GitHub: crear la cuenta y subir el proyecto

1. Entra en **github.com** y pulsa **Sign up** para crear la cuenta (con tu correo).
2. Una vez dentro, arriba a la derecha pulsa **+** y elige **New repository**.
   - Repository name: `analisis-de-datos`
   - Puede ser **Public** o **Private** (a Cloudflare le da igual).
   - No marques "Add a README". Pulsa **Create repository**.
3. En la página del repositorio vacío, pulsa el enlace **uploading an existing file**.
4. Descomprime el zip en tu ordenador. Abre la carpeta y **arrastra todo su contenido** a la página de GitHub: las carpetas `public` y `functions` y los archivos sueltos. Arrastra lo que hay dentro de la carpeta, no la carpeta en sí.
5. Espera a que suban todos los archivos (son unos 90) y pulsa **Commit changes**.

> Comprueba que en GitHub ves `public/`, `functions/`, `schema.sql` y `wrangler.toml` en la raíz del repositorio. Si te aparece todo dentro de otra carpeta, es que arrastraste la carpeta entera: bórralo y repite el punto 4.

### Paso 2 · Cloudflare: crear la cuenta y la base de datos

1. Entra en **dash.cloudflare.com** y crea la cuenta (plan **Free**).
2. En el menú de la izquierda, entra en **Storage & databases → D1 SQL database** y pulsa **Create database**.
   - Name: `analisis-de-datos`
   - Location: déjalo en automático. Pulsa **Create**.
3. Dentro de la base de datos, abre la pestaña **Console**. Copia todo el contenido de `schema.sql`, pégalo y pulsa **Execute**. Tienen que aparecer las tablas `usuarios`, `sesiones` y `progreso`.
4. Copia el **Database ID**, que se ve arriba con este formato: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`.
5. En GitHub, abre `wrangler.toml` y pulsa el lápiz (**Edit**). Sustituye `00000000-0000-0000-0000-000000000000` por ese ID y pulsa **Commit changes**.

### Paso 3 · Cloudflare Pages: publicar la web

1. En Cloudflare, ve a **Workers & Pages → Create → Pages → Connect to Git**.
2. Conecta tu cuenta de GitHub. Cuando GitHub pregunte, deja acceso solo al repositorio `analisis-de-datos`. Selecciónalo.
3. En la configuración:
   - Project name: `analisis-de-datos`
   - Framework preset: **None**
   - Build command: **vacío**
   - Build output directory: `public`
4. Pulsa **Save and Deploy**. En un minuto tendrás la web en una dirección como **https://analisis-de-datos.pages.dev**. Apúntala: el nombre exacto puede variar.
5. Abre esa dirección. La web ya funciona, pero todavía sin el botón de Google.

> Cloudflare lee la base de datos desde `wrangler.toml`. Por eso, en Settings → Bindings verás `DB` ya puesta y no se puede editar desde ahí: es normal.

### Paso 4 · Google: crear el "ID de cliente" para iniciar sesión

1. Entra en **console.cloud.google.com** con tu cuenta de Google y acepta las condiciones.
2. Arriba, en el selector de proyectos, pulsa **Proyecto nuevo**, llámalo `analisis-de-datos` y pulsa **Crear**. Asegúrate de que queda seleccionado.
3. Ve a **APIs y servicios → Pantalla de consentimiento de OAuth** (o **Google Auth Platform**) y pulsa **Comenzar**:
   - Nombre de la aplicación: `Análisis de Datos · Cuarto de GITI`
   - Correo de asistencia: el tuyo
   - Público: **Externo**
   - Datos de contacto: tu correo. Acepta y pulsa **Crear**.
4. En **Público**, pulsa **Publicar aplicación** para pasarla a **En producción**. Si no lo haces, solo podrán entrar los usuarios de prueba que añadas a mano. Como la web solo pide nombre, correo y foto, Google no exige verificación.
5. Ve a **Clientes → Crear cliente**:
   - Tipo de aplicación: **Aplicación web**
   - Nombre: `Academia web`
   - **Orígenes de JavaScript autorizados**, añade estas direcciones sin barra al final:
     - `https://analisis-de-datos.pages.dev` (la dirección del paso 3)
     - `https://analisis.cuartodegiti.es` (el subdominio del paso 5; puedes añadirlo ya)
   - URIs de redireccionamiento: **déjalo vacío**.
   - Pulsa **Crear**.
6. Copia el **ID de cliente**, que acaba en `.apps.googleusercontent.com`. No es secreto: va dentro de la web.
7. En GitHub, edita `wrangler.toml` y pega el ID entre las comillas de `GOOGLE_CLIENT_ID = ""`. Pulsa **Commit changes**.
8. Cloudflare vuelve a publicar la web solo, en un minuto. Recarga la web: en el menú lateral aparece **Iniciar sesión con Google**. Pruébalo, marca un apartado y ábrela en el móvil con la misma cuenta.

> No hace falta el "secreto de cliente" que te muestra Google: no se usa y no lo pegues en ningún sitio.

### Paso 5 · Ponerla en el subdominio de cuartodegiti.es

1. En Cloudflare: **Workers & Pages → analisis-de-datos → Custom domains → Set up a custom domain**. Escribe `analisis.cuartodegiti.es` (o el nombre que elijáis).
2. Lo siguiente depende de dónde se gestiona el dominio `cuartodegiti.es`:
   - **Si está en Cloudflare, en la misma cuenta**, Cloudflare crea el registro solo. Confirma y listo.
   - **Si está en otro sitio** (o en la cuenta de Cloudflare de otra persona, como Mikel), quien lleve el dominio tiene que añadir este registro DNS y esperar unos minutos:

     | Tipo | Nombre | Destino |
     |---|---|---|
     | CNAME | `analisis` | `analisis-de-datos.pages.dev` |

3. Cuando Cloudflare marque el dominio como **Active**, comprueba que el origen `https://analisis.cuartodegiti.es` está en el cliente de Google (paso 4.5).
4. Pásale a Mikel la dirección final para la tarjeta de Análisis de Datos.

---

## Actualizar contenido

Cualquier cambio que subas a GitHub se publica solo en un minuto: editar un archivo, subir un PDF nuevo, etc. Cloudflare guarda las versiones anteriores en **Deployments**, por si hay que volver atrás.

## Probar en tu ordenador (opcional)

Necesitas Node.js. Ejecuta:

```bash
npm install
npm run db:local          # crea la base de datos local
npx wrangler pages dev    # abre http://localhost:8788
```

Para que funcione el botón de Google en local, añade `http://localhost:8788` a los orígenes autorizados del cliente de Google.

## Datos que se guardan

Por cada usuario se guardan:
- su identificador de Google, su correo, su nombre y su foto;
- su progreso: preguntas contestadas, apartados marcados y simulacros.

La sesión es una cookie `HttpOnly` de 90 días. En la base de datos solo se guarda el hash de esa cookie, no la cookie en sí.
