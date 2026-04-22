// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {AccessControlEnumerable} from "@openzeppelin/contracts/access/extensions/AccessControlEnumerable.sol";

/**
 * @title MultiOwnable
 * @notice Interview requirement: replace single EOA {Ownable} with multiple administrators.
 * @dev Built on OpenZeppelin {AccessControlEnumerable} so the contract has a first-class
 *      OWNER_ROLE instead of a single `owner` address. Every former `onlyOwner` site uses
 *      {onlyRole} with OWNER_ROLE. Admins of OWNER_ROLE are themselves holders of
 *      OWNER_ROLE (after initialization), so any owner may grant or revoke the role
 *      subject to {removeOwner} leaving at least one account.
 */
abstract contract MultiOwnable is AccessControlEnumerable {
    /// @dev Replaces the single `owner` concept from old Ownable/Claimable — used with `onlyRole`.
    bytes32 public constant OWNER_ROLE = keccak256("OWNER");

    /**
     * @param initialOwners List of accounts that may perform owner-only operations at deploy time.
     *        Must be non-empty (at least one owner is required, matching prior single-owner default).
     */
    constructor(address[] memory initialOwners) {
        // Interview task: ensure we always start with a defined set of co-owners.
        require(initialOwners.length > 0, "MultiOwnable: need at least one initial owner");
        for (uint256 i = 0; i < initialOwners.length; i++) {
            // Avoid accidentally granting the zero address, which would brick admin operations.
            require(initialOwners[i] != address(0), "MultiOwnable: owner is zero");
            // Internal grant bypasses admin checks so we can bootstrap before roles self-admin.
            _grantRole(OWNER_ROLE, initialOwners[i]);
        }
        // After initial grants: only OWNER_ROLE can grant or revoke OWNER_ROLE (self-governed set).
        _setRoleAdmin(OWNER_ROLE, OWNER_ROLE);
    }

    /// @dev Convenience wrapper — mirrors the old "add owner" mental model; requires caller to already hold OWNER_ROLE.
    function addOwner(address account) external onlyRole(OWNER_ROLE) {
        grantRole(OWNER_ROLE, account);
    }

    /// @dev Prevents the contract from ending with zero owners (OpenZeppelin {AccessControl} allows empty sets).
    function removeOwner(address account) external onlyRole(OWNER_ROLE) {
        require(getRoleMemberCount(OWNER_ROLE) > 1, "MultiOwnable: cannot remove last owner");
        revokeRole(OWNER_ROLE, account);
    }
}
