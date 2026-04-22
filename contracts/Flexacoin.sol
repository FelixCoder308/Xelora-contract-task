// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {UpgradeableToken} from "./UpgradeableToken.sol";

/**
 * @title Flexacoin
 * @notice Parallel variant to {XeloraCoin} (same behaviour, different branding). Multi-owner via {OWNER_ROLE}.
 * @dev Pass `initialOwners` in the constructor — at least one address receives {OWNER_ROLE}.
 */
contract Flexacoin is UpgradeableToken {
    string private constant _NAME = "Flexacoin";
    string private constant _SYMBOL = "FXC";
    uint256 public constant INITIAL_SUPPLY = 100000000000 * (10 ** 18);

    constructor(address[] memory initialOwners) UpgradeableToken(_NAME, _SYMBOL, initialOwners) {
        _mint(msg.sender, INITIAL_SUPPLY);
    }

    function canUpgrade() public view override returns (bool) {
        return !paused();
    }

    function pause() external onlyRole(OWNER_ROLE) {
        _pause();
    }

    function unpause() external onlyRole(OWNER_ROLE) {
        _unpause();
    }
}
