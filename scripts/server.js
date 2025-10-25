const express = require('express');
const path = require('path');

const app = express();
const PORT = 3000;

// Serve the verification page for the batch
app.get('/batch/BATCH001', (req, res) => {
  res.sendFile(path.join(__dirname, '../batch-verification.html'));
});

app.listen(PORT, () => {
  console.log(`Verification server running at http://localhost:${PORT}/batch/BATCH001`);
});
