// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {MultiOwnable} from "./MultiOwnable.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/**
 * @title Recoverable
 * @notice Recovers ETH and accidentally sent ERC-20s; privileged paths use MultiOwnable/OWNER_ROLE
 *         instead of the previous Claimable+Ownable+CanReclaimToken stack (Zeppelin 1.x), via OpenZeppelin 5.x.
 * @dev Replaces `onlyOwner` with `onlyRole(OWNER_ROLE)`; reclaim proceeds go to the calling owner
 *      (any account with OWNER_ROLE), which preserves a clear recipient when several owners exist.
 */
abstract contract Recoverable is MultiOwnable {
    using SafeERC20 for IERC20;

    /// @dev Forwards the initial co-owner set to {MultiOwnable} (replaces the old single-owner `Claimable` deploy path).
    constructor(address[] memory initialOwners) MultiOwnable(initialOwners) {}

    /**
     * @dev Former `onlyOwner` — any co-owner may trigger recovery; native ETH is sent to the caller.
     *      Design note: with multiple owners, sending to `msg.sender` is explicit; use a fresh multisig
     *      address as a single "owner" if a shared treasury is required instead.
     */
    function reclaimEther() external onlyRole(OWNER_ROLE) {
        payable(_msgSender()).transfer(address(this).balance);
    }

    /**
     * @dev Rescues ERC-20 balance (previous CanReclaimToken behavior) using SafeERC20; only OWNER_ROLE.
     *      Tokens are sent to the calling owner, same rationale as {reclaimEther}.
     */
    function reclaimToken(IERC20 token) external onlyRole(OWNER_ROLE) {
        uint256 balance = token.balanceOf(address(this));
        token.safeTransfer(_msgSender(), balance);
    }
}
