// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

contract VulnerableDex {
   uint256 x;
    function unsafeAdd(uint256 x) public pure returns (uint256) {
    unchecked {
        x = x + 1;
        return x;
    }
}

}
