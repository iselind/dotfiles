const { createAgentSession } = require("@earendil-works/pi-coding-agent");

class Agent {
  constructor(name, model, contextWindow, instructions) {
    this.name = name;
    this.model = model;
    this.contextWindow = contextWindow;
    this.instructions = instructions;
  }

  async execute(userRequest) {
    try {
      // We use the SDK to create a new session for this specific agent execution.
      // This provides the multi-turn loop and tool-calling for free.
      const { session } = await createAgentSession({
        model: this.model,
        systemPrompt: this.instructions,
        contextWindow: this.contextWindow
      });

      // The prompt is sent to the new session.
      const result = await session.prompt(userRequest);
      
      // Dispose of the session to clean up resources.
      await session.dispose();
      
      return result;
    } catch (error) {
      console.error(`Error executing agent ${this.name}:`, error);
      throw error;
    }
  }
}

module.exports = { Agent };
