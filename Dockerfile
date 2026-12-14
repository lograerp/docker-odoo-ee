# Imagen Enterprise: hereda la imagen community (Odoo, wkhtmltopdf, AFIP, entrypoint)
# y le agrega los módulos de odoo/enterprise.
ARG BASE_IMAGE=lograerp/docker-odoo:19.0
FROM ${BASE_IMAGE}

USER root

# Dependencias pip propias de Enterprise (las de community ya vienen en la base)
COPY requirements.txt /tmp/requirements.txt
RUN pip3 install --no-cache-dir -r /tmp/requirements.txt \
    && rm /tmp/requirements.txt

# ./enterprise es un clon de odoo/enterprise en la rama 19.0 (no está en git).
# No es un VOLUME a propósito: un volumen anónimo sobrevive a `docker compose up`
# y dejaría el código Enterprise viejo al actualizar la imagen.
COPY --chown=odoo:odoo ./enterprise /mnt/enterprise-addons
RUN test -f /mnt/enterprise-addons/web_enterprise/__manifest__.py

# Igual que el de community, con /mnt/enterprise-addons en el addons_path
COPY --chown=odoo ./odoo.conf /etc/odoo/odoo.conf

USER odoo
