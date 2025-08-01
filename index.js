const express = require('express');
const bodyParser = require('body-parser');
const dotenv = require('dotenv');
const mintRouter = require('./routes/mintBOBsRouter');

dotenv.config();

const app = express();
const port = process.env.PORT || 3000;

// Middleware para parsear el cuerpo de las peticiones
app.use(bodyParser.json());

// Ruta principal
app.get('/', (req, res) => {
    res.send('CriptoNFC Wallet Backend');
});

// Usar las rutas de minting de BOBs
app.use('/api', mintRouter);

// Iniciar el servidor
app.listen(port, () => {
    console.log(`Server is running on port ${port}`);
});
