# Simple Token DApp

A simple but functional token transfer DApp built with Aptos Move. This project demonstrates basic blockchain functionality including token minting, transfers, and balance management.

## 🚀 Features

- **Token Creation**: Create your own token with custom name, symbol, and decimals
- **Token Minting**: Admin can mint new tokens to any address
- **Token Transfers**: Users can transfer tokens between addresses
- **Balance Queries**: Check token balances for any address
- **Event Logging**: All transfers and mints are logged as events
- **Admin Controls**: Secure admin-only minting functionality

## 📁 Project Structure

```
simple-token-dapp/
├── Move.toml              # Project configuration
├── sources/
│   └── SimpleToken.move   # Main token contract
├── .gitignore             # Git ignore file
└── README.md              # This file
```

## 🛠️ Installation

1. Install Aptos CLI:
```bash
curl -fsSL "https://aptos.dev/scripts/install_cli.py" | python3
```

2. Clone the project:
```bash
git clone <repo-url>
cd simple-token-dapp
```

## 🎯 Usage

### Testing
```bash
aptos move test
```

### Compiling
```bash
aptos move compile
```

### Available Functions

1. **initialize(account, name, symbol, decimals)** - Initialize the token
2. **mint(admin, to, amount)** - Mint new tokens (admin only)
3. **transfer(from, to, amount)** - Transfer tokens between addresses
4. **get_balance(addr)** - Get token balance for an address
5. **get_token_info(addr)** - Get token information

## 📚 Move Concepts Demonstrated

- **Resources**: TokenBalance, TokenInfo, AdminCap
- **Events**: TransferEvent, MintEvent
- **Access Control**: Admin-only minting
- **Error Handling**: Custom error codes
- **Testing**: Unit tests for all functions

## 🔒 Security Features

- Admin-only minting capability
- Balance validation before transfers
- Zero amount protection
- Proper access control

## 🎉 Perfect for Hackathons

This DApp is ideal for hackathons because:
- ✅ Simple but functional
- ✅ Demonstrates core blockchain concepts
- ✅ Well-documented and tested
- ✅ Easy to extend and modify
- ✅ Professional code structure

## 🚀 Next Steps

Extend this DApp with:
- Frontend integration
- Advanced token features
- DeFi functionality
- NFT integration
- Governance mechanisms

## 📝 License

MIT License

---

**Built with Aptos Move 🚀**