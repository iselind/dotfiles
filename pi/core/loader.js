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
          const [key, ...val] = line.split(':').map(s => s.trim());
          if (key && val.length > 0) {
            metadata[key] = val.join(':').trim();
          }
        });

        // Validate mandatory fields
        if (metadata.name && metadata.model && metadata.context_length) {
          agents.push(new Agent(
            metadata.name,
            metadata.model,
            parseInt(metadata.context_length, 10),
            instructions
          ));
        }
      }
    });
  });

  return agents;
}

module.exports = { loadAgents };
