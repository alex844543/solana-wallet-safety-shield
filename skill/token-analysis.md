# 🪙 Token Analysis — Solana Wallet Safety Shield

> **Module loaded when:** User asks about a token's safety, received an airdrop, wants to understand dust attacks, or needs to evaluate a new token.

---

## Table of Contents

1. [How to Detect Scam Tokens](#1-how-to-detect-scam-tokens)
2. [Fake Airdrop Risks](#2-fake-airdrop-risks)
3. [Liquidity and Mint Authority Checks](#3-liquidity-and-mint-authority-checks)
4. [Dust Token Explanation](#4-dust-token-explanation)
5. [Safe vs. Unsafe Token Behavior Patterns](#5-safe-vs-unsafe-token-behavior-patterns)
6. [Token Safety Checklist](#6-token-safety-checklist)

---

## 1. How to Detect Scam Tokens

Scam tokens on Solana are designed to look valuable while actually extracting value from users. They fall into several categories:

### Category A: Value-Extraction Tokens

These tokens appear legitimate until you try to sell:

| Signal | Explanation |
|---|---|
| **Honeypot** | You can buy but cannot sell — sell function is blocked in the contract |
| **Max sell limit** | Selling more than X% triggers a revert or high fee |
| **Hidden fee on sell** | Contract takes 50–99% of your sell as a "fee" |
| **Freeze authority enabled** | Project can freeze your token account, preventing transfers |

### Category B: Impersonation Tokens

- Token name is **"USDC"** but the mint address is not Circle's official USDC mint.
- Token name is **"SOL"** or **"Wrapped SOL"** but is a fake mint.
- Token logo is a copy of a legitimate project.

> ⚠️ **Always verify by mint address, not by name or logo.**

**Official mint addresses (verify these):**
```
USDC  → EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v
USDT  → Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB
SOL   → So11111111111111111111111111111111111111112  (Wrapped SOL)
```

### Category C: Rug-Pull Tokens

Pattern:
1. Team creates token, mints 100% supply.
2. Seeds a small liquidity pool (e.g., 10 SOL + 1M tokens).
3. Promotes heavily on Twitter/Telegram.
4. As buyers enter, price rises.
5. Team removes all liquidity — price drops to zero instantly.
6. Team wallet dumps held tokens.

**Red flags:**
- Token launched < 48 hours ago.
- LP (liquidity pool) is not locked.
- Top 10 wallets hold > 50% of supply.
- Dev wallet can be traced to previous rug-pulls.

---

## 2. Fake Airdrop Risks

Fake airdrops are one of the most common vectors on Solana due to the near-zero cost of sending SPL tokens.

### How Fake Airdrops Work

**Step 1:** Attacker mints millions of tokens at near-zero cost.

**Step 2:** Attacker mass-sends tokens to thousands of wallets — often targeting wallets that hold known assets (BONK holders, Saga owners, etc.).

**Step 3:** Metadata contains a URL: `"Visit X to claim your $5,000 reward!"`

**Step 4:** You visit the URL, connect wallet, approve a transaction — funds drained.

**Step 5 (alternative):** The token itself has **freeze or close authority** — interacting triggers a malicious instruction.

### Safe Handling of Unsolicited Tokens

```
✅ Ignore the token entirely — do not interact
✅ Do NOT visit any URL in the token's metadata
✅ Do NOT attempt to sell (some are honeypots designed to cost you gas)
✅ Check the token on Solscan before any action
✅ If spam — burn the token account to reclaim rent (0.002 SOL)
```

### Burning Spam Tokens Safely

Burning reclaims the SOL rent locked in the token account. It is safe **only if:**

- The token has **no freeze authority** (check on Solscan)
- You use a trusted burn tool (e.g., Solana.fm, Squads)
- You are NOT visiting a burn URL from the token's metadata

---

## 3. Liquidity and Mint Authority Checks

These two checks tell you 90% of what you need to know about a token's legitimacy.

### Mint Authority Check

**What it is:** The mint authority is the account that can create (mint) new tokens indefinitely.

| Status | What It Means |
|---|---|
| **Revoked** | No one can mint new tokens — supply is fixed. ✅ |
| **Held by team multisig** | Team can mint — acceptable only if you trust them |
| **Held by single wallet** | Any one person can inflate supply → sell pressure risk ⚠️ |
| **Held by unknown wallet** | High risk — anonymous minting capability 🚨 |

**How to check:**
1. Find the token's mint address.
2. Go to https://solscan.io/token/[mint-address]
3. Under "Token Info" → look for **"Mint Authority"**
4. If it shows `None` or is a well-known program (e.g., governance multisig) → safer.

### Freeze Authority Check

**What it is:** Ability to freeze a token account — preventing the holder from moving that token.

| Status | What It Means |
|---|---|
| **Revoked** | Your tokens cannot be frozen. ✅ |
| **Active** | Project can freeze your token account at will 🚨 |

**How to check:** Same as above — Solscan → Token Info → **"Freeze Authority"**

### Liquidity Check

Liquidity = how much SOL/USDC is paired against the token in a pool.

| Liquidity Level | Risk Assessment |
|---|---|
| > $500K | Generally healthy for mid-cap tokens |
| $50K – $500K | Acceptable for small-cap, higher volatility |
| < $50K | Very easy to manipulate price — high risk |
| < $5K | Near-rug territory — do not trade |
| $0 (no pool) | Cannot sell — extreme danger |

**How to check:**
- https://birdeye.so → search token → Liquidity tab
- https://raydium.io/liquidity → check pool existence

**Liquidity lock check:**
- Locked LP means the project cannot remove liquidity for a set period.
- Check at: https://app.streamflow.finance or https://gitbook.dexscreener.com

---

## 4. Dust Token Explanation

### What Is a Dust Attack?

A **dust attack** involves sending a tiny amount of a token (or SOL) to a wallet — often fractions of a cent.

**Purpose:**
- **Tracking:** By sending unique dust amounts, an attacker can link wallet clusters together (deanonymizing users across wallets).
- **Luring:** Dust with metadata pointing to a "claim more tokens here" URL.
- **Phishing trigger:** Interacting with the dust token initiates a malicious flow.

### Why Solana Is Targeted

Solana's low fees mean an attacker can dust 100,000 wallets for under $50. It is economically viable at scale.

### How to Respond to Dust

| Action | Safe? |
|---|---|
| Ignore it entirely | ✅ Yes |
| Check what it is on Solscan | ✅ Yes (view only — don't interact) |
| Burn the token account | ✅ Yes (if freeze authority is revoked) |
| Send the dust to someone else | ⚠️ No — you extend the tracking chain |
| Visit any URL in metadata | 🚨 Never |
| Try to swap it | ⚠️ Risk — may trigger malicious contract |

### Identifying Dust Tokens

```
- Very small amount (< $0.01 equivalent)
- Token name contains a URL or promotional text
- Sent to you without any prior interaction
- Token has no trading history on DEXs
- Metadata shows external links
```

---

## 5. Safe vs. Unsafe Token Behavior Patterns

### ✅ Safe Token Characteristics

```
✅ Mint authority revoked
✅ Freeze authority revoked
✅ Contract verified and open-source
✅ Liquidity locked for > 6 months
✅ Token listed on Coingecko / CMC with history
✅ Multiple DEX pools with deep liquidity
✅ Active GitHub repository with commit history
✅ Team KYC'd or publicly known
✅ No sudden supply changes in transaction history
✅ Sells work without unusual fees
```

### 🚨 Unsafe Token Characteristics

```
🚨 Mint authority held by single wallet
🚨 Freeze authority active
🚨 Contract not verified
🚨 Liquidity unlocked or < 30-day lock
🚨 Top 3 wallets hold > 60% of supply
🚨 Token sent to you unsolicited
🚨 Cannot find on any reputable aggregator
🚨 Metadata points to external URL
🚨 No LP or extremely thin LP
🚨 Project team anonymous with no history
🚨 Launched < 72 hours ago with rapid promotion
```

### Pattern: Legitimate vs. Scam Token Distribution

**Legitimate token supply distribution (example):**
```
Team/Dev:      15%  (locked 12+ months)
Investors:     20%  (locked 6+ months)
Public:        40%  (circulating)
Treasury:      15%  (multisig controlled)
Ecosystem:     10%  (vested)
```

**Scam token supply distribution (common):**
```
Dev wallet:    60-90%  (unlocked, ready to dump)
Fake "liquidity": 10-30%  (will be rug-pulled)
Public:        < 10%
```

---

## 6. Token Safety Checklist

Run this checklist before interacting with any token:

```
[ ] I found this token through an official announcement (not DM / Discord bot)
[ ] I verified the mint address matches the official project documentation
[ ] Mint authority is revoked OR held by a known multisig
[ ] Freeze authority is revoked
[ ] Liquidity > $50K and is locked
[ ] Top holders do not control > 50% of supply
[ ] Token has verifiable trading history (> 7 days)
[ ] I can find the token on Coingecko, Birdeye, or Dexscreener legitimately
[ ] No metadata URL present (for airdrops)
[ ] I did NOT receive this token unsolicited
[ ] I can successfully sell a small test amount before going all-in
```

---

## Quick Reference: Token Analysis Tools

| Tool | Use Case | URL |
|---|---|---|
| Solscan | Mint/freeze authority, supply | solscan.io |
| Birdeye | Price, liquidity, holders | birdeye.so |
| Dexscreener | Pool info, liquidity lock | dexscreener.com |
| RugCheck | Automated risk score | rugcheck.xyz |
| Solana Token List | Official token registry | github.com/solana-labs/token-list |

---

> **Next:** If you received this token via a suspicious transaction, load `transaction-debugger.md`. If your wallet was accessed without permission, load `scam-detection.md`.
