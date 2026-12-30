class Agent {
  constructor(name, model) {
    this.name = name;
    this.model = model;
  }

  async execute(task) {
    throw new Error('Method "execute()" must be implemented.');
  }
}

module.exports = { Agent };
