# Exchange Prices in Fluid Protocol

## The Two Exchange Price Systems

### 1. **Supply Exchange Price** (Used by D3)
```
Supply Exchange Price = Current Rate for Depositing Tokens
```
- **Higher than 1.0**: You get more "raw tokens" for each token you deposit
- **Grows over time**: As interest accrues, your deposits are worth more
- **Example**: If supply rate is 5% APY, your 100 USDC becomes worth 105 USDC after 1 year

### 2. **Borrow Exchange Price** (Used by D4)
```
Borrow Exchange Price = Current Rate for Borrowing Tokens  
```
- **Higher than 1.0**: You owe more "raw tokens" for each token you borrow
- **Grows over time**: As interest accrues, your debt increases
- **Example**: If borrow rate is 8% APY, your 100 USDC debt becomes 108 USDC after 1 year

## Why Different Prices?

### **Supply Rate < Borrow Rate** (Always)
- **Supply Rate**: 3-5% APY (what suppliers earn)
- **Borrow Rate**: 6-10% APY (what borrowers pay)
- **Spread**: The difference goes to protocol revenue and reserves

### **In DEX Context**:

**D3 (Smart Collateral)**:
- Uses supply prices because D3 positions act as **collateral**
- When you deposit into D3, you're essentially "supplying" to the protocol
- Your position earns at the supply rate

**D4 (Smart Debt)**:
- Uses borrow prices because D4 positions act as **debt**
- When you create D4 position, you're essentially "borrowing" from the protocol  
- Your position costs you the borrow rate

## Practical Example

Let's say:
- USDC Supply Exchange Price: 1.05 (5% accumulated interest)
- USDC Borrow Exchange Price: 1.08 (8% accumulated interest)

### D3 Swap (Supply-based):
```
User wants to swap 1000 USDC → ETH
Raw Adjusted Amount = 1000 * 1.05 = 1050 raw USDC
(User gets benefit of supply rate)
```

### D4 Swap (Borrow-based):
```  
User wants to swap 1000 USDC → ETH
Raw Adjusted Amount = 1000 * 1.08 = 1080 raw USDC
(User pays cost of borrow rate)
```

## User's Perspective

### **For Swapping**:
- **D3 pools**: Generally better rates for users (supply rate advantage)
- **D4 pools**: Higher cost due to borrow rate, but enables different strategies

### **For Providing Liquidity**:
- **D3 LPs**: Earn trading fees + benefit from supply rate on their collateral
- **D4 LPs**: Earn trading fees but pay borrow rate on their debt positions

### **Choice**:
Users choose which pool type based on:
1. **Available liquidity** in each pool type
2. **Better pricing** (D3 usually better for regular swaps)
3. **Strategy needs** (D4 for advanced debt strategies)

## Key Insight
The exchange prices create **different economic incentives**:
- **D3**: Encourages collateral-based strategies
- **D4**: Enables debt-based strategies
- **Both**: Allow the protocol to earn the spread between supply and borrow rates