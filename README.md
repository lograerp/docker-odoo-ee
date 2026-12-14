# docker-odoo-ee · Odoo 20.0 Enterprise

Imagen Docker de **Odoo 20.0 Enterprise** basada en la [imagen oficial](https://github.com/odoo/docker), con dependencias extra para la localización argentina (AFIP).

Cada versión de Odoo vive en su propia rama (`13.0` … `20.0`). Esta rama solo construye la imagen de 20.0.

## Contenido

| Archivo | Para qué |
|---|---|
| `enterprise/` | Clon de `odoo/enterprise` (rama `20.0`), **no se commitea**. Se copia a `/mnt/enterprise-addons` |
| `Dockerfile` | Imagen oficial de Odoo 20.0 + dependencias extra |
| `requirements.txt` | Paquetes pip extra (agregar acá lo que haga falta) |
| `entrypoint.sh`, `wait-for-psql.py`, `odoo.conf` | Igual que la imagen oficial |
| `.github/workflows/docker-build.yml` | Build y push a Docker Hub |

## Build local

```bash
git clone --depth 1 -b 20.0 git@github.com:odoo/enterprise.git enterprise
docker build -t docker-odoo-ee:20.0 .
```

## Publicación

El workflow de GitHub Actions es **manual** (Actions → *Build and Push Docker Image* → *Run workflow*) y publica:

- `<DOCKERHUB_USERNAME>/docker-odoo-ee:20.0`
- `<DOCKERHUB_USERNAME>/docker-odoo-ee:20.0-<sha>`

Requiere los secrets `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN` y `ENTERPRISE_SSH_KEY` (clave SSH privada de una cuenta con acceso a `odoo/enterprise`) en el repo.

> **Licencia:** la imagen contiene código de Odoo Enterprise. El repo de Docker Hub tiene que ser **privado**. Por el mismo motivo el workflow no usa la caché de GitHub Actions (este repo es público).

> `/mnt/enterprise-addons` no es un `VOLUME` a propósito: un volumen anónimo sobrevive a `docker compose up` y dejaría el código Enterprise viejo al actualizar la imagen.

## Uso

```bash
docker run -d -e POSTGRES_USER=odoo -e POSTGRES_PASSWORD=odoo -e POSTGRES_DB=postgres --name db postgres:17
docker run -p 8069:8069 --name odoo --link db:db -t <DOCKERHUB_USERNAME>/docker-odoo-ee:20.0
```

## Actualizar la versión de Odoo

La nightly se fija con `ODOO_RELEASE` y `ODOO_SHA` en el `Dockerfile`. Para actualizarla:

1. Buscar el `.deb` en `https://nightly.odoo.com/20.0/nightly/deb/`
2. Calcular el SHA1: `curl -sSL <url-del-deb> | sha1sum`
3. Actualizar ambos `ARG` en el `Dockerfile`, o pasarlos sin editar:

```bash
docker build --build-arg ODOO_RELEASE=AAAAMMDD --build-arg ODOO_SHA=<sha1> -t docker-odoo-ee:20.0 .
```
