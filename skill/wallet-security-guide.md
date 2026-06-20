# 🔐 Wallet Security Guide — Solana Wallet Safety Shield

> **Module loaded when:** User asks about best practices, how to secure their wallet, post-compromise recovery, or safe dApp usage.

---

## Table of Contents

1. [Solana Wallet Security Fundamentals](#1-solana-wallet-security-fundamentals)
2. [Phishing Prevention Checklist](#2-phishing-prevention-checklist)
3. [How Not to Get Drained](#3-how-not-to-get-drained)
4. [Safe Usage of Phantom and Other Wallets](#4-safe-usage-of-phantom-and-other-wallets)
5. [What to Do If Compromised](#5-what-to-do-if-compromised)
6. [Hardware Wallet Setup Guide](#6-hardware-wallet-setup-guide)
7. [Advanced Security Practices](#7-advanced-security-practices)
8. [Security Posture Self-Assessment](#8-security-posture-self-assessment)

---

## 1. Solana Wallet Security Fundamentals

### The Three Things You're Protecting

| Asset | What It Is | If Compromised |
|---|---|---|
| **Seed Phrase** | 12 or 24 words that generate all your keys | Attacker has permanent, full access to all wallets derived from it |
| **Private Key** | Single key for one specific wallet | Attacker controls that one wallet only |
| **Device Access** | Access to the device running your wallet app | Attacker can view, but cannot extract seed if device is locked |

### The Trust Hierarchy

```
Seed Phrase (most trusted, most dangerous to leak)
      │
      └─► Private Key (signs transactions)
                │
                └─► Wallet App (Phantom, Solflare, etc.)
                          │
                          └─► dApps (least trusted — verify every one)
```

**Implication:** Protecting your seed phrase protects everything. A compromised dApp connection can only do what you explicitly approve.

### Types of Solana Wallets

| Type | Security | Convenience | Best For |
|---|---|---|---|
| **Hot Wallet** (Phantom, Solflare) | Medium | High | Daily use, small amounts |
| **Hardware Wallet** (Ledger, Trezor) | High | Low | Large holdings, long-term storage |
| **Paper Wallet** | High (if stored securely) | Very Low | Cold storage only |
| **Multisig** (Squads Protocol) | Very High | Low | Team treasuries, large funds |

---

## 2. Phishing Prevention Checklist

Use this before interacting with **any** new dApp, site, or link:

### Before Visiting

```
[ ] Did I find this URL from the official project website or verified social media?
[ ] Did I check the URL for typos, extra characters, or subdomains?
[ ] Did I verify the URL is NOT from a DM, Discord bot, or promoted post?
[ ] Is this URL bookmarked from a previous verified visit?
[ ] Does the SSL certificate match the expected domain?
```

### Before Connecting Wallet

```
[ ] Is the site asking me to connect for a legitimate reason?
[ ] Am I on the correct page (e.g., /swap not /claim-airdrop-now)?
[ ] Have I checked the domain against the official docs?
[ ] Am I using my MAIN wallet or a burner wallet for this interaction?
[ ] Did I check if this dApp is listed on a trusted aggregator (DeFiLlama, etc.)?
```

### Before Approving a Transaction

```
[ ] Do I understand what this transaction does?
[ ] Is the fee amount reasonable (not excessive)?
[ ] Is the receiving address one I recognize?
[ ] Did I check "Show details" to view the full instruction set?
[ ] Is the amount being transferred what I intended?
[ ] Are there any unexpected token account closures?
[ ] Am I approving a delegation or an approval — not just a swap?
```

---

## 3. How Not to Get Drained

These are the most impactful single actions you can take to protect your wallet:

### Rule 1: Use a Burner Wallet

Create a **separate wallet** with minimal funds for interacting with new, unverified dApps.

```
Main Wallet:    Store the bulk of assets — NEVER connect to untrusted sites
Burner Wallet:  Daily trading, new dApps, testing
                Fund with only what you need for the transaction
```

**How to set up a burner in Phantom:**
Settings → Accounts → + (Add New Account)

### Rule 2: Read Every Transaction

Before approving:
- Look at the program being called.
- Check the accounts involved.
- Verify the amounts.
- If anything looks unexpected — **reject and investigate**.

Phantom and Solflare both show transaction simulation previews. **Read them.**

### Rule 3: Revoke Unused Approvals Regularly

Token delegations can be exploited later. Make it a monthly habit:

**Tools for revoking:**
- https://solana.fm → Your Wallet → Token Accounts
- https://step.finance → Portfolio → Approvals
- https://realms.today → Delegations

### Rule 4: Don't Chase Yield You Didn't Research

DeFi protocols offering 500%+ APY are almost always:
- Unsustainable (emissions-funded, will collapse)
- Scams (drain your deposited assets)
- Honeypots (you deposit, you can't withdraw)

**If you haven't spent 30 minutes researching a protocol — don't deposit significant funds.**

### Rule 5: Verify Smart Contract Addresses

Before depositing to any protocol, verify the **contract address** matches what the official documentation states.

```bash
# Example: Verify Jupiter aggregator address
# Official docs: https://docs.jup.ag/
# Claimed address: JUP6LkbZbjS1jKKwapdHNy74zcZ3tLUZoi5QNyVTaV4
# → Check this exact string against docs, not just the first/last characters
```

### Rule 6: Rotate Your Main Wallet Annually

Even with no breach, rotating your primary wallet once a year:
- Limits exposure window.
- Forces you to audit all holdings.
- Gives you a fresh start with no old dApp connections.

---

## 4. Safe Usage of Phantom and Other Wallets

### Phantom — Security Configuration

**Settings to review immediately:**

| Setting | Recommended Value |
|---|---|
| Auto-lock timer | 1 minute or less |
| Biometric unlock | Enable if available |
| Transaction simulations | Always ON |
| Trusted Apps | Review monthly, revoke unused |
| Push notifications | Enable for large outgoing transactions |

**Phantom-specific risks:**
- Phantom's browser extension shares the same session as your browser — be mindful of what other extensions you have installed.
- Mobile app is generally safer than desktop browser extension.

### Safe Extension Hygiene

```
✅ Only install Phantom from phantom.app/download
✅ Audit all other browser extensions quarterly
✅ Remove any extension you haven't used in 30 days
✅ Do not use the same browser profile for work and crypto
✅ Consider a dedicated browser (Firefox) for all crypto activity
```

### Solflare Safety Tips

- Solflare supports Ledger natively — best for users who also want hardware wallet UX.
- Like Phantom, revoke dApp connections regularly.
- Enable email notifications for wallet activity.

### Wallet Backup — Non-Negotiable

```
Seed phrase must be:
  ✅ Written on paper (not typed, not photographed)
  ✅ Stored in a physically secure location (fireproof safe, safety deposit box)
  ✅ Tested by restoring to an empty wallet app
  ✅ NOT stored in:
     - Email drafts
     - Notes app
     - Google Drive / iCloud
     - Password managers (for primary seed)
     - Screenshot gallery
     - Any cloud service
```

### Multiple Seed Phrases for Multiple Risk Levels

```
Wallet 1 — "Hot" wallet      → Small balance, daily use, accept higher risk
Wallet 2 — "Warm" wallet     → Medium balance, verified DeFi, occasional use
Wallet 3 — "Cold" wallet     → Large balance, NO dApp connections, transfers only
           (ideally on Ledger hardware wallet)
```

---

## 5. What to Do If Compromised

### Immediate Triage (First 5 Minutes)

**Priority order:**

1. **Identify if the seed phrase is compromised or just a dApp connection.**
   - dApp connection only → Revoke connections, move assets to new wallet.
   - Seed phrase compromised → The wallet is permanently burned. Move everything NOW before attacker can.

2. **Do NOT panic-click.** Approving additional transactions in a panic makes it worse.

3. **Move assets before revoking connections.** Revoking doesn't stop a compromised seed.

### Recovery Flow

```
SEED PHRASE COMPROMISED
  │
  ├─ Create new wallet on a DIFFERENT device or browser profile
  ├─ Do NOT restore old wallet anywhere
  ├─ Transfer all assets to new wallet as fast as possible
  │   (SOL first for fees, then tokens, then NFTs)
  ├─ Treat old wallet as completely burned
  ├─ Monitor old wallet for any further activity (for reporting)
  └─ Report the incident

ONLY dApp CONNECTION COMPROMISED
  │
  ├─ Open Phantom → Settings → Connected Apps → Revoke all
  ├─ Revoke all token delegations (see tools above)
  ├─ Review transaction history on Solscan for unauthorized transfers
  ├─ If any unauthorized transfers occurred → treat seed as potentially compromised
  └─ Consider moving to a new wallet as precaution
```

### Asset Recovery Priority

When moving assets under urgency:

```
Priority 1:  SOL (needed for transaction fees)
Priority 2:  Stablecoins (USDC, USDT)
Priority 3:  Major tokens (BONK, JTO, WIF, etc.)
Priority 4:  NFTs (slower to transfer, do in batches)
Priority 5:  Small/illiquid tokens (only if time permits)
```

> ⚠️ Moving assets costs SOL in fees. Ensure your new wallet has enough SOL to receive. Send 0.1 SOL first to the new wallet to fund its operations.

### Reporting Channels

| Where to Report | URL |
|---|---|
| Solana Foundation | https://solana.com/report |
| Phantom | In-app: Settings → Support |
| Magic Eden (if NFT stolen) | https://magiceden.io/report |
| GitHub phishing list | https://github.com/solana-labs/phishing-report |
| FBI Internet Crime | https://ic3.gov |

---

## 6. Hardware Wallet Setup Guide

### Why Hardware Wallets?

A hardware wallet (Ledger, Trezor) keeps your private key on a physically isolated device. Even if your computer is completely compromised, the attacker **cannot extract your key** or sign transactions without physical access to the device.

### Ledger + Phantom Setup

1. Purchase from **official Ledger store only** — never from Amazon/eBay (risk of tampered device).
2. Set up Ledger with a **new seed phrase** (do not import an existing software wallet seed).
3. Install the **Solana app** on Ledger via Ledger Live.
4. In Phantom: Settings → Connect Hardware Wallet → Ledger → Follow prompts.
5. Your Phantom wallet is now hardware-backed.

### Hardware Wallet Usage Rules

```
✅ Connect Ledger only to trusted computers
✅ Verify transaction details on the LEDGER SCREEN — not just the computer screen
✅ Buy replacement early — don't let your Ledger be the single point of failure
✅ Store seed phrase in separate secure location from the Ledger device
✅ Enable PIN lockout on device
✅ Update Ledger firmware only from official Ledger Live app
```

---

## 7. Advanced Security Practices

### Multisig with Squads Protocol

For team treasuries or personal large-cap holdings, use multisig:

- **Squads Protocol** (https://squads.so) — leading Solana multisig solution.
- Require M-of-N signatures for any transaction.
- Attacker would need to compromise multiple keys simultaneously.

### Allowlist Addresses

Some advanced wallets support address allowlisting — only pre-approved addresses can receive funds from your wallet. Useful for long-term cold storage.

### Transaction Simulation Before Signing

Before signing any transaction on-chain, you can simulate it:

```bash
# Using Solana CLI
solana transaction-status <TX_SIGNATURE> --url mainnet-beta
```

Or use: https://explorer.solana.com → Simulate Transaction

### Monitoring Your Wallet

Set up alerts for wallet activity:
- **Dialect** (https://dialect.to) — Solana-native notifications
- **Helius Webhooks** — Developer-grade transaction monitoring
- **Step Finance** — Portfolio monitoring with alerts

---

## 8. Security Posture Self-Assessment

Score your current security level:

### Basic (0-3 points — High Risk)

```
[ ] Seed phrase written on paper (1 pt)
[ ] Wallet auto-locks within 5 minutes (1 pt)
[ ] You verify URLs before connecting (1 pt)
```

### Intermediate (4-7 points — Medium Risk)

```
[ ] Using a burner wallet for new dApps (1 pt)
[ ] Transaction simulations enabled (1 pt)
[ ] Monthly review of connected apps (1 pt)
[ ] Do not store seed phrase digitally (1 pt)
```

### Advanced (8-11 points — Low Risk)

```
[ ] Hardware wallet for large holdings (1 pt)
[ ] Dedicated browser for crypto (1 pt)
[ ] Monthly token delegation audit (1 pt)
[ ] Wallet activity monitoring set up (1 pt)
```

### Expert (12+ points — Minimal Risk)

```
[ ] Multisig for significant assets (1 pt)
[ ] Separate device for crypto (1 pt)
[ ] Annual wallet rotation schedule (1 pt)
[ ] Security incident response plan documented (1 pt)
```

---

**Scoring:**
- 0–4: Take immediate action — high risk of loss.
- 5–8: Decent baseline — implement intermediate steps.
- 9–12: Good security posture — focus on monitoring.
- 13+: Excellent — review and maintain practices regularly.

---

> **Next:** If your wallet is already compromised, load `scam-detection.md` for emergency response. If a specific transaction was involved, load `transaction-debugger.md`.
