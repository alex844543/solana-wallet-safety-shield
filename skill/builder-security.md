# 🏗️ Builder Security — Solana Wallet Safety Shield

> **Module loaded when:** A builder asks how to integrate security into their Solana dApp, wants to protect their users from wallet drains, needs to pre-check transactions before broadcasting, or is auditing their own code for vulnerabilities.

---

## Table of Contents

1. [Why Builders Must Own User Security](#1-why-builders-must-own-user-security)
2. [Safe Transaction Pre-Check Patterns](#2-safe-transaction-pre-check-patterns)
3. [Token Validation in Your dApp](#3-token-validation-in-your-dapp)
4. [Protecting Users from Drain Attacks](#4-protecting-users-from-drain-attacks)
5. [Secure Wallet Connection Patterns](#5-secure-wallet-connection-patterns)
6. [Self-Auditing Your dApp for Security Holes](#6-self-auditing-your-dapp-for-security-holes)
7. [Incident Response for dApp Operators](#7-incident-response-for-dapp-operators)
8. [Security Testing Checklist for Builders](#8-security-testing-checklist-for-builders)

---

## 1. Why Builders Must Own User Security

The majority of Solana wallet drains happen not because of protocol vulnerabilities — they happen because **dApp frontends are the weakest link**.

Builders are responsible for:

| What You Build | Security Risk You Own |
|---|---|
| Wallet connect flow | Phishing replicas, connection spoofing |
| Transaction construction | Malicious instruction injection |
| Token handling | Fake token acceptance, honeypot interaction |
| Frontend deployment | CDN compromise, script injection |
| RPC configuration | Malicious RPC returning tampered data |

> **Your users trust your domain.** When your site serves a drain transaction, they will sign it — because they trust you.

---

## 2. Safe Transaction Pre-Check Patterns

### Pattern 1: Mandatory Simulation Before Send

Never let your dApp broadcast a transaction without first simulating it and parsing the result.

```typescript
import { Connection, Transaction, PublicKey } from '@solana/web3.js';

interface SimulationResult {
  safe: boolean;
  warnings: string[];
  expectedBalanceChange: number; // in lamports
  programsInvoked: string[];
}

async function preCheckTransaction(
  connection: Connection,
  transaction: Transaction,
  userPublicKey: PublicKey
): Promise<SimulationResult> {
  const warnings: string[] = [];

  const { value: sim } = await connection.simulateTransaction(transaction, {
    accounts: {
      encoding: 'base64',
      addresses: [userPublicKey.toBase58()],
    },
  });

  if (sim.err) {
    return { safe: false, warnings: [`Simulation failed: ${JSON.stringify(sim.err)}`], expectedBalanceChange: 0, programsInvoked: [] };
  }

  // Extract programs invoked
  const programsInvoked = sim.logs
    ?.filter(log => log.startsWith('Program ') && log.includes('invoke'))
    .map(log => log.split(' ')[1]) ?? [];

  // Flag unknown programs
  const KNOWN_SAFE_PROGRAMS = new Set([
    'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA', // SPL Token
    'ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJe8bv', // ATA
    '11111111111111111111111111111111',               // System
    'ComputeBudget111111111111111111111111111111',    // Compute Budget
  ]);

  programsInvoked.forEach(programId => {
    if (!KNOWN_SAFE_PROGRAMS.has(programId)) {
      warnings.push(`Unknown program invoked: ${programId} — verify this is expected`);
    }
  });

  // Check for SOL balance reduction
  const postBalance = sim.accounts?.[0]?.lamports ?? 0;
  // Note: pre-balance requires separate call — this is a simplified pattern

  return {
    safe: warnings.length === 0,
    warnings,
    expectedBalanceChange: postBalance,
    programsInvoked,
  };
}
```

### Pattern 2: Human-Readable Transaction Preview

Before asking users to sign, show them **exactly** what the transaction does in plain English.

```typescript
function buildTransactionSummary(programsInvoked: string[], instructions: any[]): string {
  const summary: string[] = [];

  if (instructions.some(ix => ix.programId.equals(SystemProgram.programId))) {
    summary.push('• SOL transfer to another account');
  }
  if (programsInvoked.includes('TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA')) {
    summary.push('• SPL token operation (transfer/mint/burn)');
  }

  return summary.length > 0
    ? `This transaction will:\n${summary.join('\n')}`
    : '⚠️ Could not determine what this transaction does. Review carefully.';
}
```

---

## 3. Token Validation in Your dApp

If your dApp accepts user-provided token addresses, validate them before any operation.

### Mint Authority and Freeze Authority Check

```typescript
import { getMint, TOKEN_PROGRAM_ID } from '@solana/spl-token';

interface TokenSafetyReport {
  mintAddress: string;
  hasMintAuthority: boolean;
  hasFreezeAuthority: boolean;
  decimals: number;
  supply: bigint;
  riskLevel: 'LOW' | 'MEDIUM' | 'HIGH';
  warnings: string[];
}

async function checkTokenSafety(
  connection: Connection,
  mintAddress: PublicKey
): Promise<TokenSafetyReport> {
  const mintInfo = await getMint(connection, mintAddress, 'confirmed', TOKEN_PROGRAM_ID);
  const warnings: string[] = [];
  let riskLevel: 'LOW' | 'MEDIUM' | 'HIGH' = 'LOW';

  if (mintInfo.mintAuthority !== null) {
    warnings.push('Mint authority is active — new tokens can be minted, diluting supply');
    riskLevel = 'MEDIUM';
  }

  if (mintInfo.freezeAuthority !== null) {
    warnings.push('⚠️ Freeze authority is active — your token account can be frozen by the issuer');
    riskLevel = 'HIGH';
  }

  if (mintInfo.supply === 0n) {
    warnings.push('Token has zero supply — may be a newly minted scam token');
    riskLevel = 'HIGH';
  }

  return {
    mintAddress: mintAddress.toBase58(),
    hasMintAuthority: mintInfo.mintAuthority !== null,
    hasFreezeAuthority: mintInfo.freezeAuthority !== null,
    decimals: mintInfo.decimals,
    supply: mintInfo.supply,
    riskLevel,
    warnings,
  };
}
```

### Blocking Interaction with High-Risk Tokens

```typescript
async function safeTokenInteraction(
  connection: Connection,
  mintAddress: PublicKey,
  action: () => Promise<void>
) {
  const report = await checkTokenSafety(connection, mintAddress);

  if (report.riskLevel === 'HIGH') {
    throw new Error(
      `Blocked interaction with high-risk token ${report.mintAddress}:\n` +
      report.warnings.join('\n')
    );
  }

  if (report.riskLevel === 'MEDIUM') {
    console.warn(`⚠️ Token risk warning:\n${report.warnings.join('\n')}`);
    // Optionally show a confirmation dialog to the user
  }

  await action();
}
```

---

## 4. Protecting Users from Drain Attacks

### Drain Vector 1: Malicious Instruction Injection

**What happens:** An attacker modifies your dApp's frontend (via CDN compromise, XSS, or supply-chain attack) to inject additional instructions into transactions.

**Defense:**

```typescript
// Always build transactions server-side or validate instruction count client-side
function validateInstructionCount(
  transaction: Transaction,
  expectedCount: number
) {
  if (transaction.instructions.length !== expectedCount) {
    throw new Error(
      `Transaction instruction count mismatch.\n` +
      `Expected: ${expectedCount}, Got: ${transaction.instructions.length}\n` +
      `This may indicate a malicious instruction was injected.`
    );
  }
}

// And verify program IDs of each instruction
const APPROVED_PROGRAMS = new Set([
  'JUP6LkbZbjS1jKKwapdHNy74zcZ3tLUZoi5QNyVTaV4', // Jupiter v6
  'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA',  // SPL Token
  'ComputeBudget111111111111111111111111111111',     // Compute Budget
]);

function validateTransactionPrograms(transaction: Transaction, approved: Set<string>) {
  transaction.instructions.forEach((ix, i) => {
    const programId = ix.programId.toBase58();
    if (!approved.has(programId)) {
      throw new Error(`Instruction ${i} calls unapproved program: ${programId}`);
    }
  });
}
```

### Drain Vector 2: Delegated Authority Exploits

**What happens:** Your dApp calls `approve()` granting a program authority over user tokens. If that program is malicious or gets exploited, it drains the approved tokens later.

**Defense:**

```typescript
import { approve, revoke } from '@solana/spl-token';

// ✅ Pattern: Approve → Execute → Revoke in the same transaction
async function atomicApproveAndExecute(
  connection: Connection,
  userKeypair: Keypair,
  tokenAccount: PublicKey,
  delegate: PublicKey,
  amount: bigint,
  executeInstruction: TransactionInstruction
): Promise<string> {
  const transaction = new Transaction();

  // 1. Approve (minimal scope)
  transaction.add(
    createApproveInstruction(tokenAccount, delegate, userKeypair.publicKey, amount)
  );

  // 2. Execute the intended operation
  transaction.add(executeInstruction);

  // 3. Immediately revoke the delegation in the same tx
  transaction.add(
    createRevokeInstruction(tokenAccount, userKeypair.publicKey)
  );

  // If execute fails, the whole tx fails — delegation never persists
  return sendAndConfirmTransaction(connection, transaction, [userKeypair], {
    commitment: 'confirmed',
  });
}
```

### Drain Vector 3: CDN / Script Injection

**Defense — Subresource Integrity (SRI) for all external scripts:**

```html
<!-- ✅ Always include integrity hashes for external scripts -->
<script
  src="https://cdn.example.com/wallet-adapter.js"
  integrity="sha384-HASH_HERE"
  crossorigin="anonymous"
></script>

<!-- Content Security Policy header (set server-side) -->
<!-- Content-Security-Policy: script-src 'self' 'sha384-HASH'; connect-src 'self' https://api.mainnet-beta.solana.com -->
```

---

## 5. Secure Wallet Connection Patterns

### Minimal Permission Request

Only request what you need. Never request more wallet permissions than the current operation requires.

```typescript
import { WalletAdapterNetwork } from '@solana/wallet-adapter-base';
import { PhantomWalletAdapter } from '@solana/wallet-adapter-wallets';

// ✅ Use read-only connection for balance checks — don't trigger wallet connect
const readOnlyConnection = new Connection(
  clusterApiUrl(WalletAdapterNetwork.Mainnet),
  'confirmed'
);
const balance = await readOnlyConnection.getBalance(userAddress);
// User never had to connect wallet for a simple balance check

// ✅ Only connect wallet when you actually need to sign
async function requestSignatureWhenNeeded(wallet: WalletAdapter) {
  if (!wallet.connected) {
    await wallet.connect(); // Only called when a signature is genuinely needed
  }
}
```

### Connection Verification

```typescript
// ✅ Verify the connected wallet matches the expected address before any operation
function verifyConnectedWallet(
  connectedPublicKey: PublicKey,
  expectedAddress: string
): void {
  if (connectedPublicKey.toBase58() !== expectedAddress) {
    throw new Error(
      `Connected wallet mismatch.\n` +
      `Expected: ${expectedAddress}\n` +
      `Connected: ${connectedPublicKey.toBase58()}\n` +
      `This may indicate a wallet switching attack.`
    );
  }
}
```

---

## 6. Self-Auditing Your dApp for Security Holes

Run this checklist against your own codebase before launch:

### Code-Level Audit

```
[ ] Search for `console.log` — remove any that output wallet addresses or keys in production
[ ] Search for `process.env` — verify no private keys are referenced in client-side bundles
[ ] Search for `approve(` — verify every token approval is followed by a revoke in the same tx or immediately after
[ ] Search for `sendTransaction` — verify every call is preceded by simulation
[ ] Search for `new PublicKey(` with string literals — verify all hardcoded program IDs are correct
[ ] Search for `slippageBps` — verify slippage is bounded (< 3000 bps / 30%)
[ ] Verify commitment level on all `getBalance`, `getTokenAccountBalance` calls
[ ] Check that your `.gitignore` includes `.env`, `*.pem`, `*-keypair.json`
```

### Frontend Audit

```
[ ] All external CDN scripts have SRI hashes
[ ] Content Security Policy header is configured
[ ] Wallet address display is truncated (not full address) in UI
[ ] Transaction confirmation shows human-readable summary (not raw hex)
[ ] Transaction simulation result is shown before asking user to approve
[ ] Error messages do not leak internal wallet state
[ ] dApp URL is in Solana's official phishing report allowlist
```

### Infrastructure Audit

```
[ ] RPC endpoint is a paid, dedicated node (not public shared)
[ ] RPC endpoint is behind auth (API key, not open)
[ ] Deployment pipeline does not have write access to production RPC keys
[ ] Frontend deployed with immutable hashes (Vercel/Cloudflare Pages digest URLs)
[ ] DNS records monitored for unexpected changes
[ ] GitHub repo has branch protection — no force-push to main
```

---

## 7. Incident Response for dApp Operators

If your dApp is compromised or your users are being drained:

### Immediate Actions (< 5 minutes)

1. **Take the frontend offline** — set DNS to a maintenance page immediately.
   ```bash
   # Cloudflare Workers example — redirect all traffic to maintenance page
   wrangler deploy maintenance-worker.js --name your-app-prod
   ```

2. **Post a warning** on Twitter/X and Discord immediately, even before you understand the full scope. Template:
   > ⚠️ We have detected suspicious activity related to [dApp name]. **Do not connect your wallet or approve any transactions** until further notice. We are investigating.

3. **Identify the transaction signature of the first drain** — check your RPC logs or Solscan for the first malicious tx. This anchors your timeline.

4. **Revoke CDN / deployment access** for all team members except the incident lead.

### Investigation (< 1 hour)

```
[ ] Identify which frontend version introduced the malicious code
[ ] Check git history and deployment logs for unauthorized changes
[ ] Pull all CDN script versions and diff against known-good hashes
[ ] Identify all affected wallet addresses from on-chain drain transactions
[ ] Estimate total funds drained from on-chain data
[ ] Determine attack vector: CDN inject, supply chain, insider, DNS hijack
```

### Communication

```
[ ] Post detailed incident report within 24 hours
[ ] Include: timeline, attack vector, affected users, funds drained, remediation taken
[ ] Provide instructions for affected users on what to do
[ ] Report to Solana Foundation and relevant phishing list repos
[ ] Do NOT delete posts or try to minimize — transparency is essential for trust recovery
```

---

## 8. Security Testing Checklist for Builders

Run these before every major release:

### Automated Tests to Write

```typescript
// Example: Test that simulation is always called before send
describe('Transaction Safety', () => {
  it('should simulate before broadcasting', async () => {
    const simulateSpy = jest.spyOn(connection, 'simulateTransaction');
    await yourSendFunction(transaction);
    expect(simulateSpy).toHaveBeenCalledBefore(/* sendTransaction spy */);
  });

  it('should reject transactions with unknown programs', async () => {
    const maliciousTx = buildTxWithUnknownProgram();
    await expect(validateTransactionPrograms(maliciousTx, APPROVED_PROGRAMS))
      .rejects.toThrow('unapproved program');
  });

  it('should block high-risk tokens', async () => {
    const freezableToken = mockFreezeAuthorityToken();
    await expect(safeTokenInteraction(connection, freezableToken, async () => {}))
      .rejects.toThrow('high-risk token');
  });
});
```

### Manual Penetration Tests

```
[ ] Try submitting a transaction with an extra instruction injected — does your app reject it?
[ ] Try connecting a different wallet than expected — does your verification catch it?
[ ] Try submitting a transaction with a malicious program ID — does simulation catch it?
[ ] Try setting slippage to 100% — does your dApp block it?
[ ] Try interacting with a token that has freeze authority enabled — does your dApp warn?
[ ] Check your site with https://observatory.mozilla.org for CSP and header security score
[ ] Run your frontend through https://snyk.io for dependency vulnerabilities
```

---

> **Next:** For user-facing security issues (phishing, scam tokens, wallet drains), load `scam-detection.md` or `token-analysis.md`. For failed transactions in your integration, load `transaction-debugger.md`.
