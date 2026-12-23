#!/bin/bash
set -e

# Set proxy environment variables
[[ -n $PROXY ]] && export \
  http_proxy=$PROXY \
  https_proxy=$PROXY \
  HTTP_PROXY=$PROXY \
  HTTPS_PROXY=$PROXY

# Set default values (if not specified in docker-compose)
export DELETE_TRANSFER_FILES=${DELETE_TRANSFER_FILES:-false}
export ENABLE_GPKG_VALIDATION=${ENABLE_GPKG_VALIDATION:-false}

# Copy custom web assets to the web app public folder
[[ "$(ls -A $ILICOP_WEB_ASSETS_DIR)" ]] && \
  echo -n "Copy custom web assets ..." && \
  cp -f $ILICOP_WEB_ASSETS_DIR/* $ILICOP_APP_HOME_DIR/ClientApp/build/ && \
  echo "done!"

if [[ $(id -u) -eq 0 ]]; then
  # Use default user:group if no $PUID and/or $PGID is provided.
  groupmod -o -g ${PGID:-1654} app && \
    usermod -o -u ${PUID:-1654} app &> /dev/null

  # Change owner for our folders
  echo -n "Fix permissions for mounted volumes ..." && \
    chown -R app:app $ILICOP_APP_HOME_DIR && \
    chown -R app:app $ILICOP_APP_LOG_DIR && \
    chown -R app:app $ILICOP_UPLOADS_DIR && \
    chown -R app:app $ILICOP_WEB_ASSETS_DIR && \
    chown -R app:app $ILITOOLS_HOME_DIR && \
    chown -R app:app $ILITOOLS_PLUGINS_DIR && \
    chown -R app:app $ILITOOLS_CACHE_DIR && \
    echo "done!"

  # Export current environment for all users
  echo -n "Configure environment ..." && \
    env | xargs -I {} echo 'export "{}"' > /etc/profile.d/env.sh && \
    env >> /etc/environment && echo "done!"

  app_uid=$(id -u app)
  app_gid=$(id -g app)
else
  echo "Running as non-root user $(id -u):$(id -g), PUID and PGID have no effect."

  # The start as root gets the same home from sudo -H.
  export HOME=/home/app

  app_uid=$(id -u)
  app_gid=$(id -g)
fi

# Delete old transfer and log data every minute, in the background
if [[ -n $TRANSFER_AND_LOG_DATA_RETENTION ]]; then
  while sleep 60; do
    find "$ILICOP_UPLOADS_DIR" -mindepth 1 -maxdepth 1 -type d -not -newermt "$TRANSFER_AND_LOG_DATA_RETENTION ago" -exec rm -r "{}" \; || true
  done &
fi

echo "
--------------------------------------------------------------------------
ilicop version:                   $ILICOP_APP_VERSION
delete transfer files:            $([[ $DELETE_TRANSFER_FILES = true ]] && echo enabled || echo disabled)
transfer and log data retention:  $([[ -n $TRANSFER_AND_LOG_DATA_RETENTION ]] && echo $TRANSFER_AND_LOG_DATA_RETENTION || echo unset)
http proxy:                       ${PROXY:-no proxy set}
http proxy exceptions:            $([[ -n $NO_PROXY ]] && echo $NO_PROXY || echo undefined)
user uid:                         $app_uid
user gid:                         $app_gid
timezone:                         $TZ
--------------------------------------------------------------------------
"

if [[ $(id -u) -ne 0 ]]; then
  exec dotnet Ilicop.Web.dll
fi
sudo -H --preserve-env --user app dotnet Ilicop.Web.dll
