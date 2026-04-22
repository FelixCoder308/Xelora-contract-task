// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {Recoverable} from "../Recoverable.sol";

/**
 * @dev Receives ETH for testing {Recoverable.reclaimEther}; `initialOwners` must include test wallet(s).
 */
contract PayableRecoverableMock is Recoverable {
    constructor(address[] memory initialOwners) Recoverable(initialOwners) {}

    receive() external payable {}
}
