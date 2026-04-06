#!/usr/bin/env node
/**
 * Setup script to initialize the Library Management System
 * Creates all necessary directories and files
 */

const fs = require('fs');
const path = require('path');

const basePath = __dirname;

// Define directory structure
const directories = [
    'server/config',
    'server/routes',
    'server/middleware',
    'client/css',
    'client/js'
];

console.log('📁 Creating directory structure...\n');

// Create directories
directories.forEach(dir => {
    const fullPath = path.join(basePath, dir);
    if (!fs.existsSync(fullPath)) {
        fs.mkdirSync(fullPath, { recursive: true });
        console.log(`✓ Created: ${dir}`);
    } else {
        console.log(`- Already exists: ${dir}`);
    }
});

console.log('\n✓ Setup complete!');
console.log('\nNext steps:');
console.log('1. Run: npm install');
console.log('2. Create .env file from .env.example');
console.log('3. Set up MySQL database using database-schema.sql and sample-data.sql');
console.log('4. Run: npm start');
