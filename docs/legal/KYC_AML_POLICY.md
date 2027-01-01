# KYC / AML Policy Framework

> **DRAFT — FOR LICENSED UAE LEGAL REVIEW ONLY.** Entity reference: **AWSAN DEW FOR MARKETING SERVICES** (UAE — trade name pending issuance). This entity provides marketing/technology services only and is NOT a licensed broker-dealer, custodian, investment advisor, or VASP.

## 1. Technical Gate
`markets-proxy` enforces `KYC_REQUIRED=true` and `KYC_APPROVED_WALLETS` allowlisting before any order endpoint can be executed.

## 2. Compliance Responsibility
Customer onboarding, sanctions screening (OFAC/UN/UAE EOCN), and custody MUST be conducted by an appropriately licensed financial partner or regulated entity before enabling live order routing.
