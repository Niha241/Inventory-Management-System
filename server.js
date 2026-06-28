const express = require('express');
const cors = require('cors');
const { executeQuery } = require('./db');

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.static('public'));

// 1. Core Health Check (Aapka working check point)
app.get('/', (req, res) => {
  res.send('Inventory Management API is up and running!');
});

// 2. Production KPI Dashboard Endpoint (With explicit SYSTEM user ownership path)
app.get('/api/dashboard/kpis', async (req, res) => {
  try {
    const sql = `
      SELECT 
        (SELECT COUNT(*) FROM SYSTEM.ASSETS WHERE STATUS NOT IN ('Retired', 'Disposed')) AS TOTAL_ASSETS,
        (SELECT NVL(SUM(PURCHASE_COST), 0) FROM SYSTEM.ASSETS) AS TOTAL_INVESTMENT,
        (SELECT COUNT(*) FROM SYSTEM.MAINTENANCE_TICKETS WHERE STATUS NOT IN ('Resolved', 'Closed', 'Cancelled')) AS OPEN_TICKETS,
        (SELECT COUNT(*) FROM SYSTEM.ASSETS WHERE WARRANTY_EXPIRY <= TRUNC(SYSDATE) + 30 AND STATUS NOT IN ('Retired', 'Disposed')) AS EXPIRING_WARRANTIES
      FROM DUAL`;
    
    const rows = await executeQuery(sql);
    
    res.json({
      totalAssets: Number(rows[0].TOTAL_ASSETS),
      totalInvestment: Number(rows[0].TOTAL_INVESTMENT),
      openTickets: Number(rows[0].OPEN_TICKETS),
      expiringWarranties: Number(rows[0].EXPIRING_WARRANTIES)
    });
  } catch (err) {
    res.status(500).json({ error: "Failed to fetch production KPIs", details: err.message });
  }
});

// 3. Status Breakdown Distribution Chart
app.get('/api/dashboard/status-distribution', async (req, res) => {
  try {
    const sql = `SELECT STATUS, COUNT(*) AS COUNT FROM SYSTEM.ASSETS GROUP BY STATUS`;
    const rows = await executeQuery(sql);
    res.json(rows.map(r => ({ status: r.STATUS, count: Number(r.COUNT) })));
  } catch (err) {
    res.status(500).json({ error: "Failed to fetch asset distribution data", details: err.message });
  }
});

// 4. Global Asset Assignment Table
app.get('/api/dashboard/assignments', async (req, res) => {
  try {
    const sql = `
      SELECT 
        RAWTOHEX(a.ASSET_ID) AS ASSET_HEX,
        a.ASSET_TAG, 
        a.CATEGORY, 
        a.MODEL_NUMBER, 
        a.STATUS,
        l.BUILDING_NAME || ' - ' || l.FLOOR AS PHYSICAL_LOCATION
      FROM SYSTEM.ASSETS a
      LEFT JOIN SYSTEM.LOCATIONS l ON a.LOCATION_ID = l.LOCATION_ID
      WHERE ROWNUM <= 15`;
      
    const rows = await executeQuery(sql);
    res.json(rows.map(r => ({
      asset_id: r.ASSET_HEX,
      asset_tag: r.ASSET_TAG,
      category: r.CATEGORY,
      model_number: r.MODEL_NUMBER,
      status: r.STATUS,
      physical_location: r.PHYSICAL_LOCATION || 'Unassigned / In Transit'
    })));
  } catch (err) {
    res.status(500).json({ error: "Failed to fetch hardware asset tracks", details: err.message });
  }
});

const PORT = 3000;
app.listen(PORT, () => {
  console.log(`🚀 Production Dashboard Server active on Port ${PORT}`);
});