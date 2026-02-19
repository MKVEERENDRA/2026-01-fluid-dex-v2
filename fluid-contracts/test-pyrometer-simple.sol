// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

contract SimpleDex {
    uint256 public totalSupply;
    mapping(address => uint256) private balances;
    
    function deposit(uint256 amount) external {
        balances[msg.sender] += amount;
        totalSupply += amount;
    }
    
    function withdraw(uint256 amount) external {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
        totalSupply -= amount;
    }
    
    function transfer(address to, uint256 amount) external {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
        balances[to] += amount;
    }
}
