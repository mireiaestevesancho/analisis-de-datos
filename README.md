# Análisis de Datos · Cuarto de GITI

Academia de Análisis de Datos (4.º GITI, ETSII-UPM) con inicio de sesión con Google y progreso guardado en Cloudflare.

Web: https://analisis-de-datos.mireiaestevesancho.workers.dev

## Qué hay en esta carpeta

| Carpeta o archivo | Para qué sirve |
|---|---|
| `public/` | La web: temas, simulacros, apuntes en PDF, datos y código R |
| `worker.js` + `functions/` | El "servidor" (Cloudflare Worker): inicio de sesión con Google y guardado del progreso |
| `schema.sql` | Las tablas de la base de datos (usuarios, sesiones, progreso) |
| `wrangler.toml` | La configuración del proyecto. Aquí pegas el ID de la base de datos y el ID de cliente de Google |
| `package.json` | Solo para probar en tu ordenador (opcional) |

Cómo funciona el progreso:
- Si el alumno no inicia sesión, su progreso se queda en su navegador, como hasta ahora.
- Si entra con Google, lo que llevara en ese navegador se une con lo que tenga guardado en su cuenta.
- Desde ese momento, cada cambio se guarda en la base de datos y lo recupera en cualquier dispositivo.

---

## Cómo está montado

- **GitHub:** repositorio `mireiaestevesancho/analisis-de-datos`. Cada cambio que se sube se publica solo en Cloudflare.
- **Cloudflare:** Worker `analisis-de-datos`, en https://analisis-de-datos.mireiaestevesancho.workers.dev.
  - `worker.js` atiende las rutas `/api/...` y exige iniciar sesión con Google para ver cualquier página (salvo `/entrar` y `/privacidad`).
  - Las páginas de `public/` se sirven directamente.
  - La base de datos D1 `analisis-de-datos` está conectada como `DB` (ver `wrangler.toml`).
- **Google:** proyecto `analisis-de-datos` en Google Cloud, con la app publicada (En producción) y un cliente web.
  - El ID de cliente está en `wrangler.toml` (`GOOGLE_CLIENT_ID`).
  - Cada dirección nueva desde la que se abra la web (por ejemplo, el subdominio) hay que añadirla en Google Auth Platform → Clientes → *Orígenes de JavaScript autorizados*.

### Poner la web en un subdominio de cuartodegiti.es

1. En Cloudflare: Worker `analisis-de-datos` → **Domains** → añadir un dominio personalizado (*Custom domain*), por ejemplo `analisis.cuartodegiti.es`. Esto solo funciona directamente si el dominio cuartodegiti.es está en esta misma cuenta de Cloudflare.
2. Si el dominio lo gestiona otra persona o está en otro proveedor, hay que hablar con quien lo gestione (ver el chat).
3. Añade `https://analisis.cuartodegiti.es` a los orígenes autorizados del cliente de Google.
4. Actualiza la página principal y la política de privacidad en Google Auth Platform → Desarrollo de la marca.

## Actualizar contenido

Cualquier cambio que subas a GitHub se publica solo en un minuto: editar un archivo, subir un PDF nuevo, etc. Cloudflare guarda las versiones anteriores en **Deployments**, por si hay que volver atrás.

## Probar en tu ordenador (opcional)

Necesitas Node.js. Ejecuta:

```bash
npm install
npm run db:local          # crea la base de datos local
npx wrangler dev          # abre http://localhost:8787
```

Para que funcione el botón de Google en local, añade `http://localhost:8787` a los orígenes autorizados del cliente de Google.

## Datos que se guardan

Por cada usuario se guardan:
- su identificador de Google, su correo, su nombre y su foto;
- su progreso: preguntas contestadas, apartados marcados y simulacros.

La sesión es una cookie `HttpOnly` de 90 días. En la base de datos solo se guarda el hash de esa cookie, no la cookie en sí.
