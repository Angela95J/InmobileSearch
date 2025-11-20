module.exports = {
  networks: {
    development: {
      host: "192.168.1.14",  // IP de tu laptop en la red WiFi
      port: 7545,            // Puerto por defecto de Ganache Desktop
      network_id: "5777",    // Network ID de Ganache (también puede ser 1337)
      gas: 6721975,          // Gas limit
      gasPrice: 20000000000  // 20 Gwei
    },
  },

  compilers: {
    solc: {
      version: "0.8.10",
      settings: {
        optimizer: {
          enabled: false,
          runs: 200
        },
      }
    },
  }
};
