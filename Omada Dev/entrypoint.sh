#!/usr/bin/env bashio
set -e

# ======================================
# Home Assistant Preprocessing
# ======================================

bashio::log.info "Preparing Home Assistant environment..."

# SSL Configuration
SSL_CERT_NAME=""
SSL_KEY_NAME=""
if bashio::config.true 'enable_hass_ssl'; then
  bashio::log.info "Configuring SSL from Home Assistant..."
  SSL_CERT_NAME=$(bashio::config 'certfile')
  SSL_KEY_NAME=$(bashio::config 'keyfile')

  # Copy to temporary location for Omada import logic
  mkdir -p /cert
  cp "$SSL_CERT_NAME" /cert/
  cp "$SSL_KEY_NAME" /cert/

  # Update variable names to just filenames for the import logic
  SSL_CERT_NAME="$(basename "$SSL_CERT_NAME")"
  SSL_KEY_NAME="$(basename "$SSL_KEY_NAME")"
fi

# MongoDB Configuration
bashio::log.info "Using internal MongoDB (S6 Managed)"
export EAP_MONGOD_URI="mongodb://127.0.0.1:27217/omada"

# ======================================
# Omada Controller Startup Logic
# ======================================

bashio::log.info "Starting Omada Controller setup..."

export TZ="${TZ:-Etc/UTC}"
PUSERNAME="omada"
PGROUP="omada"

