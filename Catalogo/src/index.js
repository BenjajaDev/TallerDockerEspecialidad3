const express = require('express');
const { Pool } = require('pg');
const os = require('os');

const app = express();
const port = 3000;

// configuración de postgres con las variables de entorno
const pool = new Pool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  port: process.env.DB_PORT,
});

// endpoint para el healthcheck
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok' });
});

// endpoint principal que trae los items
app.get('/items', async (req, res) => {
  try {
    const { rows } = await pool.query('SELECT * FROM items');
    
    // incluir el hostname para ver el balanceo de carga
    res.json({
      host: os.hostname(), 
      items: rows 
    });

  } catch (err) {
    console.error('Error al consultar la base de datos:', err);
    res.status(500).json({ error: 'Error interno del servidor', details: err.message });
  }
});

// endpoint raíz
app.get('/', (req, res) => {
  res.json({
    message: 'API del catálogo funcionando',
    host: os.hostname(),
    endpoints: ['/health', '/items']
  });
});

// iniciar servidor
app.listen(port, () => {
  console.log(`API (Host: ${os.hostname()}) escuchando en el puerto ${port}`);
});