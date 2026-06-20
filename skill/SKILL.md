# 🛡️ SKILL: solana-wallet-safety-shield
# Entry Point — Intent Router

## Skill Identity

**Name:** `solana-wallet-safety-shield`  
**Version:** 1.0.0  
**Purpose:** Detect scams, analyze suspicious tokens, debug transactions, and guide Solana wallet security.  
**Loading Strategy:** Progressive — load only the module matched by intent.

---

## How to Use This Skill

When a user sends a query related to Solana wallet safety, security, or transactions:

1. **Classify the intent** using the routing table below.
2. **Load only the matched module** — do not load all files at once.
3. **Use the loaded module** to generate a grounded, actionable response.
4. If the query spans **multiple intents**, load each matched module.

---

## Intent → Module Routing Table

### 🏗️ Builder Security / Code Review

**Load:** `builder-security.md`

Trigger phrases (match any similar):
- "how do I safely implement"
- "audit this code"
- "is my dApp secure"
- "how to validate a token"
- "pre-flight checks"
- "how to prevent drains"
- "secure wallet connection"
- "review my transaction builder"

---

### 🚨 Scam / Hack / Phishing

**Load:** `scam-detection.md`

Trigger phrases (match any similar):
- "I got scammed"
- "my wallet was drained"
- "someone stole my SOL"
- "I clicked a suspicious link"
- "phishing site"
- "fake app"
- "seed phrase asked"
- "I think I'm hacked"
- "malicious dApp"
- "wallet compromised"
- "how to report a scam"
- "I connected my wallet and lost funds"

---

### 🪙 Token Safety / Airdrop Analysis

**Load:** `token-analysis.md`

Trigger phrases (match any similar):
- "is this token safe?"
- "random token in my wallet"
- "I got an airdrop"
- "scam token"
- "dust token"
- "dust attack"
- "how to check token legitimacy"
- "mint authority"
- "rug pull"
- "fake airdrop"
- "should I interact with this token?"
- "unknown NFT appeared"
- "token with no liquidity"

---

### 🔧 Transaction Debug / Stuck TX

**Load:** `transaction-debugger.md`

Trigger phrases (match any similar):
- "transaction failed"
- "transaction stuck"
- "pending transaction"
- "withdrawal not arriving"
- "transaction dropped"
- "RPC error"
- "simulation failed"
- "wrong address auto-filled"
- "blockhash expired"
- "not enough SOL for fees"
- "my send is stuck"
- "transfer not confirmed"
- "Binance withdrawal pending"

---

### 🔐 Wallet Security Best Practices

**Load:** `wallet-security-guide.md`

Trigger phrases (match any similar):
- "how do I stay safe?"
- "wallet security tips"
- "how to protect my Phantom"
- "best practices"
- "how not to get scammed"
- "safe wallet setup"
- "hardware wallet"
- "what should I do after being hacked?"
- "recovery steps"
- "how to secure my wallet"
- "is it safe to use this dApp?"
- "revoke token approvals"

---

## Multi-Intent Handling

Some queries span multiple modules. Examples:

| User Query | Modules to Load |
|---|---|
| "I got a weird airdrop and my tx is stuck" | `token-analysis.md` + `transaction-debugger.md` |
| "I think I got phished and want to know how to be safe" | `scam-detection.md` + `wallet-security-guide.md` |
| "Is this token legit? Also why did my transaction fail?" | `token-analysis.md` + `transaction-debugger.md` |

Load each matched module, then synthesize a unified response.

---

## Response Format Guidelines

When responding using a loaded module:

- Lead with the **most critical action** if the user is in immediate danger (e.g., wallet drain in progress).
- Use **numbered steps** for emergency response flows.
- Use **checklists** for security reviews.
- Use **inline warnings** (⚠️) for dangerous actions.
- Keep language **clear and calm** — panicked users need clarity, not jargon.
- Always end with **"Next Steps"** or **"What to do now"** so the user has a path forward.

---

## Emergency Override

If the user says any of the following (verbatim or close match), **immediately** respond with the emergency wallet triage before loading any module:

- "my wallet is being drained RIGHT NOW"
- "I'm losing funds"
- "live attack"
- "hack in progress"

**Emergency response (inline — no module load needed):**

> ⚠️ **STOP ALL ACTIONS.**
> 1. Do NOT approve any more transactions.
> 2. Open Phantom → Settings → Connected Apps → **Revoke all**.
> 3. If you have other assets at risk, transfer them to a **new wallet** immediately.
> 4. Do NOT use the same seed phrase again.
> 5. Report to: https://report.scam (Solana Foundation) or https://github.com/solana-labs/phishing-report

Then load `scam-detection.md` for full incident response.

---

## Skill Metadata

```json
{
  "skill": "solana-wallet-safety-shield",
  "version": "1.0.0",
  "modules": [
    "builder-security.md",
    "scam-detection.md",
    "token-analysis.md",
    "transaction-debugger.md",
    "wallet-security-guide.md"
  ],
  "loading": "progressive",
  "domains": ["security", "solana", "defi", "wallet", "transactions"],
  "language": "en"
}
```
