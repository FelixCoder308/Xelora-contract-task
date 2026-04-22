// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {UpgradeableToken} from "../UpgradeableToken.sol";

/**
 * @dev Mock: mints an initial supply to the deployer; {OWNER_ROLE} is initialized from `initialOwners`.
 */
contract UpgradeableTokenMock is UpgradeableToken {
    constructor(
        uint256 totalSupply,
        address[] memory initialOwners
    ) UpgradeableToken("MockUpgradeable", "MUP", initialOwners) {
        _mint(msg.sender, totalSupply);
    }

    function canUpgrade() public pure override returns (bool) {
        return true;
    }
}
