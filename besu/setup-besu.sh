#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="/opt/ast-besu"
BESU_IMAGE="hyperledger/besu:26.8.1"

mkdir -p "$BASE_DIR"/{config,nodes}
cp "$SCRIPT_DIR/config/qbftConfigFile.json" "$BASE_DIR/config/qbftConfigFile.json"
cp "$SCRIPT_DIR/docker-compose.yml" "$BASE_DIR/docker-compose.yml"

cd "$BASE_DIR"

echo "[1/4] Generating genesis.json and 4 validator keys..."
docker run --rm \
  -v "$BASE_DIR:$BASE_DIR" \
  "$BESU_IMAGE" \
  operator generate-blockchain-config \
  --config-file="$BASE_DIR/config/qbftConfigFile.json" \
  --to="$BASE_DIR/networkFiles" \
  --private-key-file-name=key

cp "$BASE_DIR/networkFiles/genesis.json" "$BASE_DIR/config/genesis.json"

i=1
for dir in "$BASE_DIR"/networkFiles/keys/*/; do
  mkdir -p "$BASE_DIR/nodes/validator-$i/data"
  cp "${dir}key" "$BASE_DIR/nodes/validator-$i/data/key"
  cp "${dir}key.pub" "$BASE_DIR/nodes/validator-$i/data/key.pub"
  chmod 600 "$BASE_DIR/nodes/validator-$i/data/key"
  i=$((i+1))
done

echo "[2/4] Writing .env with validator-1 bootnode..."
PUB1=$(sed 's/^0x//' "$BASE_DIR/nodes/validator-1/data/key.pub")
cat << ENVEOF > "$BASE_DIR/.env"
BESU_IMAGE=$BESU_IMAGE
BOOTNODE_ENODE=enode://${PUB1}@validator-1:30303
ENVEOF
chmod 600 "$BASE_DIR/.env"

echo "[3/4] Starting 4 Besu QBFT validators..."
docker compose up -d
sleep 10
docker compose ps

echo "[4/4] Verifying Chain ID (expected 0x89f849) and peers (expected 0x3)..."
curl -s -X POST http://127.0.0.1:8545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}'
echo ""
curl -s -X POST http://127.0.0.1:8545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"net_peerCount","params":[],"id":1}'
echo ""
