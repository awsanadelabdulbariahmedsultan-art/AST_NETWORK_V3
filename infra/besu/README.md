# Hyperledger Besu QBFT Template

This directory contains a **template** `genesis-template.json` for running a private Hyperledger Besu QBFT consortium network.

Before starting production validators:
1. Generate validator keys offline using `besu operator generate-blockchain-config`.
2. Replace `extraData` and `alloc` strictly with your generated validator addresses.
3. Never commit private validator keys to Git.