# Restore default properties if missing
for FILE in /opt/tplink/EAPController/properties.defaults/*;
do
  BASENAME=$(basename "${FILE}")
  DEST="/opt/tplink/EAPController/properties/${BASENAME}"
  if [ ! -f "${DEST}" ]; then
    bashio::log.info "Restoring default property file: ${BASENAME}"
    cp "${FILE}" "${DEST}"
    chown "${PUSERNAME}:${PGROUP}" "${DEST}"
  fi
done

# Import SSL Certs to Keystore
KEYSTORE_DIR="/opt/tplink/EAPController/data/keystore"

if [ -f "/cert/${SSL_KEY_NAME}" ] && [ -f "/cert/${SSL_CERT_NAME}" ]; then
  bashio::log.info "Importing SSL certificate to Keystore..."
  rm -f "${KEYSTORE_DIR}/eap.keystore"
  openssl pkcs12 -export \
    -inkey "/cert/${SSL_KEY_NAME}" \
    -in "/cert/${SSL_CERT_NAME}" \
    -certfile "/cert/${SSL_CERT_NAME}" \
    -name eap \
    -out "${KEYSTORE_DIR}/eap.keystore" \
    -passout pass:tplink
  chown "${PUSERNAME}:${PGROUP}" "${KEYSTORE_DIR}/eap.keystore"
  chmod 400 "${KEYSTORE_DIR}/eap.keystore"

  # Cleanup temp certs
  rm -rf /cert
fi

# Set UPGRADE_HTTPS_PORT from config if present
if bashio::config.has_value 'upgrade_https_port'; then
    export UPGRADE_HTTPS_PORT=$(bashio::config 'upgrade_https_port')
    bashio::log.info "Using configured UPGRADE_HTTPS_PORT: ${UPGRADE_HTTPS_PORT}"
fi

# Ensure omada.properties ends with a newline
if [ -f "/opt/tplink/EAPController/properties/omada.properties" ]; then
    # Check if the last line is empty; if not, append a newline
    if [ -n "$(tail -c 1 /opt/tplink/EAPController/properties/omada.properties)" ]; then
        echo "" >> /opt/tplink/EAPController/properties/omada.properties
    fi
fi

# Update omada.properties: Ports
bashio::log.info "Updating port configurations in omada.properties..."
PORTS="MANAGE_HTTP_PORT MANAGE_HTTPS_PORT PORTAL_HTTP_PORT PORTAL_HTTPS_PORT PORT_ADOPT_V1 PORT_APP_DISCOVERY PORT_UPGRADE_V1 PORT_MANAGER_V1 PORT_MANAGER_V2 PORT_DISCOVERY PORT_TRANSFER_V2 PORT_RTTY PORT_DEVICE_MONITOR UPGRADE_HTTPS_PORT"
for VAR_NAME in $PORTS;
do
  KEY="$(echo "${VAR_NAME}" | tr '[:upper:]' '[:lower:]' | tr '_' '.')"
  eval VAL="\${$VAR_NAME:-}"
  if [ -n "${VAL}" ]; then
    if grep -q "^${KEY}=" /opt/tplink/EAPController/properties/omada.properties; then
      bashio::log.info "Setting '${KEY}' to ${VAL}"
      sed -i "s~^${KEY}=.*$~${KEY}=${VAL}~g" /opt/tplink/EAPController/properties/omada.properties
    else
      echo "${KEY}=${VAL}" >> /opt/tplink/EAPController/properties/omada.properties
    fi
  fi
done

# Update omada.properties: MongoDB
# NOTE: mongo.external=true tells the Omada Java app NOT to manage the MongoDB process.
# We set this because MongoDB is already managed as a separate S6 service in this add-on.
bashio::log.info "Updating MongoDB configuration in omada.properties..."
SAFE_URI=$(printf '%s\n' "$EAP_MONGOD_URI" | sed -e 's/[\/&]/\\&/g')

if grep -q "^mongo.external=" /opt/tplink/EAPController/properties/omada.properties; then
  sed -i "s~^mongo.external=.*$~mongo.external=true~g" /opt/tplink/EAPController/properties/omada.properties
else
  echo "mongo.external=true" >> /opt/tplink/EAPController/properties/omada.properties
fi

if grep -q "^eap.mongod.uri=" /opt/tplink/EAPController/properties/omada.properties; then
  sed -i "s~^eap.mongod.uri=.*$~eap.mongod.uri=${SAFE_URI}~g" /opt/tplink/EAPController/properties/omada.properties
else
  echo "eap.mongod.uri=${SAFE_URI}" >> /opt/tplink/EAPController/properties/omada.properties
fi

chown -R "${PUSERNAME}:${PGROUP}" "/opt/tplink/EAPController/properties"

# CloudSDK Injection
CLOUDSDK_JAR="$(find /opt/tplink/EAPController/lib -maxdepth 1 -name "cloudsdk-*.jar" | head -n 1)"
if [ -n "${CLOUDSDK_JAR}" ]; then
  if echo "${@}" | grep -q "com.tplink.smb.omada.starter.OmadaLinuxMain"; then
    bashio::log.info "Injecting CloudSDK JAR into classpath..."
    NEW_ARGS=()
    NEXT_IS_CP=false
    for ARG in "${@}"; do
      if [ "${NEXT_IS_CP}" = "true" ]; then
        NEW_ARGS+=("${CLOUDSDK_JAR}:${ARG}")
        NEXT_IS_CP=false
      elif [ "${ARG}" = "-cp" ] || [ "${ARG}" = "-classpath" ]; then
        NEW_ARGS+=("${ARG}")
        NEXT_IS_CP=true
      else
        NEW_ARGS+=("${ARG}")
      fi
    done
    set -- "${NEW_ARGS[@]}"
  fi
fi

# Autobackup Check
if [ ! -d "/opt/tplink/EAPController/data/autobackup" ]; then
  bashio::log.warning "No autobackup directory found at /opt/tplink/EAPController/data/autobackup"
fi

# Wait for internal MongoDB to accept connections
bashio::log.info "Waiting for internal MongoDB on 127.0.0.1:27217..."
MONGO_WAIT_TIMEOUT=60
MONGO_WAITED=0
while ! (exec 3<>/dev/tcp/127.0.0.1/27217) 2>/dev/null; do
  if [ "${MONGO_WAITED}" -ge "${MONGO_WAIT_TIMEOUT}" ]; then
    bashio::log.error "Timed out waiting for MongoDB on 127.0.0.1:27217 after ${MONGO_WAIT_TIMEOUT}s"
    exit 1
  fi
  sleep 1
  MONGO_WAITED=$((MONGO_WAITED + 1))
done
bashio::log.info "Internal MongoDB is accepting connections."

bashio::log.info "Starting Omada Controller..."

# Tail logs
if bashio::config.has_value 'show_server_logs' && bashio::config.true 'show_server_logs'; then
  gosu "${PUSERNAME}" tail -F -n 0 /opt/tplink/EAPController/logs/server.log &
fi
if bashio::config.has_value 'show_mongodb_logs' && bashio::config.true 'show_mongodb_logs'; then
  gosu "${PUSERNAME}" tail -F -n 0 /opt/tplink/EAPController/logs/mongod.log &
fi

cd /opt/tplink/EAPController/lib
exec gosu "${PUSERNAME}" "${@}"