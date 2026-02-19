# Fluid Protocol Semgrep Rules

This directory contains Semgrep rules for security analysis of the Fluid dexV2 and MoneyMarket protocols.

## Rule Categories

### dexV2 Protocol Rules
- **dexv2-reentrancy.yaml**: Detects reentrancy vulnerabilities in swap and liquidity operations
- **dexv2-access-control.yaml**: Identifies access control issues and authentication bypasses
- **dexv2-price-manipulation.yaml**: Detects price oracle manipulation and missing validations
- **dexv2-integer-overflow.yaml**: Finds integer overflow/underflow vulnerabilities in calculations

### MoneyMarket Protocol Rules
- **moneymarket-liquidation.yaml**: Detects liquidation vulnerabilities and race conditions
- **moneymarket-position-management.yaml**: Identifies position management security issues
- **moneymarket-oracle-dependency.yaml**: Detects oracle manipulation and stale price vulnerabilities

### General DeFi Rules
- **general-defi-vulnerabilities.yaml**: Common DeFi vulnerabilities affecting both protocols

## Usage

### Install Semgrep
```bash
pip install semgrep
```

### Run All Rules
```bash
semgrep --config=semgrep-rules/ contracts/
```

### Run Specific Rule Category
```bash
# Run only dexV2 rules
semgrep --config=semgrep-rules/dexv2-*.yaml contracts/

# Run only MoneyMarket rules
semgrep --config=semgrep-rules/moneymarket-*.yaml contracts/

# Run general DeFi rules
semgrep --config=semgrep-rules/general-defi-vulnerabilities.yaml contracts/
```

### Run with Auto-Fix (where applicable)
```bash
semgrep --config=semgrep-rules/ --autofix contracts/
```

## Rule Severity Levels

- **ERROR**: Critical security vulnerabilities that should be fixed immediately
- **WARNING**: Potential security issues that require investigation
- **INFO**: Best practice violations and code quality issues

## Coverage

The rules cover the following vulnerability types:

### Critical Vulnerabilities
- Reentrancy attacks
- Access control bypasses
- Integer overflow/underflow
- Oracle manipulation
- Liquidation race conditions

### Important Security Issues
- Missing authentication checks
- Price validation failures
- Position cap bypasses
- Unchecked external calls

### Best Practice Violations
- Missing event emissions
- Front-running vulnerabilities
- Gas limit issues
- Code quality improvements

## False Positives

Some rules may generate false positives. Review each finding carefully and consider:

1. The specific context of the code
2. Whether proper safeguards exist (e.g., reentrancy guards)
3. If the finding is in test code or mock contracts
4. Whether the pattern is intentional and secure in the specific implementation

## Customization

You can customize the rules by:

1. Modifying severity levels based on your risk tolerance
2. Adding protocol-specific patterns
3. Tuning false positive rates
4. Adding custom metadata for your organization

## Integration

These rules can be integrated into:

- CI/CD pipelines
- Pre-commit hooks
- Security scanning workflows
- Code review processes

## Contributing

To add new rules:

1. Create a new YAML file in the appropriate category
2. Follow the existing rule structure
3. Test the rule against the codebase
4. Update this README with the new rule description

## Support

For questions or issues with these rules, please refer to:
- Semgrep documentation: https://semgrep.dev/docs/
- Fluid protocol documentation
- Security team guidelines
