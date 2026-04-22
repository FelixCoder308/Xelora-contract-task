// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

// Interview task: all former `onlyOwner` checks use OpenZeppelin 5 `onlyRole(OWNER_ROLE)` from Recoverable → MultiOwnable.
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Pausable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import {Recoverable} from "./Recoverable.sol";
import {IUpgradeAgent} from "./tokenmarket/UpgradeAgent.sol";

/**
 * @title UpgradeableToken
 * @dev Token with opt-in burn-to-upgrade. Inherits {ERC20Pausable} so {XeloraCoin} has one ERC-20
 *      base; `whenNotPaused` still applies to transfers while upgrade agent logic uses {canUpgrade}.
 *      Multi-owner: `setUpgradeAgent` is `onlyRole(OWNER_ROLE)` (see MultiOwnable).
 */
abstract contract UpgradeableToken is ERC20Pausable, Recoverable {
    /** @dev The contract that receives burned tokens and mints/records on the new system. */
    IUpgradeAgent public upgradeAgent;
    uint256 public totalUpgraded = 0;

    enum UpgradeState {
        Unknown,
        NotAllowed,
        WaitingForAgent,
        ReadyToUpgrade,
        Upgrading
    }

    event Upgrade(address indexed from, address indexed to, uint256 value);
    event UpgradeAgentSet(address upgradeAgent);

    /// @param name_ ERC-20 name (subclasses like mocks override via constructor)
    /// @param symbol_ ERC-20 symbol
    /// @param initialOwners passed through to {Recoverable}/{MultiOwnable} for OWNER_ROLE
    constructor(
        string memory name_,
        string memory symbol_,
        address[] memory initialOwners
    ) ERC20(name_, symbol_) Recoverable(initialOwners) {}

    /// @dev Optional hook used by the upgrade path; token stays non-upgradeable while false (e.g. paused).
    function canUpgrade() public view virtual returns (bool);

    function upgrade(uint256 value) public {
        UpgradeState state = getUpgradeState();
        require(
            state == UpgradeState.ReadyToUpgrade || state == UpgradeState.Upgrading,
            "State must be correct for upgrade"
        );
        require(value > 0, "Upgrade value must be greater than zero");

        _burn(_msgSender(), value);
        totalUpgraded += value;

        upgradeAgent.upgradeFrom(_msgSender(), value);
        emit Upgrade(_msgSender(), address(upgradeAgent), value);
    }

    /**
     * @dev Formerly `onlyOwner` — any account with OWNER_ROLE (Multiownable) may set the agent.
     */
    function setUpgradeAgent(IUpgradeAgent newAgent) external onlyRole(OWNER_ROLE) {
        require(canUpgrade(), "Ensure the token is upgradeable in the first place");
        require(address(newAgent) != address(0), "Ensure upgrade agent address is not blank");
        require(getUpgradeState() != UpgradeState.Upgrading, "Ensure upgrade has not started");

        upgradeAgent = newAgent;
        require(upgradeAgent.isUpgradeAgent(), "New upgradeAgent must be UpgradeAgent");
        require(upgradeAgent.originalSupply() == totalSupply(), "Make sure that token supplies match in source and target token contracts");
        emit UpgradeAgentSet(address(upgradeAgent));
    }

    function getUpgradeState() public view returns (UpgradeState) {
        if (!canUpgrade()) return UpgradeState.NotAllowed;
        else if (address(upgradeAgent) == address(0)) return UpgradeState.WaitingForAgent;
        else if (totalUpgraded == 0) return UpgradeState.ReadyToUpgrade;
        else return UpgradeState.Upgrading;
    }
}
