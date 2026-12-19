# Tokenomics & Proof-of-Reserve Template

*(Update with your finalized audited figures prior to Mainnet launch.)*

| Parameter | Default Template Value |
| :--- | :--- |
| Token Name | AST Network Token |
| Symbol | `AST` |
| Standard | ERC-20 (+ Burnable, Pausable, Permit) |
| Decimals | `18` |
| Max Supply (Hard Cap) | `1,000,000,000 AST` |
| Initial / Circulating Template | `250,000,000 AST` |
| Governance | `ASTMultiSig` (M-of-N) |

## Proof-of-Reserve Methodology
`ASTGoldTreasury.sol` stores timestamped attestations containing `goldOuncesScaled1e4` and a `reportUri` pointing to an independent custodian audit report. No reserve backing is claimed on-chain until an authorized `AUDITOR_ROLE` submits a verified attestation.
