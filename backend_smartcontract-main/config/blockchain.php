<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Blockchain Mode
    |--------------------------------------------------------------------------
    |
    | Mode: 'ganache' for development, 'production' for mainnet/testnets
    |
    */

    'mode' => env('BLOCKCHAIN_MODE', 'ganache'),

    /*
    |--------------------------------------------------------------------------
    | Ganache Wallets (Development Only)
    |--------------------------------------------------------------------------
    |
    | Pre-configured wallets from Ganache for development
    | These are assigned automatically to new users in ganache mode
    |
    */

    // IMPORTANTE: Estas wallets deben coincidir con las de tu instancia de Ganache
    // Para obtener tus wallets reales:
    // 1. Abre Ganache Desktop
    // 2. Ve a la pestaña "Accounts"
    // 3. Copia las direcciones y claves privadas de las primeras 10 cuentas
    // 4. Reemplaza los valores a continuación
    'ganache_wallets' => [
        // Wallet 1 - YA CONFIGURADA
        [
            'address' => '0x5b44e4e6c4047ea2cd10C7dc9f7426cAc019c5ad',
            'private_key' => '0xdf33915660d40860c1e596c703de314f033d8455924187ec80b0a385e1bd3cf0',
        ],
        // Wallet 2 - YA CONFIGURADA
        [
            'address' => '0xb3DFEeADd70e718a55d4A668C5246c3037F37729',
            'private_key' => '0xf64291ba32ea7a82a91ec0b981c4f8c42751adcb5cf75bd922c4b8a313c1b6b6',
        ],
        // Wallet 3 - REEMPLAZAR CON TUS DATOS DE GANACHE
        [
            'address' => '0x5807fd5F2F7370A9d043CEA0496422AB87A98627',
            'private_key' => '0xb3635d21dfd6bda6c2a526abb51960cb2499f3ff61059a19d840f0ef19a2ee30',
        ],
        // Wallet 4 - REEMPLAZAR CON TUS DATOS DE GANACHE
        [
            'address' => '0x7715649d18EaB1660d0c815F46741E5F2d109DfD',
            'private_key' => '0x40e94c887941259eefcb2559682ef1a3ddea0ec5de541ad0df21ce598bb67e60',
        ],
        // Wallet 5 - REEMPLAZAR CON TUS DATOS DE GANACHE
        [
            'address' => '0xc4445f4F591bbF568A9671f4cFc609C006E78EBF',
            'private_key' => '0xbe4379a082ac5b3e8320f2563d5a92bfcf58c3da5f70a787805215e670719e69',
        ],
        // Wallet 6 - REEMPLAZAR CON TUS DATOS DE GANACHE
        [
            'address' => '0xFF5baCeB79DCcFd46e8D30af26DdaaDeB7404804',
            'private_key' => '0x9df6a34818ea3fb5d035ce8ec2b78af481f5f17a025c843544e4f8767e25e00a',
        ],
        // Wallet 7 - REEMPLAZAR CON TUS DATOS DE GANACHE
        [
            'address' => '0x1C61dAc214B9Cb2027E6F9113028d9610e5d85C9',
            'private_key' => '0x609586df6564566c11731a272fc56aaccf6ed73da0a3dd99fa4af0cf33eeeec9',
        ],
        // Wallet 8 - REEMPLAZAR CON TUS DATOS DE GANACHE
        [
            'address' => '0xBf4De2D49695e54fDC50E24B3B47c4E04fF75525',
            'private_key' => '0xc8b75f9353288d0c74ba2ac7ab1e7137f3c424088d59b6578faaa6e250325f61',
        ],
        // Wallet 9 - REEMPLAZAR CON TUS DATOS DE GANACHE
        [
            'address' => '0x5819AaC75754Dcc6E4CA148984a299605890a11d',
            'private_key' => '0x05a0ab98d710f8c08ba25249ac8d4ff4f474943bb77db82f094c0797d36c06d4',
        ],
        // Wallet 10 - REEMPLAZAR CON TUS DATOS DE GANACHE
        [
            'address' => '0x8B0C948294950a3f1B8E2ECd247020Cbee933f75',
            'private_key' => '0xcaf298454951ed9bf6e0755645c698fa7320f6c124f19e91cfd0cde96e32eb25',
        ],
    ],

    /*
    |--------------------------------------------------------------------------
    | Blockchain Enabled
    |--------------------------------------------------------------------------
    |
    | This value determines if blockchain functionality is enabled.
    | Set to false to disable all blockchain operations.
    |
    */

    'enabled' => env('BLOCKCHAIN_ENABLED', true),

    /*
    |--------------------------------------------------------------------------
    | RPC URL
    |--------------------------------------------------------------------------
    |
    | The RPC URL of your Ethereum node (Ganache, Infura, Alchemy, etc.)
    |
    */

    'rpc_url' => env('BLOCKCHAIN_RPC_URL', 'http://127.0.0.1:7545'),

    /*
    |--------------------------------------------------------------------------
    | Chain ID
    |--------------------------------------------------------------------------
    |
    | The chain ID of the blockchain network
    | Ganache local: 1337 or 5777
    | Ethereum Mainnet: 1
    | Sepolia Testnet: 11155111
    |
    */

    'chain_id' => env('BLOCKCHAIN_CHAIN_ID', 5777),

    /*
    |--------------------------------------------------------------------------
    | Smart Contract Address
    |--------------------------------------------------------------------------
    |
    | The deployed address of the RentalContract smart contract
    |
    */

    'contract_address' => env('BLOCKCHAIN_CONTRACT_ADDRESS'),

    /*
    |--------------------------------------------------------------------------
    | Wallet Configuration
    |--------------------------------------------------------------------------
    |
    | Backend wallet used for signing transactions
    |
    */

    'wallet_address' => env('BLOCKCHAIN_WALLET_ADDRESS'),

    'wallet_private_key' => env('BLOCKCHAIN_WALLET_PRIVATE_KEY'),

    /*
    |--------------------------------------------------------------------------
    | Gas Configuration
    |--------------------------------------------------------------------------
    |
    | Default gas settings for transactions
    |
    */

    'gas_limit' => env('BLOCKCHAIN_GAS_LIMIT', 3000000),

    'gas_price' => env('BLOCKCHAIN_GAS_PRICE', '20000000000'), // 20 Gwei

    /*
    |--------------------------------------------------------------------------
    | Transaction Timeout
    |--------------------------------------------------------------------------
    |
    | Maximum time (in seconds) to wait for transaction confirmation
    |
    */

    'transaction_timeout' => env('BLOCKCHAIN_TX_TIMEOUT', 60),

];
