const express = require('express');
const cors = require('cors');
const authRoutes = require('./routes/auth');
const carteraRoutes = require('./routes/cartera');
const fichasRoutes = require('./routes/fichas');
const clientesRoutes = require('./routes/clientes');
const dashboardRoutes = require('./routes/dashboard');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json({ limit: '50mb' }));

app.use('/api/auth', authRoutes);
app.use('/api/cartera', carteraRoutes);
app.use('/api/fichas', fichasRoutes);
app.use('/api/clientes', clientesRoutes);
app.use('/api/dashboard', dashboardRoutes);

app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', db: 'db_cajatacna_ventas' });
});

app.listen(PORT, () => {
  console.log(`API Caja Tacna corriendo en http://localhost:${PORT}`);
});
