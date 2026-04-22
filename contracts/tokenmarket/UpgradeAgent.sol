// SPDX-License-Identifier: Apache-2.0
// Based on TokenMarket / Lunyr pattern; modernized to Solidity 0.8+ as an interface.
pragma solidity ^0.8.28;

/**
 * @dev Upgrade agent interface (was `contract` in 0.4.x) — the implementing contract issues new tokens
 *      or book-entries when the legacy token is burned.
 */
interface IUpgradeAgent {
    function isUpgradeAgent() external view returns (bool);
    function originalSupply() external view returns (uint256);
    function upgradeFrom(address from, uint256 value) external;
}
