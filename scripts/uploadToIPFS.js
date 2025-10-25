// IPFS Upload Script using web3.storage
// Uploads files from ipfs_storage folders to IPFS and returns CIDs

const { Web3Storage, getFilesFromPath } = require('web3.storage');
const path = require('path');
const fs = require('fs');

// TODO: Replace with your own web3.storage API token
const WEB3_STORAGE_TOKEN = 'YOUR_API_TOKEN_HERE';
const client = new Web3Storage({ token: WEB3_STORAGE_TOKEN });

async function uploadFolder(folderPath) {
  const files = await getFilesFromPath(folderPath);
  const cid = await client.put(files);
  console.log(`Uploaded ${folderPath} to IPFS. CID: ${cid}`);
  return cid;
}

async function main() {
  const folders = [
    path.join(__dirname, '../ipfs_storage/batch_images'),
    path.join(__dirname, '../ipfs_storage/qrcodes'),
    path.join(__dirname, '../ipfs_storage/batch_docs'),
    path.join(__dirname, '../ipfs_storage/metadata_json')
  ];

  for (const folder of folders) {
    if (fs.existsSync(folder)) {
      await uploadFolder(folder);
    } else {
      console.log(`Folder not found: ${folder}`);
    }
  }
}

main().catch(console.error);
