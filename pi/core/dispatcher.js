const { loadAgents } = require('./loader');

class Dispatcher {
  constructor() {
    // Load agents from local and global directories
    this.agents = loadAgents('./agents', process.env.HOME + '/.pi/agents');
  }

  async dispatch(userPrompt) {
    // 1. Check for Explicit Prefix (e.g., :coord or :coordinator)
    const prefixMatch = userPrompt.match(/^:([a-zA-Z0-9_-]+)\s*(.*)/);
    if (prefixMatch) {
      const prefix = prefixMatch[1].toLowerCase();
      const actualPrompt = prefixMatch[2];
      
      const matches = this.agents.filter(a => a.name.toLowerCase().startsWith(prefix));

      if (matches.length === 1) {
        console.log(`[Dispatcher] Explicit route to ${matches[0].name}`);
        return matches[0].execute(actualPrompt);
      } else if (matches.length > 1) {
        throw new Error(`Ambiguous prefix: "${prefix}" matches multiple agents (${matches.map(a => a.name).join(', ')}). Please be more specific.`);
      }
      // If 0 matches, fall through to semantic routing
    }

    // 2. Semantic Routing
    const bestAgent = await this.routeSemantically(userPrompt);

    if (bestAgent) {
      console.log(`[Dispatcher] Semantic route to ${bestAgent.name}`);
      return bestAgent.execute(userPrompt);
    }

    // 3. Fallback (Pass-through)
    console.log(`[Dispatcher] Fallback to standard Pi chat.`);
    // This would be the standard Pi call
    return pi.chat({
      prompt: userPrompt,
    });
  }

  async routeSemantically(userPrompt) {
    const routingPrompt = `
      You are a router. Your job is to select the best agent for the user's request.
      
      Available Agents:
      ${this.agents.map(a => `- ${a.name}: ${a.capabilities.join(', ')}`).join('\n')}

      User Request: "${userPrompt}"

      Instructions:
      1. Analyze the user's request.
      2. Match it against the capabilities of the agents.
      3. If a specific agent's capabilities clearly overlap with the request, respond with only that agent's name (e.g., "Coordinator").
      4. If the request is a general query, a greeting, or doesn't clearly match a specific agent's capabilities, respond with "none".
      
      Respond with only the name of the agent or "none".
    `;

    try {
      const response = await pi.chat({
        model: 'gemma4:12b',
        system: routingPrompt,
        prompt: "Identify the agent name.",
        context_window: 1024
      });

      const selectedName = response.content.trim();
      const agent = this.agents.find(a => a.name.toLowerCase() === selectedName.toLowerCase());
      return agent || null;
    } catch (e) {
      console.error("Routing failed, falling back to pass-through.", e);
      return null;
    }
  }
}

module.exports = new Dispatcher();
