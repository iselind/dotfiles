const { loadAgents } = require('./core/loader');

const pluginsDir = './plugins';
const agents = loadAgents(pluginsDir);

console.log(`Loaded ${agents.length} agents:`);
agents.forEach(agent => {
  console.log(`- ${agent.name} (Model: ${agent.model})`);
});

// Example: Execute a task with the first loaded agent
if (agents.length > 0) {
  const result = agents[0].execute('Hello, Agent!');
  console.log(`Result: ${result}`);
}
