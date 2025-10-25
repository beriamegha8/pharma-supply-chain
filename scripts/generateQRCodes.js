// QR Code Generation Script for Pharmaceutical Supply Chain
// Generates QR codes for each batch with required data

const QRCode = require('qrcode');
const fs = require('fs');
const path = require('path');

// Sample batch data
const batches = [
  {
    batchId: 'BATCH001',
    tokenId: '1',
    contractAddress: '0x1234567890abcdef1234567890abcdef12345678',
    verificationUrl: 'http://localhost:3000/batch/BATCH001'
  },
  // Add more batches as needed
];

const outputDir = path.join(__dirname, '../qrcodes');
if (!fs.existsSync(outputDir)) {
  fs.mkdirSync(outputDir);
}

batches.forEach(async (batch) => {
  const qrData = {
    batchId: batch.batchId,
    tokenId: batch.tokenId,
    contractAddress: batch.contractAddress,
    verificationUrl: batch.verificationUrl
  };
  const qrString = JSON.stringify(qrData);
  const filePath = path.join(outputDir, `${batch.batchId}_qr.png`);
  await QRCode.toFile(filePath, qrString, {
    color: {
      dark: '#000',
      light: '#FFF'
    }
  });
  console.log(`QR code generated for ${batch.batchId}: ${filePath}`);
});
