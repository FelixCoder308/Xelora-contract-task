// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Recoverable} from "./Recoverable.sol";

/**
 * @title TokenVault
 * @dev Distribution lockup vault. `onlyOwner` → `onlyRole(OWNER_ROLE)` (Multiownable) on administrative paths.
 * @dev Constructor takes `initialOwners` (see {Recoverable}) for the multi-owner setup (at least one address).
 */
contract TokenVault is Recoverable {
    using SafeERC20 for IERC20;

    IERC20 public immutable token;
    uint256 public tokensToBeAllocated;
    uint256 public tokensAllocated;
    uint256 public totalClaimed;
    uint256 public lockedAt;
    uint256 public unlockedAt;
    uint256 public vestingPeriod = 0;
    mapping(address => uint256) public allocations;
    mapping(address => uint256) public claimed;

    event Locked();
    event Unlocked();
    event Allocated(address indexed beneficiary, uint256 amount);
    event Distributed(address indexed beneficiary, uint256 amount);

    modifier vaultLoading() {
        require(lockedAt == 0, "Expected vault to be loadable");
        _;
    }

    modifier vaultLocked() {
        require(lockedAt > 0, "Expected vault to be locked");
        _;
    }

    modifier vaultUnlocked() {
        require(unlockedAt > 0, "Expected the vault to be unlocked");
        _;
    }

    constructor(
        IERC20 _token,
        uint256 _tokensToBeAllocated,
        uint256 _vestingPeriod,
        address[] memory initialOwners
    ) Recoverable(initialOwners) {
        require(address(_token) != address(0), "Token address should not be blank");
        require(_tokensToBeAllocated > 0, "Token allocation should be greater than zero");
        token = _token;
        tokensToBeAllocated = _tokensToBeAllocated;
        vestingPeriod = _vestingPeriod;
    }

    /// @dev Any co-owner (OWNER_ROLE) may load allocations; former `onlyOwner`.
    function setAllocation(address beneficiary, uint256 amount) external onlyRole(OWNER_ROLE) vaultLoading returns (bool) {
        require(beneficiary != address(0), "Beneficiary of allocation must not be blank");
        require(amount != 0, "Amount of allocation must not be zero");
        require(allocations[beneficiary] == 0, "Allocation amount for this beneficiary is not already set");

        allocations[beneficiary] = allocations[beneficiary] + amount;
        tokensAllocated = tokensAllocated + amount;
        emit Allocated(beneficiary, amount);
        return true;
    }

    function lock() external onlyRole(OWNER_ROLE) vaultLoading {
        require(tokensAllocated == tokensToBeAllocated, "Expected to allocate all tokens");
        require(token.balanceOf(address(this)) == tokensAllocated, "Vault must own enough tokens to distribute");
        lockedAt = block.timestamp;
        emit Locked();
    }

    function unlock() external onlyRole(OWNER_ROLE) vaultLocked {
        require(unlockedAt == 0, "Must not be unlocked yet");
        require(block.timestamp >= lockedAt + vestingPeriod, "Lock up must be over");
        unlockedAt = block.timestamp;
        emit Unlocked();
    }

    function claim() public vaultUnlocked returns (bool) {
        return _transferTokens(msg.sender);
    }

    /// @dev Any co-owner with OWNER_ROLE may claim on behalf of a beneficiary; former `onlyOwner`.
    function transferFor(address beneficiary) public onlyRole(OWNER_ROLE) vaultUnlocked returns (bool) {
        return _transferTokens(beneficiary);
    }

    function _claimableTokens(address beneficiary) internal view returns (uint256) {
        return allocations[beneficiary] - claimed[beneficiary];
    }

    function _transferTokens(address beneficiary) internal returns (bool) {
        uint256 amount = _claimableTokens(beneficiary);
        require(amount > 0, "Tokens to claim must be greater than zero");
        claimed[beneficiary] = claimed[beneficiary] + amount;
        totalClaimed = totalClaimed + amount;
        token.safeTransfer(beneficiary, amount);
        emit Distributed(beneficiary, amount);
        return true;
    }
}
