// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {IUpgradeAgent} from "../tokenmarket/UpgradeAgent.sol";

/**
 * @dev Test double for the upgrade path.
 */
contract UpgradeAgentMock is IUpgradeAgent {
    uint256 public originalSupply;
    mapping(address => uint256) public newBalances;

    constructor(uint256 _originalSupply) {
        originalSupply = _originalSupply;
    }

    function isUpgradeAgent() external pure returns (bool) {
        return true;
    }

    function upgradeFrom(address from, uint256 value) external {
        newBalances[from] = value;
    }
}
