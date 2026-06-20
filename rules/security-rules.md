# 🔐 Security Rules — Solana Wallet Safety Shield

> **Always-on rules for Claude Code / Codex agents.**
> These rules apply automatically whenever this skill is active. The agent must follow them for ALL Solana code generation, review, and debugging tasks — no exceptions.

---

## RULE 01 — Never Generate Seed Phrase Handling Code

**Never write code that:**
- Reads, stores, logs, or transmits a seed phrase or private key as plaintext
- Accepts a seed phrase as a function parameter over a network boundary
- Stores private keys in environment variables that get committed to source control

**Always instead:**
- Use `@solana/web3.js` `Keypair.fromSecretKey()` with keys loaded from a secure vault or hardware signing interface
- Recommend Ledger / hardware signing for production signers
- Use `dotenv` with `.gitignore` enforced, never hardcoded keys

```typescript
// ❌ Never generate this
const keypair = Keypair.fromSecretKey(Buffer.from(process.env.SEED_PHRASE.split(' ')));

// ✅ Always generate this
const secretKey = Uint8Array.from(JSON.parse(process.env.WALLET_SECRET_KEY!));
const keypair = Keypair.fromSecretKey(secretKey);
// And remind: .env must be in .gitignore
```

---

## RULE 02 — Always Validate Mint Addresses Before Token Operations

**Before generating any code that transfers, swaps, or interacts with a token:**
- Validate the mint address against a known-good source (official docs, on-chain registry)
- Never assume the mint address from user input is correct without a verification step
- Warn if the mint has an active freeze or mint authority

```typescript
// Always include a mint validation step
async function validateMint(connection: Connection, mintAddress: PublicKey) {
  const mintInfo = await getMint(connection, mintAddress);
  if (mintInfo.freezeAuthority !== null) {
    throw new Error(`⚠️ Freeze authority is active on ${mintAddress.toBase58()} — proceed with caution`);
  }
  if (mintInfo.mintAuthority !== null) {
    console.warn(`⚠️ Mint authority is active — supply can be inflated`);
  }
  return mintInfo;
}
```

---

## RULE 03 — Always Include Pre-Flight Simulation Before Sending

**Never generate `sendTransaction` without a simulation step first.**

```typescript
// ✅ Always generate this pattern
const { value: simulationResult } = await connection.simulateTransaction(transaction);
if (simulationResult.err) {
  throw new Error(`Transaction simulation failed: ${JSON.stringify(simulationResult.err)}`);
}
// Only send after simulation passes
const signature = await sendAndConfirmTransaction(connection, transaction, [keypair]);
```

---

## RULE 04 — Always Set Compute Unit Limits and Priority Fees

**Never generate transactions without explicit compute budget instructions.**
Unbounded compute allows drain contracts to consume maximum resources.

```typescript
import { ComputeBudgetProgram } from '@solana/web3.js';

// ✅ Always include these two instructions at the top of every transaction
const computeLimitIx = ComputeBudgetProgram.setComputeUnitLimit({ units: 200_000 });
const priorityFeeIx = ComputeBudgetProgram.setComputeUnitPrice({ microLamports: 50_000 });

transaction.add(computeLimitIx, priorityFeeIx, ...yourInstructions);
```

---

## RULE 05 — Always Verify Program IDs Against Known-Good Values

**Never use a hardcoded program ID from user input without verification.**
Address poisoning can substitute a malicious program ID that looks similar.

```typescript
// ✅ Always define program IDs as constants from trusted sources
const KNOWN_PROGRAM_IDS = {
  TOKEN_PROGRAM: new PublicKey('TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA'),
  ASSOCIATED_TOKEN_PROGRAM: new PublicKey('ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJe8bv'),
  SYSTEM_PROGRAM: SystemProgram.programId,
  MEMO_PROGRAM: new PublicKey('MemoSq4gqABAXKb96qnH8TysNcWxMyWCqXgDLGmfcHr'),
} as const;

// Verify any dynamic program ID
function verifyProgramId(programId: PublicKey, expected: PublicKey, name: string) {
  if (!programId.equals(expected)) {
    throw new Error(`Program ID mismatch for ${name}: got ${programId.toBase58()}, expected ${expected.toBase58()}`);
  }
}
```

---

## RULE 06 — Always Close Accounts Safely — Never Leave Orphaned Token Accounts

**When generating account-close logic:**
- Always verify the destination for reclaimed rent is the intended wallet
- Never auto-close token accounts that still hold balance
- Always confirm the account owner before closing

```typescript
// ✅ Safe account closure pattern
async function safeCloseTokenAccount(
  connection: Connection,
  account: PublicKey,
  destination: PublicKey,
  authority: Keypair
) {
  const accountInfo = await getAccount(connection, account);
  if (accountInfo.amount > 0n) {
    throw new Error(`Cannot close account with balance: ${accountInfo.amount} tokens remain`);
  }
  if (!accountInfo.owner.equals(authority.publicKey)) {
    throw new Error('Authority mismatch — cannot close account you do not own');
  }
  // Proceed with closeAccount instruction
}
```

