//SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import { D3EchidnaTest } from "./d3/D3EchidnaTest.sol";
import { D4EchidnaTest } from "./d4/D4EchidnaTest.sol";
import { MoneyMarketEchidnaTest } from "./moneymarket/MoneyMarketEchidnaTest.sol";

contract FluidD3Echidna is D3EchidnaTest {}

contract FluidD4Echidna is D4EchidnaTest {}

contract FluidMoneyMarketEchidna is MoneyMarketEchidnaTest {}
