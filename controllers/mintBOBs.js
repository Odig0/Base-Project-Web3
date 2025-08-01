const { ethers } = require("ethers");
const dotenv = require('dotenv');
const { getExchangeRate } = require('../utils/exchangeRate');  // Importar la función de tipo de cambio
const { contractAddress, contractABI } = require('../config/ethersConfig');  // Importar ABI y dirección del contrato
dotenv.config();

// Leer variables del archivo .env
const provider = new ethers.JsonRpcProvider(process.env.ETHEREUM_NODE_URL);
const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);

// Instanciamos el contrato de BOB Token
const bobTokenContract = new ethers.Contract(contractAddress, contractABI, wallet);

// Función para minting BOBs
async function mintBOBs(userAddress, amount) {
    if (isNaN(amount)) {
        throw new Error("Invalid amount");
    }

    console.log("Amount received:", amount);  // Log de la cantidad recibida

    // Obtén el tipo de cambio actual de la API
    const exchangeRate = await getExchangeRate();
    console.log("Exchange rate:", exchangeRate);  // Log del tipo de cambio obtenido

    // Convertir el amount a unidades de 18 decimales
    const parsedAmount = ethers.utils.parseUnits((amount * exchangeRate).toString(), 18);
    console.log("Parsed amount:", parsedAmount.toString());  // Log de la cantidad convertida

    // Interactuar con el contrato de BOB
    const mintTx = await bobTokenContract.mint(userAddress, parsedAmount);
    await mintTx.wait();  // Esperar a que la transacción se confirme

    console.log("Transaction Hash:", mintTx.hash);  // Log del hash de la transacción

    return mintTx;  // Retornar la transacción
}

module.exports = { mintBOBs };
