class Agent {
  constructor(name, model, contextWindow, instructions) {
    this.name = name;
    this.model = model;
    this.contextWindow = contextWindow;
    this.instructions = instructions;
  }

  async execute(userRequest) {
    try {
      // Leverage Pi's internal agent orchestration.
      // This enables the platform's native multi-turn loop,
      // tool-calling, and state management.
      const response = await pi.runAgent({
        name: this.name,
        model: this.model,
        systemPrompt: this.instructions,
        userPrompt: userRequest,
        contextWindow: this.contextWindow
      });

      return response.content;
    } catch (error) {
      console.error(`Error executing agent ${this.name}:`, error);
      throw error;
    }
  }
}

module.exports = { Agent };
