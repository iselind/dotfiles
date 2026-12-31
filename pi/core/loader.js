const fs = require('fs');
const path = require('path');
const { Agent } = require('./agent');

function loadAgents(localDir, globalDir) {
  const agents = [];
  const directories = [localDir, globalDir].filter(dir => dir && fs.existsSync(dir));

  directories.forEach(dir => {
    const files = fs.readdirSync(dir);

    files.forEach(file => {
      if (file.endsWith('.md')) {
        const filePath = path.join(dir, file);
        const content = fs.readFileSync(filePath, 'utf8');
        
        // Parse Frontmatter
        const match = content.match(/^---\n([\s\S]*?)\n---/);
        if (!match) return;

        const frontmatterRaw = match[1];
        const instructions = content.split('---').slice(2).join('\n').trim();
        
        const metadata = {};
        frontmatterRaw.split('\n').forEach(line => {
          const parts = line.split(':');
          if (parts.length >= 2) {
            const key = parts[0].trim();
            let value = parts.slice(1).join(':').trim();
            
            if (key === 'capabilities') {
              // Handles [a,b,c] or a,b,c
              value = value.replace(/[\[\]]/g, '').split(',').map(s => s.trim()).filter(s => s !== '');
            } else if (key === 'context_length') {
              value = parseInt(value, 10);
            }
            metadata[key] = value;
          }
        });

        // Validate mandatory fields
        if (metadata.name && metadata.model && metadata.context_length && Array.isArray(metadata.capabilities)) {
          agents.push(new Agent(
            metadata.name,
            metadata.model,
            metadata.context_length,
            instructions
          ));
        }
      }
    });
  });

  return agents;
}

module.exports = { loadAgents };