---

## RULE 07 — Never Log or Expose Wallet Addresses in Client-Side Code

**In any frontend / dApp code generated:**
- Do not log full wallet addresses to the browser console in production builds
- Do not send wallet addresses to third-party analytics without user consent
- Truncate addresses in UI display: show first 4 + last 4 characters only

```typescript
// ✅ Safe address display helper — always generate this for UI components
function truncateAddress(address: string): string {
  if (address.length <= 8) return address;
  return `${address.slice(0, 4)}...${address.slice(-4)}`;
}

// ✅ In production, gate console logs
if (process.env.NODE_ENV !== 'production') {
  console.log('Connected wallet:', wallet.publicKey.toBase58());
}
```

---

## RULE 08 — Always Implement Slippage Bounds on Swaps

**Never generate a DEX swap without slippage protection.**
Unbounded slippage enables sandwich attacks.

```typescript
// ✅ Always enforce slippage
const MAX_SLIPPAGE_BPS = 300; // 3% — warn if user requests more
const MIN_OUT = expectedOut * (10_000 - slippageBps) / 10_000;

if (slippageBps > MAX_SLIPPAGE_BPS) {
  console.warn(`⚠️ Slippage ${slippageBps / 100}% exceeds recommended maximum. Sandwich attack risk increases.`);
}

// For Jupiter integration
const quoteResponse = await jupiterApi.quoteGet({
  inputMint: inputMint.toBase58(),
  outputMint: outputMint.toBase58(),
  amount: amountIn,
  slippageBps: Math.min(slippageBps, MAX_SLIPPAGE_BPS),
});
```

---

## RULE 09 — Always Use Confirmed Commitment for Financial Operations

**Never use `processed` commitment for balance checks or financial reads.**
`processed` blocks can be rolled back — only `confirmed` or `finalized` are safe for value transfers.

```typescript
// ❌ Never for financial reads
const balance = await connection.getBalance(publicKey); // defaults to 'finalized' but be explicit

// ✅ Always be explicit about commitment
const balance = await connection.getBalance(publicKey, 'confirmed');
const tokenBalance = await connection.getTokenAccountBalance(tokenAccount, 'confirmed');

// For critical operations (large transfers, settlements)
const finalBalance = await connection.getBalance(publicKey, 'finalized');
```

---

## RULE 10 — Always Add Address Verification Before Sending

**Never generate a send/transfer without a double-check step.**
Address poisoning and clipboard malware both target this exact moment.

```typescript
// ✅ Always generate a verification step before finalizing transfers
async function verifiedTransfer(
  params: {
    from: Keypair;
    to: PublicKey;
    expectedToAddress: string; // human-verified address from user
    lamports: number;
    connection: Connection;
  }
) {
  // Defensive check: confirm the PublicKey string matches what user intended
  if (params.to.toBase58() !== params.expectedToAddress) {
    throw new Error(
      `Address mismatch detected!\n` +
      `Expected: ${params.expectedToAddress}\n` +
      `Got:      ${params.to.toBase58()}\n` +
      `Do NOT proceed — potential address poisoning.`
    );
  }

  // Simulate before sending
  const tx = new Transaction().add(
    SystemProgram.transfer({ fromPubkey: params.from.publicKey, toPubkey: params.to, lamports: params.lamports })
  );
  const sim = await params.connection.simulateTransaction(tx);
  if (sim.value.err) throw new Error(`Simulation failed: ${JSON.stringify(sim.value.err)}`);

  return sendAndConfirmTransaction(params.connection, tx, [params.from], { commitment: 'confirmed' });
}
```

---

## Rule Application Matrix

| Rule | Anchor | Web3.js | Frontend/dApp | Scripts | All |
|---|---|---|---|---|---|
| 01 — No seed phrase handling | ✅ | ✅ | ✅ | ✅ | ✅ |
| 02 — Validate mints | ✅ | ✅ | ✅ | ✅ | ✅ |
| 03 — Pre-flight simulation | ✅ | ✅ | ✅ | ✅ | ✅ |
| 04 — Compute budget | ✅ | ✅ | ✅ | ✅ | ✅ |
| 05 — Verify program IDs | ✅ | ✅ | — | ✅ | — |
| 06 — Safe account close | ✅ | ✅ | — | ✅ | — |
| 07 — No address logging | — | — | ✅ | — | — |
| 08 — Slippage bounds | ✅ | ✅ | ✅ | ✅ | — |
| 09 — Confirmed commitment | ✅ | ✅ | ✅ | ✅ | ✅ |
| 10 — Address verification | — | ✅ | ✅ | ✅ | — |
