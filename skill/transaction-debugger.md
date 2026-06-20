# 🔧 Transaction Debugger — Solana Wallet Safety Shield

> **Module loaded when:** User reports a failed transaction, stuck withdrawal, wrong address, or network/RPC error.

---

## Table of Contents

1. [Why Solana Transactions Fail](#1-why-solana-transactions-fail)
2. [Stuck Withdrawal Issues](#2-stuck-withdrawal-issues)
3. [Wrong Address Auto-Fill Problems](#3-wrong-address-auto-fill-problems)
4. [RPC and Network Failure Explanations](#4-rpc-and-network-failure-explanations)
5. [Step-by-Step Debugging Flow](#5-step-by-step-debugging-flow)
6. [Common Error Codes Reference](#6-common-error-codes-reference)
7. [Recovery Actions by Failure Type](#7-recovery-actions-by-failure-type)

---

## 1. Why Solana Transactions Fail

Solana transactions can fail at multiple layers — network, program, or wallet-level. Each failure type has a distinct cause and resolution.

### A. Insufficient SOL for Transaction Fees

Solana charges a small fee (typically 0.000005 SOL per signature) for every transaction.

**Cause:** Your wallet has SOL, but after accounting for rent-exempt balances in token accounts, there's not enough for fees.

**Fix:**
- Ensure you have at least **0.01 SOL** available for fees at all times.
- Never send 100% of your SOL — always leave a buffer.

---

### B. Blockhash Expired

Every Solana transaction includes a recent **blockhash** — a reference to a recent block. If the transaction isn't confirmed within ~60 seconds, the blockhash expires and the transaction is automatically dropped.

**Cause:**
- Network congestion → validators busy → your tx dropped.
- Slow RPC node → transaction submission delayed.
- Wallet app waited too long before broadcasting.

**Fix:**
- Retry the transaction — your wallet should allow resending.
- Switch to a faster RPC (see Section 4).
- Use **priority fees** to move to the front of the queue.

---

### C. Simulation Failed

Before broadcasting, wallets simulate the transaction. If simulation fails, the tx is rejected.

**Common simulation failure reasons:**

| Error | Cause |
|---|---|
| `InsufficientFundsForRent` | Token account creation requires rent-exempt balance |
| `InvalidAccountOwner` | Wrong program owns the account |
| `AccountNotFound` | Destination token account doesn't exist |
| `Custom program error 0x1` | Usually: amount exceeds available balance |
| `0x1770` to `0x177x` | Jupiter slippage exceeded |

---

### D. Slippage Exceeded

Decentralized swaps estimate output amounts. If the actual output differs from the estimate beyond your slippage tolerance, the tx fails.

**Cause:** Market moved between transaction creation and execution.

**Fix:**
- Increase slippage tolerance (1% → 3% or higher for low-liquidity tokens).
- Use limit orders instead of market orders for large trades.
- Break large swaps into smaller chunks.

---

### E. Program / Smart Contract Error

The on-chain program rejected the transaction.

**Cause:** The instruction data sent to the program violates a constraint — e.g., wrong authority, wrong token, expired time lock.

**Fix:** Check the specific program error code (see Section 6). Usually means you need to wait, use the right account, or the action is simply not permitted.

---

### F. Account Already In Use / Closed

**Cause:** You tried to interact with an account that was closed (rent reclaimed) or is already being used by another operation.

**Fix:** Wait for the previous operation to finalize, or recreate the token account.

---

## 2. Stuck Withdrawal Issues

Withdrawals from centralized exchanges (CEX) to Solana wallets are the most common "stuck transaction" reports.

### CEX → Phantom/Solflare Withdrawal Stuck

**Step 1: Check the CEX status**
- Log in to the exchange → Withdrawal History → Find your transaction.
- Status: **Pending** → Exchange hasn't broadcast yet.
- Status: **Processing** → Exchange has signed, awaiting network.
- Status: **Completed** → Exchange says done — now check on-chain.

**Step 2: Find the transaction hash**
- On the exchange history, click the transaction → find the **TxID / Hash**.
- If no hash is provided yet: the exchange hasn't submitted it yet — wait.

**Step 3: Check on-chain**
- Go to https://solscan.io or https://explorer.solana.com
- Paste the **TxID** — not your wallet address.
- If the TX shows **Success** → funds are on-chain. Refresh your wallet app.
- If the TX shows **Failure** → see Section 7 for recovery.
- If the TX doesn't appear → network propagation delay or RPC lag — wait 2 minutes, retry.

**Step 4: Wallet not showing balance after success**

- Disconnect and reconnect your wallet.
- Switch RPC endpoint (often causes display lag).
- Check the wallet address on Solscan directly — if balance is there, it's a display bug.

**Common CEX-specific issues:**

| Exchange | Known Issue | Fix |
|---|---|---|
| Binance | Withdrawal delayed during high volume | Wait 30 min, then contact support |
| Coinbase | Sometimes sends via wrong network | Verify destination is Solana (SOL) not ETH |
| OKX | Occasional RPC lag causing "lost" display | Check Solscan with TxID |
| Kraken | SOL withdrawals routed through internal system | Allow up to 2 hours |

---

## 3. Wrong Address Auto-Fill Problems

### Clipboard Hijacking

**What happens:**
- Malware on your computer monitors your clipboard.
- When you copy a wallet address, the malware replaces it with the attacker's address.
- You paste what you think is your address, but it's the attacker's.

**How to detect:**
1. Copy your destination address.
2. Paste it into **Notepad** or a text editor first.
3. Compare **character by character** — especially first 4 and last 4 characters.
4. Then paste into the wallet.

**How to prevent:**
- Never use clipboard for large transactions without verification.
- Use QR codes instead of text addresses where possible.
- Bookmark your own address and copy from the bookmark.
- Run antivirus / malware scan if suspicious.

---

### Address Poisoning Attack

**What happens:**
1. You previously sent SOL to address `ABC...XYZ`.
2. Attacker creates a new wallet `ABC...YYY` (same first 4, different last 4).
3. Attacker sends you a tiny amount of SOL from `ABC...YYY`.
4. It now appears in your transaction history near the real address.
5. You click the "from" address in history to copy → accidentally copy the attacker's address.
6. You send funds to the poisoned address.

**How to prevent:**
- **Never copy addresses from your transaction history.**
- Always copy from your own saved contacts or the recipient's verified channel.
- Always verify the **full address** — all 32-44 characters.

---

### Auto-Complete / Browser Extension Risk

Some browser extensions or wallets offer address auto-complete. These can be:
- Manipulated by a malicious extension.
- Outdated if the recipient changed their address.

**Rule:** Treat auto-completed addresses as **untrusted** — always verify from the source.

---

## 4. RPC and Network Failure Explanations

### What Is an RPC Node?

RPC (Remote Procedure Call) nodes are the servers your wallet connects to in order to submit transactions and query the blockchain. If your RPC node is overloaded, slow, or down — your transactions will fail or lag.

### Signs of RPC Issues

- Wallet shows "loading" for extended periods.
- Transaction sent but never confirmed.
- Wallet shows wrong balance.
- Swap fails repeatedly even on normal-sized trades.
- Error: `429 Too Many Requests` or `503 Service Unavailable`.

### RPC Failure vs. Network Congestion

| Symptom | Likely Cause |
|---|---|
| All wallets affected, DEXs slow | Network congestion |
| Only your wallet affected | RPC node issue |
| Balance displays wrong | RPC lag |
| TX not found anywhere | RPC didn't broadcast properly |

### Switching RPC Endpoints

**Phantom:**
- Settings → Developer Settings → Change Network → Custom RPC

**Solflare:**
- Settings → Network → Add Custom RPC

**Recommended Free RPC Endpoints:**
```
Mainnet (Official):  https://api.mainnet-beta.solana.com
Helius (Free tier):  https://rpc.helius.xyz/?api-key=YOUR_KEY
QuickNode:           Get free tier at quicknode.com
Alchemy:             Get free tier at alchemy.com/solana
GenesysGo:           https://ssc-dao.genesysgo.net
```

> **For production agents:** Use a paid RPC provider (Helius, QuickNode, or Alchemy). Free RPC is rate-limited and unreliable under load.

### Priority Fees

During network congestion, transactions with higher priority fees are processed first.

**How to set:**
- Phantom: Transaction fee → enable "Turbo" or custom priority.
- Solflare: Advanced settings → Priority fee.
- Manually: Add a `setComputeUnitPrice` instruction to your transaction.

```
Low:     1,000 microlamports/cu  (default)
Medium:  50,000 microlamports/cu (normal congestion)
High:    500,000 microlamports/cu (peak congestion)
Max:     1,000,000+ microlamports/cu (urgent)
```

---

## 5. Step-by-Step Debugging Flow

Use this flow for any transaction issue:

```
START
  │
  ├─ Do you have a Transaction ID (TxID)?
  │    YES → Go to Solscan / Explorer → paste TxID
  │    NO  → Check wallet history for pending/failed tx
  │
  ├─ What does Solscan show?
  │    "Success" → Funds are on-chain. Refresh wallet, switch RPC.
  │    "Failed"  → Note the error. Go to Section 6.
  │    "Not Found" → TX wasn't broadcast. Wait 2 min. Retry.
  │
  ├─ Is this a CEX withdrawal?
  │    YES → Check CEX withdrawal status first.
  │           CEX Pending → Wait, contact CEX support after 2 hours.
  │           CEX Complete → Check TxID on-chain.
  │    NO  → Continue below.
  │
  ├─ Did the transaction fail with an error?
  │    Blockhash expired → Retry with current blockhash.
  │    Slippage exceeded → Increase slippage tolerance.
  │    InsufficientFunds → Add more SOL for fees.
  │    Simulation failed → Check program error code (Section 6).
  │
  ├─ Is the wallet balance wrong?
  │    Switch RPC endpoint → Reconnect wallet → Refresh.
  │
  └─ Still stuck?
       → Contact the dApp/DEX support with your TxID.
       → Contact your CEX support.
       → Post in Solana Discord with TxID for community help.
```

---

## 6. Common Error Codes Reference

| Error | Code | Meaning | Fix |
|---|---|---|---|
| Blockhash not found | `BlockhashNotFound` | TX expired | Retry transaction |
| Insufficient funds | `InsufficientFundsForFee` | Low SOL balance | Add SOL |
| Account not found | `AccountNotFound` | Destination has no token account | Create ATA first |
| Invalid account owner | `InvalidAccountOwner` | Wrong program ownership | Use correct program |
| Slippage exceeded | `0x1770` (Jupiter) | Price moved too much | Increase slippage |
| Program error | `Custom(N)` | Program-specific logic rejected | Check program docs |
| Simulation failed | `SendTransactionPreflightFailure` | Pre-check failed | See simulation errors above |
| Rate limited | `429` | RPC overloaded | Switch RPC |
| Node behind | `SlotSkipped` | Validator lagging | Wait or switch RPC |

---

## 7. Recovery Actions by Failure Type

### Failed Transaction — Funds Not Sent

Good news: if the transaction failed, **funds were NOT sent**. They remain in your wallet.

- Check your balance on Solscan to confirm.
- Retry with adjusted settings (slippage, priority fee).
- No further action needed if balance is intact.

### Stuck Transaction — Not Confirmed / Not Dropped

- Solana typically drops unconfirmed transactions within ~60 seconds.
- If your wallet still shows it as pending: wait, then refresh.
- **Do NOT resend** before the first transaction times out — you may double-spend.

### Sent to Wrong Address

- If sent to a wrong address that you own (typo in your own addresses): recover by importing that wallet.
- If sent to a completely wrong address you don't control: **funds are likely unrecoverable**. Solana has no reversal mechanism.
- Contact the recipient if you know them.
- File a report for record-keeping — no guarantee of recovery.

### CEX Withdrawal That Never Arrived

1. Get the TxID from the CEX.
2. Check on Solscan.
3. If success on-chain → contact CEX — they sent it. Your wallet should show it.
4. If failed on-chain → contact CEX immediately — they may need to rebroadcast.
5. If not found → CEX never submitted it. Open a support ticket.

---

> **Next:** If the failed transaction involved a suspicious token or URL, load `token-analysis.md`. If you suspect your wallet was compromised, load `scam-detection.md`.
