// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

contract SimpleDex {
    mapping(address => uint256) public balances;
    
    function deposit(uint256 amount) external {
        balances[msg.sender] += amount;
    }
    
    function withdraw(uint256 amount) external {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
    }
    
    function transfer(address to, uint256 amount) external {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
        balances[to] += amount;
    }
    
    function getBalance(address user) external view returns (uint256) {
        return balances[user];
    }
}
