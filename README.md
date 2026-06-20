# 🛡️ solana-wallet-safety-shield

> **A production-ready Solana AI Kit skill for security reviews, scam detection, token analysis, and transaction pre-flight debugging.**

---

## What This Skill Does

`solana-wallet-safety-shield` is an AI Kit skill that acts as a real-time security advisor for both **Solana builders** and **end users**. It provides agents with the context to audit code for drain vectors, enforce strict security rules, analyze suspicious tokens, debug failed transactions, and guide users through wallet recovery.

It is designed to be **loaded progressively**: the AI agent only pulls in the relevant module based on the user's intent, keeping context windows lean and responses fast.

---

## Real-World Problems It Solves

| Audience | User Problem | Module Activated |
|---|---|---|
| **Builders** | "How do I safely implement token approvals?" | `builder-security.md` + `rules/security-rules.md` |
| **Builders** | "Audit this transaction code for vulnerabilities." | `wallet-shield` Agent + `rules/security-rules.md` |
| **Users** | "I think my wallet was drained" | `scam-detection.md` |
| **Users** | "Is this airdrop token safe?" | `token-analysis.md` |
| **Both** | "My transaction has been pending for an hour" | `transaction-debugger.md` |

---

## Why This Skill Exists

Solana's speed and low fees make it a target-rich environment for attackers. The ecosystem sees:
- **Wallet drain attacks** via malicious dApp approvals
- **Frontend supply chain attacks** causing fake transaction payloads
- **Phishing sites** mimicking Phantom, Jupiter, Magic Eden
- **Fake airdrops** seeding scam tokens into wallets

Builders need an AI companion that can rigorously enforce security standards (e.g., *always* simulating before sending, bounding compute, validating mints) without needing to manually hunt down best practices.

---

## Installation

### Prerequisites

- [Solana AI Kit](https://github.com/solana-labs/solana-agent-kit) installed
- Node.js 18+

### Install via Script

```bash
git clone https://github.com/your-org/solana-wallet-safety-shield.git
cd solana-wallet-safety-shield
chmod +x install.sh
./install.sh
```

### Manual Install

Copy the `skill/` and `rules/` directories into your AI Kit skills folder:

```bash
cp -r skill/ /path/to/your/agent/skills/wallet-safety-shield/
cp -r rules/ /path/to/your/agent/rules/
```

Then reference `SKILL.md` as the entry point in your agent configuration:

```json
{
  "skills": [
    {
      "name": "wallet-safety-shield",
      "entry": "skills/wallet-safety-shield/SKILL.md"
    }
  ]
}
```

---

## Skill Architecture

### The `wallet-shield` Agent
A specialized configuration (`agents/wallet-shield-agent.md`) that turns your AI into a strict code reviewer, applying a 10-point security checklist to any Solana code generated or reviewed.

### Always-On Rules
The `rules/security-rules.md` file enforces 10 strict coding guidelines, including:
1. No seed phrase handling in plaintext.
2. Mandatory pre-flight simulation for all transactions.
3. Explicit compute unit limit + priority fee bounding.
4. Slippage bounds on all swaps.

### Progressive Modules

| File | Purpose |
|---|---|
| `SKILL.md` | Smart router — entry point for all queries |
| `builder-security.md` | Pre-flight patterns, token validation code, dApp self-audit checklist |
| `scam-detection.md` | Phishing, wallet drain, seed phrase attacks |
| `token-analysis.md` | Scam tokens, dust attacks, mint authority |
| `transaction-debugger.md` | Failed/stuck tx, RPC errors, wrong address |
| `wallet-security-guide.md` | Best practices, Phantom safety, recovery |

---

## Why It Is Production-Ready

- **Builder-First Integration**: Designed for engineers implementing Solana apps, not just for chat bots.
- **Strict Guardrails**: Ships with `rules/` to ensure the AI doesn't generate insecure code.
- **Progressive loading**: Only the relevant module is loaded per query (token-efficient).
- **Intent routing**: `SKILL.md` maps natural language to the correct module.
- **Modular**: Each concern is isolated in its own file — easy to update independently.
- **Real-world grounded**: Scenarios and code snippets are based on documented Solana attack patterns.

---

## Contributing

PRs welcome. If you encounter a new attack vector, scam pattern, or transaction failure type not covered here, please open an issue or submit a module addition.

---

## License

MIT License. Free to use, fork, and integrate into any Solana AI agent project.

---

> Built for the Solana AI Kit ecosystem. Protect your users. Ship safe agents. 🛡️
