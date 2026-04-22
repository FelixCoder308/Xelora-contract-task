/** @type import("hardhat/config").HardhatUserConfig */
module.exports = {
  solidity: {
    version: "0.8.28",
    settings: {
      optimizer: { enabled: true, runs: 200 },
      // OZ 5.6+ uses mcopy; requires a Cancun-capable EVM (see https://eips.ethereum.org/EIPS/eip-5656)
      evmVersion: "cancun",
    },
  },
  // OpenZeppelin is imported from `node_modules`; project sources are under `contracts/`.
};
