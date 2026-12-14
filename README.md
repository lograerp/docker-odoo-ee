# docker-odoo-ee · Odoo 17.0 Enterprise

Imagen Docker de **Odoo 17.0 Enterprise**. Hereda la imagen community
[`lograerp/docker-odoo:17.0`](https://github.com/lograerp/docker-odoo/tree/17.0) y le agrega los
módulos de `odoo/enterprise`.

Cada versión de Odoo vive en su propia rama. Esta rama solo construye la imagen de 17.0.

## Contenido

| Archivo | Para qué |
|---|---|
| `Dockerfile` | `FROM lograerp/docker-odoo:17.0` + módulos Enterprise |
| `enterprise/` | Clon de `odoo/enterprise` (rama `17.0`), **no se commitea**. Se copia a `/mnt/enterprise-addons` |
| `odoo.conf` | El de community con `/mnt/enterprise-addons` en el `addons_path` |
| `requirements.txt` | Paquetes pip extra solo para Enterprise |
| `.github/workflows/docker-build.yml` | Build y push a Docker Hub |

Todo lo demás (Odoo, wkhtmltopdf, dependencias de AFIP, `entrypoint.sh`, `wait-for-psql.py`) viene de
la imagen community. Un cambio ahí se hereda al volver a construir esta imagen, **después** de publicar
la community.

## Build local

```bash
git clone --depth 1 -b 17.0 git@github.com:odoo/enterprise.git enterprise
docker build --pull -t docker-odoo-ee:17.0 .
```

Para fijar una base exacta (por ejemplo para un build reproducible):

```bash
docker build --build-arg BASE_IMAGE=lograerp/docker-odoo:17.0-<sha> -t docker-odoo-ee:17.0 .
```

## Publicación

El workflow de GitHub Actions es **manual** (Actions → *Build and Push Docker Image* → *Run workflow*) y publica:

- `<DOCKERHUB_USERNAME>/docker-odoo-ee:17.0`
- `<DOCKERHUB_USERNAME>/docker-odoo-ee:17.0-<sha>`

Requiere los secrets `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN` y `ENTERPRISE_SSH_KEY` (clave SSH privada
de una cuenta con acceso a `odoo/enterprise`) en el repo.

> **Licencia:** la imagen contiene código de Odoo Enterprise. El repo de Docker Hub tiene que ser
> **privado**. Por el mismo motivo el workflow no usa la caché de GitHub Actions (este repo es público).

## Uso

```bash
docker run -d -e POSTGRES_USER=odoo -e POSTGRES_PASSWORD=odoo -e POSTGRES_DB=postgres --name db postgres:17
docker run -p 8069:8069 --name odoo --link db:db -t <DOCKERHUB_USERNAME>/docker-odoo-ee:17.0
```

## Actualizar la versión de Odoo

La nightly de Odoo se fija en la imagen community. Actualizala en
[`lograerp/docker-odoo`](https://github.com/lograerp/docker-odoo/tree/17.0), publicala y después
volvé a correr el workflow de este repo.
