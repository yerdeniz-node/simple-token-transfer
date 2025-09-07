module simple_token_dapp::SimpleToken {
    use std::string::String;
    use std::signer;
    use aptos_framework::coin::{Self, Coin};
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_framework::account;
    use aptos_framework::event::{Self, EventHandle};
    use aptos_framework::table::{Self, Table};
    use aptos_std::table::{Self, Table as AptosTable};

    // Events
    struct TransferEvent has drop, store {
        from: address,
        to: address,
        amount: u64,
    }

    struct MintEvent has drop, store {
        to: address,
        amount: u64,
    }

    // Resource structs
    struct TokenBalance has key {
        balance: u64,
        transfer_events: EventHandle<TransferEvent>,
    }

    struct TokenInfo has key {
        name: String,
        symbol: String,
        decimals: u8,
        total_supply: u64,
        mint_events: EventHandle<MintEvent>,
    }

    struct AdminCap has key {
        admin: address,
    }

    // Errors
    const E_NOT_INITIALIZED: u64 = 1;
    const E_INSUFFICIENT_BALANCE: u64 = 2;
    const E_ALREADY_INITIALIZED: u64 = 3;
    const E_NOT_ADMIN: u64 = 4;
    const E_ZERO_AMOUNT: u64 = 5;

    // Initialize the token
    public entry fun initialize(account: &signer, name: String, symbol: String, decimals: u8) {
        let addr = signer::address_of(account);
        
        // Check if already initialized
        assert!(!exists<TokenInfo>(addr), E_ALREADY_INITIALIZED);
        
        // Initialize token info
        move_to(account, TokenInfo {
            name,
            symbol,
            decimals,
            total_supply: 0,
            mint_events: account::new_event_handle<MintEvent>(account),
        });

        // Initialize admin capability
        move_to(account, AdminCap {
            admin: addr,
        });
    }

    // Mint new tokens (admin only)
    public entry fun mint(admin: &signer, to: address, amount: u64) {
        let admin_addr = signer::address_of(admin);
        
        // Check if admin
        assert!(exists<AdminCap>(admin_addr), E_NOT_ADMIN);
        let admin_cap = borrow_global<AdminCap>(admin_addr);
        assert!(admin_cap.admin == admin_addr, E_NOT_ADMIN);
        
        // Check amount
        assert!(amount > 0, E_ZERO_AMOUNT);
        
        // Check if token is initialized
        assert!(exists<TokenInfo>(admin_addr), E_NOT_INITIALIZED);
        
        // Initialize balance if doesn't exist
        if (!exists<TokenBalance>(to)) {
            move_to(&account::create_account_for_test(to), TokenBalance {
                balance: 0,
                transfer_events: account::new_event_handle<TransferEvent>(&account::create_account_for_test(to)),
            });
        };
        
        // Update balances
        let token_info = borrow_global_mut<TokenInfo>(admin_addr);
        token_info.total_supply = token_info.total_supply + amount;
        
        let balance = borrow_global_mut<TokenBalance>(to);
        balance.balance = balance.balance + amount;

        // Emit mint event
        event::emit_event(&mut token_info.mint_events, MintEvent {
            to,
            amount,
        });
    }

    // Transfer tokens
    public entry fun transfer(from: &signer, to: address, amount: u64) {
        let from_addr = signer::address_of(from);
        
        // Check amount
        assert!(amount > 0, E_ZERO_AMOUNT);
        
        // Check if sender has sufficient balance
        assert!(exists<TokenBalance>(from_addr), E_NOT_INITIALIZED);
        let sender_balance = borrow_global_mut<TokenBalance>(from_addr);
        assert!(sender_balance.balance >= amount, E_INSUFFICIENT_BALANCE);
        
        // Initialize receiver balance if doesn't exist
        if (!exists<TokenBalance>(to)) {
            move_to(&account::create_account_for_test(to), TokenBalance {
                balance: 0,
                transfer_events: account::new_event_handle<TransferEvent>(&account::create_account_for_test(to)),
            });
        };
        
        // Update balances
        sender_balance.balance = sender_balance.balance - amount;
        let receiver_balance = borrow_global_mut<TokenBalance>(to);
        receiver_balance.balance = receiver_balance.balance + amount;
        
        // Emit transfer event
        event::emit_event(&mut sender_balance.transfer_events, TransferEvent {
            from: from_addr,
            to,
            amount,
        });
    }

    // Get balance
    public fun get_balance(addr: address): u64 {
        if (exists<TokenBalance>(addr)) {
            borrow_global<TokenBalance>(addr).balance
        } else {
            0
        }
    }

    // Get token info
    public fun get_token_info(addr: address): (String, String, u8, u64) {
        assert!(exists<TokenInfo>(addr), E_NOT_INITIALIZED);
        let info = borrow_global<TokenInfo>(addr);
        (info.name, info.symbol, info.decimals, info.total_supply)
    }

    // Test functions
    #[test]
    fun test_initialize() {
        let admin = account::create_account_for_test(@0x1);
        initialize(&admin, String::utf8(b"Test Token"), String::utf8(b"TEST"), 8);
    }

    #[test]
    fun test_mint() {
        let admin = account::create_account_for_test(@0x1);
        let user = account::create_account_for_test(@0x2);
        
        initialize(&admin, String::utf8(b"Test Token"), String::utf8(b"TEST"), 8);
        mint(&admin, @0x2, 1000);
        
        assert!(get_balance(@0x2) == 1000, 0);
    }

    #[test]
    fun test_transfer() {
        let admin = account::create_account_for_test(@0x1);
        let user1 = account::create_account_for_test(@0x2);
        let user2 = account::create_account_for_test(@0x3);
        
        initialize(&admin, String::utf8(b"Test Token"), String::utf8(b"TEST"), 8);
        mint(&admin, @0x2, 1000);
        
        transfer(&user1, @0x3, 500);
        
        assert!(get_balance(@0x2) == 500, 0);
        assert!(get_balance(@0x3) == 500, 0);
    }
}
