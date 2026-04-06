# Bullion256 Docker Build Notes

This stack builds and runs Bullion256 from the upstream repository:

https://github.com/Bullion256/bullion256

## What this build does

- Uses Debian 13 `trixie-slim` (latest stable Debian at this time), pinned by image digest.
- Uses a Debian snapshot date so `apt` package resolution is reproducible.
- Pins Bullion256 source to tag `v1.0.1-linux-wallet` and commit `c39f1fed7422192b6eed7f72a0310e0734477d6e`.
- Pins Berkeley DB `6.2.32.NC` by checksum and builds it statically for wallet support.
- Builds `bullion256d`, `bitcoin-cli`, and `bitcoin-tx`.
- Enables wallet support and explicitly allows incompatible Berkeley DB.
- Disables UPnP and NAT-PMP at configure time, and writes `upnp=0` in runtime config.
- Skips tests and benchmarks.

## Files in this stack

- `Dockerfile`: multi-stage reproducible build.
- `docker-compose.yml`: compose service and runtime wiring.
- `docker-entrypoint.sh`: config generation and daemon startup.

## Build

Preferred build command:

```bash
docker compose --progress=plain build --build-arg MAKE_JOBS=$(nproc)
```

Only force `MAKE_JOBS=1` if you hit an actual compatibility/build instability issue.

Rebuild without cache:

```bash
docker compose --progress=plain build --no-cache --build-arg MAKE_JOBS=$(nproc)
```

## Run

Start:

```bash
docker compose up -d
```

Logs:

```bash
docker compose logs -f bullion256
```

Stop:

```bash
docker compose down
```

## Runtime defaults

- Service name: `bullion256`
- Container name: `bullion256d`
- Container user: `bitcoin`
- Datadir: `/home/bitcoin/.bitcoin`
- Config file: `/home/bitcoin/.bitcoin/bitcoin.conf`
- Host bind mount: `./dot-bullion256`

Mainnet ports:

- P2P: `8368`
- RPC: `8332`

RPC is not published to host by default.

## Environment variables

- `BULLION256_RPC_USER`
- `BULLION256_RPC_PASSWORD`
- `BULLION256_P2P_PORT`
- `BULLION256_RPC_PORT`
- `BULLION256_RPC_BIND`
- `BULLION256_RPC_ALLOW_IP`
- `BULLION256_TXINDEX`
- `BULLION256_PRUNE`
- `BULLION256_MAXCONNECTIONS`
- `BULLION256_BOOTSTRAP_NODES`
- `BULLION256_EXTRA_ARGS`

Default bootstrap node:

- `seed.bullion256.org:8368`

The entrypoint writes config on first boot only, then leaves existing config untouched.

## CLI examples

Get blockchain info:

```bash
docker compose exec -u bitcoin bullion256 bitcoin-cli \
  getblockchaininfo
```

Get wallet balance:

```bash
docker compose exec -u bitcoin bullion256 bitcoin-cli \
  getbalance
```

Create a new address:

```bash
docker compose exec -u bitcoin bullion256 bitcoin-cli \
  getnewaddress
```

## Notes for future me

- This build intentionally keeps wallet support on.
- Tests are intentionally skipped.
- Build only compiles src targets bullion256d, bitcoin-cli, and bitcoin-tx.
- UPnP is fully disabled.
- NAT-PMP is also disabled.
- Bullion256 v1.0.1-linux-wallet currently needs placeholder files before autogen:
  src/qt/Makefile, src/qt/test/Makefile, src/test/Makefile.
- If a local config already exists in `./dot-bullion256`, the entrypoint does not overwrite it.