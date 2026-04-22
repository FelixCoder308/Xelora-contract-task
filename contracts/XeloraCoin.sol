// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {UpgradeableToken} from "./UpgradeableToken.sol";

/**
 * @title XeloraCoin
 * @notice Main ERC-20: upgrade, recovery, and pause. Administrative actions use {OWNER_ROLE} (Multiownable);
 *         pause/replace old PausableToken’s single owner with the same role as other privileged ops.
 * @dev Pass `initialOwners` in the constructor — at least one address receives {OWNER_ROLE} (use `[msg.sender]` to mirror legacy deploys).
 */
contract XeloraCoin is UpgradeableToken {
    string private constant _NAME = "XeloraCoin";
    string private constant _SYMBOL = "FXC";
    uint256 public constant INITIAL_SUPPLY = 100000000000 * (10 ** 18);

    /// @param initialOwners List for {MultiOwnable} (interview: replace single `owner` with a role set)
    constructor(address[] memory initialOwners) UpgradeableToken(_NAME, _SYMBOL, initialOwners) {
        _mint(msg.sender, INITIAL_SUPPLY);
    }

    function canUpgrade() public view override returns (bool) {
        return !paused();
    }

    /// @dev Replaces PausableToken’s owner-only emergency stop; any OWNER_ROLE may pause.
    function pause() external onlyRole(OWNER_ROLE) {
        _pause();
    }

    /// @dev Lifts pauses; any OWNER_ROLE may unpause.
    function unpause() external onlyRole(OWNER_ROLE) {
        _unpause();
    }
}
