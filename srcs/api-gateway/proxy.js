const { createProxyMiddleware } = require('http-proxy-middleware');

const createInventoryProxy = () => {
  const target = `http://${process.env.INVENTORY_IP}:${process.env.INVENTORY_PORT}`;
  
  return createProxyMiddleware({
    target,
    changeOrigin: true,
    pathRewrite: {
      '^/api/movies': '/api/movies'
    },
    onProxyReq: (proxyReq, req, res) => {
      console.log(`Proxying to inventory: ${req.method} ${target}${req.url}`);
    },
    onError: (err, req, res) => {
      console.error('Proxy Error:', err);
      res.status(500).json({ error: 'Inventory service unavailable' });
    }
  });
};

module.exports = {
  createInventoryProxy
};