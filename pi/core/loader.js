const fs = require('fs');
const path = require('path');
const { Agent } = require('./agent');

function loadAgents(localDir, globalDir) {
  const agents = [];
  const directories = [localDir, globalDir].filter(dir => dir && fs.existsSync(dir));

  directories.forEach(dir => {
    const pluginFolders = fs.readdirSync(dir);

    pluginFolders.forEach(folder => {
      const folderPath = path.join(dir, folder);
      if (fs.statSync(folderPath).isDirectory()) {
        try {
          const pkg = JSON.parse(fs.readFileSync(path.join(folderPath, 'package.json'), 'utf8'));
          const agentModule = require(path.join(folderPath, pkg.entrypoint));
          
          if (agentModule.BasicAgent) {
            agents.push(new agentModule.BasicAgent(pkg.name, 'default_model'));
          }
        } catch (e) {
          // Skip folders that aren't valid plugins
        }
      }
    });
  });

  return agents;
}

module.exports = { loadAgents };
