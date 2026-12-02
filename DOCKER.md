# notifications en Docker

Imagen de **notifications** (correos por SMTP, interno), puerto **3006**. Todavía sin Docker Compose: un contenedor a la vez, que usa lo que corre en tu PC.

Necesita: Mailpit en tu PC (SMTP en el puerto 1025).

## 1. Construir la imagen

```powershell
docker build -t entradasya-notifications .
```

El `Dockerfile` tiene dos etapas: **build** instala todas las dependencias y compila TypeScript; la imagen final copia solo `dist/`, `node_modules` y corre con el usuario `node` (sin privilegios). El `.dockerignore` deja fuera `node_modules`, `.env`, llaves y `dist` de tu PC.

## 2. Variables de entorno

```powershell
Copy-Item docker.env.example docker.env
```

`docker.env` es igual que `.env.example`, pero con `host.docker.internal` en lugar de `localhost` (dentro del contenedor, `localhost` es el propio contenedor) y las rutas de las llaves y carpetas dentro de la imagen. `docker.env` no se sube a git.

## 3. Ejecutar

Detén antes el notifications que corre con `dev.ps1` (o con `npm run start:dev`): usan el mismo puerto.

```powershell
docker run -d --name notifications -p 3006:3006 --env-file docker.env entradasya-notifications
```

- `-d`: en segundo plano · `--name notifications`: nombre del contenedor · `-p 3006:3006`: publica el puerto en tu PC.
- `--env-file docker.env`: las variables del paso 2.

## 4. Comprobar

```powershell
docker ps                                  # STATUS: Up … (healthy)
docker logs -f notifications                         # logs del servicio (Ctrl+C para salir)
curl.exe http://localhost:3006/health
```

## 5. Detener y borrar

```powershell
docker stop notifications
docker rm notifications
```

> En Linux (sin Docker Desktop) agrega `--add-host=host.docker.internal:host-gateway` al `docker run`.
