# Xelora contract — interview task (Multiownable)

This repository was updated to satisfy a technical test: **replace use of a single `onlyOwner` with a multi-owner (Multiownable) model**, using **OpenZeppelin Contracts v5** (currently `@openzeppelin/contracts@5.6.1` in `package.json`).

## What reviewers should know

- **Access control** no longer comes from a single `owner` / `onlyOwner` flow (old `Ownable` + `Claimable` + `CanReclaimToken` pattern from pre–0.5 OpenZeppelin in `../zeppelin`). It now uses OpenZeppelin’s **`AccessControlEnumerable`** with a dedicated **`OWNER_ROLE`**, via a small base contract `MultiOwnable` (see `contracts/MultiOwnable.sol`).
- **Toolchain**: **Solidity 0.8.28**, **Hardhat 2** (`hardhat.config.cjs`). The compiler is set to **EVM Cancun** because OpenZeppelin 5.6+ may emit **`mcopy`** in library code, which requires a Cancun-targeted build (EIP-5656).
- **Layout**: all project `.sol` files live under **`contracts/`** (so Hardhat compiles this folder without trying to “compile” `node_modules` as root sources). Imports use `@openzeppelin/contracts/...`.
- **Breaking (deploy / tests)**: any contract on the `Recoverable` / `TokenVault` / `UpgradeableToken` line now needs an **initial list of co-owners** in the constructor, e.g. a single address for parity with a legacy deploy: `new XeloraCoin(arrayOfOwners)` with `arrayOfOwners = [msg.sender]`.

## File map (for a quick review)

| File | Change |
|------|--------|
| `contracts/MultiOwnable.sol` | **New.** Wraps OZ5 `AccessControlEnumerable`; defines `OWNER_ROLE`, bootstrap `initialOwners[]`, `addOwner` / `removeOwner` (last owner cannot be removed). |
| `contracts/Recoverable.sol` | Inherits `MultiOwnable` instead of the old OZ-1.x `Claimable` + `CanReclaimToken` stack. `reclaimEther` / `reclaimToken` use `onlyRole(OWNER_ROLE)`; proceeds go to **the calling owner** (`msg.sender` with the role) — see comments in the file. |
| `contracts/UpgradeableToken.sol` | Inherits OZ5 `ERC20Pausable` + `Recoverable`. `setUpgradeAgent` is `onlyRole(OWNER_ROLE)` instead of `onlyOwner`. |
| `contracts/XeloraCoin.sol` | `pause` / `unpause` use `onlyRole(OWNER_ROLE)`; constructor takes `address[]` for initial owners. |
| `contracts/Flexacoin.sol` | Same pattern as `XeloraCoin` (recovered from the legacy root file; multi-owner + OZ5 port). |
| `contracts/TokenVault.sol` | Administrative functions that were `onlyOwner` now use `onlyRole(OWNER_ROLE)`; constructor takes `address[]` **after** the existing vault parameters. |
| `contracts/tokenmarket/UpgradeAgent.sol` | **Interface** `IUpgradeAgent` (0.4.x `contract` interface pattern replaced with `interface` + Solidity 0.8+). |
| `contracts/mocks/*` | Updated to new constructors and `IUpgradeAgent` where needed. |
| `hardhat.config.cjs` | New: compiler, optimizer, **evmVersion: `cancun`**, default `contracts/` sources. |
| `package.json` | Adds `@openzeppelin/contracts@5.6.1`, `hardhat` dev dependency. |

Every substantive change in source files includes **inline comments** marked as the interview / Multiownable requirement so diffs are easy to follow.

## Build

```bash
npm install
npm run compile
```

