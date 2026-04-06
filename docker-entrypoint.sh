#!/usr/bin/env bash
set -euo pipefail

DATA_DIR="${BULLION256_DATA_DIR:-/home/bitcoin/.bitcoin}"
CONF_FILE="${BULLION256_CONF:-$DATA_DIR/bitcoin.conf}"

RPC_USER="${BULLION256_RPC_USER:-bullion256rpc}"
RPC_PASSWORD="${BULLION256_RPC_PASSWORD:-changeme}"
P2P_PORT="${BULLION256_P2P_PORT:-8368}"
RPC_PORT="${BULLION256_RPC_PORT:-8332}"
RPC_BIND="${BULLION256_RPC_BIND:-0.0.0.0}"
RPC_ALLOW_IP="${BULLION256_RPC_ALLOW_IP:-172.16.0.0/12}"
TXINDEX="${BULLION256_TXINDEX:-1}"
PRUNE="${BULLION256_PRUNE:-0}"
MAXCONNECTIONS="${BULLION256_MAXCONNECTIONS:-64}"
EXTRA_ARGS="${BULLION256_EXTRA_ARGS:-}"

DEFAULT_BOOTSTRAP_NODES=(
  "seed.bullion256.org:8368"
)

BOOTSTRAP_NODES=()
if [[ -n "${BULLION256_BOOTSTRAP_NODES:-}" ]]; then
  IFS=',' read -r -a BOOTSTRAP_NODES <<< "${BULLION256_BOOTSTRAP_NODES}"
else
  BOOTSTRAP_NODES=("${DEFAULT_BOOTSTRAP_NODES[@]}")
fi

mkdir -p "${DATA_DIR}"
chown -R bitcoin:bitcoin /home/bitcoin

if [[ ! -f "${CONF_FILE}" ]]; then
  cat > "${CONF_FILE}" <<EOF
server=1
daemon=0
listen=1
printtoconsole=1
upnp=0

rpcuser=${RPC_USER}
rpcpassword=${RPC_PASSWORD}
rpcbind=${RPC_BIND}
rpcallowip=${RPC_ALLOW_IP}
rpcport=${RPC_PORT}

port=${P2P_PORT}
txindex=${TXINDEX}
prune=${PRUNE}
maxconnections=${MAXCONNECTIONS}
wallet=wallet.dat
EOF
fi

for node in "${BOOTSTRAP_NODES[@]}"; do
  node="${node//[[:space:]]/}"
  [[ -z "${node}" ]] && continue
  line="addnode=${node}"
  if ! grep -Fxq "${line}" "${CONF_FILE}"; then
    echo "${line}" >> "${CONF_FILE}"
  fi
done

chown bitcoin:bitcoin "${CONF_FILE}"

chmod 600 "${CONF_FILE}"

extra_args=()
if [[ -n "${EXTRA_ARGS}" ]]; then
  read -r -a extra_args <<< "${EXTRA_ARGS}"
fi

if [[ "${1:-}" == "bullion256d" ]]; then
  exec gosu bitcoin bullion256d \
    -datadir="${DATA_DIR}" \
    -conf="${CONF_FILE}" \
    "${extra_args[@]}"
fi

exec "$@"