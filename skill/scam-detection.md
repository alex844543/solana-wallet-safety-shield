# 🚨 Scam Detection — Solana Wallet Safety Shield

> **Module loaded when:** User reports being scammed, suspects phishing, notices wallet drain, or encounters a suspicious app/link.

---

## Table of Contents

1. [Phishing Detection Rules](#1-phishing-detection-rules)
2. [Fake App Warning Signs](#2-fake-app-warning-signs)
3. [Seed Phrase Leak Scenarios](#3-seed-phrase-leak-scenarios)
4. [Wallet Drain Attack Patterns](#4-wallet-drain-attack-patterns)
5. [Emergency Response Guide](#5-emergency-response-guide)
6. [Post-Incident Checklist](#6-post-incident-checklist)

---

## 1. Phishing Detection Rules

Phishing attacks on Solana mimic legitimate platforms to steal wallet access. Apply these rules to every site, link, or app before connecting your wallet.

### URL Verification Rules

| Rule | Safe | Dangerous |
|---|---|---|
| Domain matches exactly | `phantom.app` | `phantom-wallet.app`, `ph4ntom.app` |
| Uses HTTPS | ✅ | HTTP only = immediate red flag |
| No extra subdomains | `jup.ag` | `jup.ag.malicious.xyz` |
| Official link source | Coingecko, official Twitter | Discord DMs, Telegram messages |
| No URL shorteners | `magiceden.io/...` | `bit.ly/magiceden` |

### Behavioral Phishing Signs

- Site **immediately asks** you to connect wallet on load — no browsing, no context.
- Site asks you to **sign a transaction for "verification"** or **"authentication"**.
- Pop-up says your wallet needs to be **"updated"** or **"validated"**.
- Site mimics a known DEX/NFT marketplace but the **UI feels slightly off**.
- Discord/Telegram bot sends you a **"mint link"** with urgency ("only 2 minutes left!").
- Google ad appears above a legitimate site — **always scroll past ads** to the real URL.

### Domains to Verify Before Connecting

```
Phantom       → phantom.app
Solflare      → solflare.com
Jupiter       → jup.ag
Magic Eden    → magiceden.io
Raydium       → raydium.io
Orca          → orca.so
Tensor        → tensor.trade
Marinade      → marinade.finance
```

> ⚠️ **Rule of thumb:** If a link came from a DM, a Discord bot, or a promoted post — treat it as hostile until verified independently.

---

## 2. Fake App Warning Signs

### Mobile App Red Flags

- App is not listed on the **official developer's website**.
- Publisher name doesn't match (e.g., "Phantom LLC" vs "Phantom Labs Inc").
- **Low download count** (< 10K) for a supposedly major wallet.
- App requests **camera, contacts, or SMS permissions** — wallets don't need these.
- **Recent release date** (< 6 months ago) for a supposedly established product.
- User reviews mention **"lost funds"** or **"seed phrase asked"**.

### Browser Extension Red Flags

- Extension not from Chrome Web Store or Firefox Add-ons official listing.
- Extension asks for permission to **"read and change all your data on websites"** beyond normal scope.
- Installed from a **ZIP file or external link** rather than the extension store.
- Extension prompts for seed phrase on first launch.

### dApp / Website Red Flags

- **Source code is a clone** of a real project but with different contract addresses.
- Smart contract address is **not listed** on the project's official docs or GitHub.
- "Mint" or "claim" page appeared **suddenly on social media** before any announcement.
- Tokenomics page is **copy-pasted** from another project with names changed.

---

## 3. Seed Phrase Leak Scenarios

Your seed phrase (12 or 24 words) is the **master key** to your wallet. Losing it = losing everything. No recovery possible.

### Common Leak Vectors

#### Support Impersonation
- Attacker poses as **Phantom, Solana Foundation, or project support** in Discord.
- Asks you to go to a **"support portal"** and enter your seed phrase to verify ownership.
- **Reality:** No legitimate support ever asks for your seed phrase.

#### Fake Wallet Restore Sites
- Google result shows `restore-phantom-wallet.com` → you enter 12 words → wallet instantly drained.
- **Always restore wallets from within the official app only.**

#### "Sync" Scams
- Message says your wallet needs to be **"synced"** with a new version.
- Directs to a site that requests seed phrase for migration.

#### Screen Sharing Attacks
- Attacker provides **"technical support"** via remote screen share.
- Instructs you to open your wallet settings → **watches as you navigate to seed phrase**.
- May pretend to be fixing a transaction issue.

#### Clipboard Malware
- Malware replaces copied text with attacker's wallet address.
- Less common on Solana but exists — **always double-check the first and last 4 characters** of any address before sending.

### Seed Phrase Safety Rules

```
✅ Never enter seed phrase on any website
✅ Never type it in a chat, email, or support ticket
✅ Never photograph it
✅ Store offline only (paper or metal backup)
✅ Never share screen with seed phrase visible
✅ If you must store digitally — use an encrypted offline device
```

---

## 4. Wallet Drain Attack Patterns

### Pattern 1: Malicious Transaction Approval

**How it works:**
1. User connects wallet to a phishing dApp.
2. dApp triggers a `setComputeUnitLimit` + `transfer` transaction disguised as "minting" or "claiming."
3. User approves without reading — wallet drained instantly.

**What to check in every transaction prompt:**
- Who is the **fee payer**?
- What **programs** are being invoked? (Legitimate mints use known program IDs.)
- Are **token accounts** being closed or transferred?
- Is the **amount** larger than expected?

### Pattern 2: Token Approval Exploit

**How it works:**
- dApp asks you to **delegate token approval** (similar to ERC-20 `approve`).
- Approval grants the dApp's account access to transfer tokens on your behalf.
- Attacker later calls `transferFrom`-equivalent to drain approved tokens.

**Prevention:**
- Revoke all token delegations regularly at: **https://solana.fm** → Your wallet → Token Accounts → Revoke

### Pattern 3: NFT-Triggered Drain

**How it works:**
- Attacker sends you an NFT (free, unsolicited).
- NFT metadata points to a site — visiting triggers a wallet connection + malicious tx.
- Or: the NFT itself has on-chain instructions embedded in metadata.

**Rule:** Never **visit links embedded in unsolicited NFT metadata**.

### Pattern 4: Fake Token Claim

**How it works:**
- Token airdropped to thousands of wallets.
- Metadata contains a URL: "Go here to claim your reward."
- Claim site requests wallet connect + signs a drain transaction.

### Pattern 5: Account Takeover via Compromised dApp

**How it works:**
- A previously trusted dApp gets **compromised** (e.g., frontend hack).
- Visiting the old, bookmarked URL now serves malicious JS.
- Connecting wallet triggers unauthorized transaction.

**Examples in the wild:** Several major Solana DEX front-ends were compromised in 2023 via CDN script injection.

---

## 5. Emergency Response Guide

> **Use this if you suspect an active or recent wallet attack.**

### Step 1 — Stop All Activity

```
❌ Do NOT approve any pending transactions.
❌ Do NOT disconnect and reconnect — that can re-trigger malicious prompts.
❌ Do NOT send SOL "to yourself" to test — drainer may intercept.
```

### Step 2 — Assess Damage

1. Open **Solscan.io** or **Solana Explorer**.
2. Paste your wallet address.
3. Review the last 10 transactions:
   - Look for unexpected outgoing transfers.
   - Look for token account closures.
   - Look for delegations you didn't set.

### Step 3 — Revoke All Connected Apps

**Phantom:**
- Settings → Connected Apps → Revoke all connections

**Solflare:**
- Settings → Trusted Apps → Remove all

### Step 4 — Move Remaining Assets

If your seed phrase is NOT compromised but you connected to a malicious dApp:

1. Create a **brand new wallet** (new seed phrase, written down on paper).
2. Transfer ALL remaining assets to the new wallet.
3. Do this **before** doing anything else.

> ⚠️ If your seed phrase IS compromised — any funds moved will follow you. The wallet is permanently burned. Create new wallet first, move assets, never use the old seed phrase again.

### Step 5 — Revoke Token Delegations

1. Go to https://solana.fm or https://realms.today/
2. Connect your wallet.
3. Check all token accounts for active delegations.
4. Revoke any delegation you did not intentionally set.

### Step 6 — Report

| Platform | Report Link |
|---|---|
| Phantom | https://phantom.app/report |
| Solana Foundation | https://solana.com/report |
| Magic Eden | https://magiceden.io/report |
| GitHub (phishing list) | https://github.com/solana-labs/phishing-report |

---

## 6. Post-Incident Checklist

```
[ ] Wallet activity reviewed on Solscan
[ ] All dApp connections revoked
[ ] Token delegations checked and revoked
[ ] Assets moved to new wallet (if seed compromised)
[ ] Old wallet address flagged / do not reuse
[ ] Incident reported to relevant platform
[ ] Browser extensions audited (remove unknown extensions)
[ ] Anti-malware scan run on device
[ ] Seed phrase storage method reviewed — move offline if needed
[ ] Notifications enabled on new wallet for activity monitoring
```

---

> **Next:** If a suspicious token was involved, load `token-analysis.md`. If a transaction was involved, load `transaction-debugger.md`.
