const express = require('express');
const { mintBOBs } = require('../controllers/mintBOBs');

const router = express.Router();

// Endpoint para minting de BOBs
router.post('/mint-bobs', async (req, res) => {
    const { userAddress, amount } = req.body;

    if (!userAddress || !amount) {
        return res.status(400).json({ error: "userAddress and amount are required" });
    }

    try {
        // Llamamos a la función mintBOBs del controlador
        const tx = await mintBOBs(userAddress, amount);
        res.status(200).json({ transactionHash: tx.hash });  // Responder con el hash de la transacción
    } catch (error) {
        console.error("Error en minting:", error);
        res.status(500).json({ error: error.message });  // Manejo de errores
    }
});

module.exports = router;
