const axios = require('axios');

// Función para obtener el tipo de cambio de la API
async function getExchangeRate() {
    try {
        const response = await axios.get('https://us-central1-dolare.cloudfunctions.net/p2pPrice');
        return response.data.tipoDeCambio;  // Devuelve el tipo de cambio actual
    } catch (error) {
        console.error("Error al obtener el tipo de cambio:", error);
        throw new Error("No se pudo obtener el tipo de cambio");
    }
}

module.exports = { getExchangeRate };
