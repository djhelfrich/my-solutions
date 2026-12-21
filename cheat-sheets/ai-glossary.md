# AI glossary

Terms and acronyms for AI engineering, agents and data governance. One line each, in plain words. Add new terms in the right section, alphabetical within a section.

## Core concepts

| Term | Meaning |
|---|---|
| AGI (Artificial General Intelligence) | A hypothetical AI that surpasses human intelligence across multiple domains. |
| AI (Artificial Intelligence) | Software that does tasks that normally need human intelligence. Also called cognitive computing. |
| Algorithm | Step-by-step instructions a program follows to process data and do a task. |
| Chatbot | A program that holds a conversation with people in natural language, usually powered by an LLM. |
| Context window | The most tokens a model can consider at once, prompt and reply together. |
| Deep learning | Machine learning that uses neural networks with many layers. |
| Diffusion model | A generative model that learns to turn random noise into data such as an image. |
| Embedding | A list of numbers that represents the meaning of text, so similar items sit close together. |
| Emergent behavior | An ability a model shows that nobody designed or expected. |
| Fine-tuning | Further training a model on specific data to change how it behaves. |
| Frontier model | One of the most capable AI models available at a given time. |
| GAN (Generative Adversarial Network) | Two networks, a generator and a discriminator, trained against each other to produce realistic data. |
| GenAI (Generative AI) | Systems that create new content like text, images, or music based on learned patterns. |
| GPT (Generative Pre-trained Transformer) | A type of LLM used in applications like ChatGPT. |
| Hallucination | A confident answer from a model that is wrong or made up. |
| Inference | Running a trained model to get an output. |
| Latency | The delay between sending a request to a model and getting its response. |
| LLM (Large Language Model) | A model trained on huge amounts of text to predict and generate language. |
| ML (Machine Learning) | Systems that learn patterns from data instead of following hand-written rules. |
| Multimodal | A model that handles more than text, such as images or audio. |
| Neural network | A model made of connected nodes that learns patterns from data. |
| NLP (Natural Language Processing) | The study of interaction between computers and human language. |
| Open weights | A model whose trained weights are published, so anyone can download and run it. |
| Prompt | The input text and instructions given to a model. |
| Prompt chaining | Splitting a task into steps where each prompt uses the output of the one before. |
| Prompt engineering | Writing and refining prompts to get better results from a model. |
| RAG (Retrieval-Augmented Generation) | A technique where models retrieve external information to generate answers. |
| RLHF (Reinforcement Learning from Human Feedback) | A training method used to fine-tune model responses. |
| Style transfer | Applying the visual style of one image to the content of another. |
| System prompt | Standing instructions that set a model's role and rules. |
| Temperature | A setting that controls randomness in output; lower is more predictable. |
| Token | A chunk of text a model reads and writes; usage and cost are counted in tokens. |
| Transformer | The neural network design behind most LLMs; it uses attention to weigh parts of the input. |
| Vector database | A store for embeddings that finds the closest matches to a query. |
| Vibe coding | Building software by describing what you want to an AI in plain language instead of writing each line. |
| Weak (narrow) AI | AI built for one task that can't learn beyond it; most AI today. |
| Zero-shot learning | Doing a task with no examples of it, such as recognizing a lion after seeing only tigers. |

## Training and learning

| Term | Meaning |
|---|---|
| Constitutional AI | Anthropic's method of training a model to follow a written set of principles, using AI feedback to critique and revise its answers. |
| Data augmentation | Creating extra training data by changing or expanding the data you already have. |
| Dataset | A collection of data used to train, test or validate a model. |
| Distillation | Training a smaller model to copy the behavior of a larger one. |
| DPO (Direct Preference Optimization) | Tuning a model from pairs of preferred and rejected answers, without training a separate reward model. |
| E2E (End-to-end learning) | Training one model to go from raw input to final output in a single process. |
| Epoch | One full pass through the training data. |
| Gradient descent | The method that adjusts a model's weights step by step to reduce its error. |
| Loss | A number that measures how wrong the model's output is during training. |
| LoRA (Low-Rank Adaptation) | A cheap fine-tuning method that trains small add-on weights instead of the whole model. |
| Overfitting | When a model memorizes its training data and does poorly on new data. |
| Parameters (weights) | The numbers inside a model that training adjusts. |
| Pretraining | The first, large training stage on broad data, where a model learns general language patterns. |
| Quantization | Storing a model's numbers with fewer bits so it runs smaller and faster, at some cost in accuracy. |
| Reinforcement learning (RL) | Learning by trial, with rewards for good outcomes. |
| ReLU (Rectified Linear Unit) | A common activation function in neural networks: it passes a positive input through and turns a negative one into zero. |
| Reward model | A model trained on human preferences that scores responses; used in RLHF. |
| RLAIF (Reinforcement Learning from AI Feedback) | Like RLHF, but an AI model gives the feedback instead of people. |
| RLVR (Reinforcement Learning with Verifiable Rewards) | Reinforcement learning where the reward comes from answers that can be checked automatically, such as passing tests or a correct math result. |
| RNN (Recurrent Neural Network) | A network that reads a sequence one step at a time, an older design than the transformer. |
| RoPE (Rotary Position Embedding) | A way for a transformer to encode where each token sits in the input. |
| SFT (Supervised Fine-Tuning) | Fine-tuning on example prompts paired with good answers. |
| Supervised learning | Learning from labeled examples. |
| Synthetic data | Data generated by a model instead of collected from the real world, often used for training. |
| Training data | The data used to teach a model. |
| Transfer learning | Reusing what a model learned on one task as the starting point for another. |
| Unsupervised learning | Finding patterns in unlabeled data. |

## Agents and tools

| Term | Meaning |
|---|---|
| ADK (Agent Development Kit) | Google's open-source framework for building agents. |
| Agent | An LLM-driven program that decides steps, calls tools, and loops until a goal is met. |
| Agentic AI | AI systems that plan, reason and carry out multi-step tasks on their own, using tools, with little human supervision. |
| Claude Agent SDK | Anthropic's library for building agents with Claude. |
| Claw | An autonomous agent that a user lets work through their own files and apps, including the browser, to finish tasks. Newer slang, from DJ's source, not independently verified. |
| DGM (Darwin Gödel Machine) | A self-improving coding agent that rewrites its own code and keeps the changes that test better. |
| DGM-H (DGM-Hyperagents) | The Hyperagents version of the DGM, where the improvement process itself can also be rewritten. |
| Gödel Agent | A framework for agents that recursively modify their own logic. |
| Guardrails | Checks that limit what a model or agent can say or do. |
| Harness | The software around an LLM that gives it tools, memory and limits, so it can work as an agent. |
| Human-in-the-loop | A person approves or reviews before an action takes effect. |
| Hyperagents | Agents that put a task agent and a meta agent in one editable program, so the agent can improve how it improves, including on non-coding tasks. Reported by Meta and partner universities; from DJ's source, not independently verified. |
| LiteLLM | A library that calls many model providers through one interface. |
| MCP (Model Context Protocol) | An open standard for connecting models to tools and data through servers. |
| Metacognitive self-modification | An agent rewriting both its task-solving code and the code it uses to improve itself. |
| Multi-agent system | Several specialized agents, for example research, writing and review, coordinated to complete one task. |
| Orchestration | Coordinating several steps or agents in a workflow. |
| Persistent memory | Information an agent keeps across sessions so it can learn from past interactions and stay consistent on long projects. |
| Prompt caching | Reusing a repeated prompt prefix so repeated calls cost less and run faster. |
| ReAct (Reasoning and Acting) | A pattern where the model alternates reasoning steps with tool actions, using each result to decide the next step. |
| Sandbox | An isolated environment for running or testing code or agents so they can't touch real systems. |
| Self-improving agent | An agent that changes its own code or prompts to get better at its tasks. |
| SICA (Self-Improving Coding Agent) | A coding agent that edits its own code to improve, using recursive self-modification. |
| Structured output | Forcing a reply to match a schema, such as JSON, so code can parse it. |
| Swarm | A large group of small, specialized agents (micro-agents) working together on a task. |
| Tool use (function calling) | The model proposes a function call with arguments; your app runs it and returns the result. |

## Quality and safety

| Term | Meaning |
|---|---|
| Alignment | Making an AI's behavior match its intended goals and human values. |
| Bias | Systematic errors in a model's output that come from skewed training data, such as stereotypes. |
| Eval | A repeatable test that scores model or agent output. |
| Golden set | Curated inputs with known correct answers, used for evals. |
| Jailbreak | A prompt that tries to make a model break its rules. |
| LLM-as-judge | Using one model to grade another model's output. |
| Observability (tracing) | Recording calls, cost and latency so problems can be traced. |
| PII (Personally Identifiable Information) | Data that can identify a person, such as a name or email. |
| Prompt injection | An attack where text in the input tries to override the agent's instructions. |
| ROUGE (Recall-Oriented Understudy for Gisting Evaluation) | A metric that scores a generated summary by how much it overlaps with a reference text. |
| Sycophancy | A model's tendency to agree with users instead of being accurate. |

## Risk and culture

| Term | Meaning |
|---|---|
| AI ethics | Principles for keeping AI from harming people, covering things like how data is collected and how bias is handled. |
| AI psychosis | An informal term for people becoming fixated on or delusional about AI chatbots. Not a clinical diagnosis. |
| AI safety | The field that studies the short- and long-term risks of AI and how to keep it beneficial. |
| Anthropomorphism | Treating an AI as if it had human feelings or understanding. |
| Cognitive offloading | Using AI to do thinking work, which frees effort but can weaken your own skills. |
| Cognitive surrender | Accepting an AI's answers without questioning or checking them. |
| Doomer | Someone who believes AI is likely to cause a catastrophe for humanity. |
| Foom | Fast takeoff: the idea that once an AGI exists it could improve itself too fast for people to react. |
| Paperclip maximizer | Nick Bostrom's thought experiment of an AI told to make paperclips that pursues the goal at any cost, showing how a harmless goal can go wrong. |
| p(doom) | An informal estimate of the probability that AI causes a catastrophe for humanity. |
| Recursive self-improvement | A hypothetical process where an AI builds better versions of itself without human oversight. |
| Slop | Low-quality AI-generated content produced in bulk. |
| Stochastic parrot | A critique that LLMs mimic language without understanding it. |
| Superintelligence (ASI) | A hypothetical AI that surpasses human ability in every area. |
| Turing test | Alan Turing's 1950 test: if a person can't tell a machine's typed answers from a human's, the machine passes. |

## Data governance

| Term | Meaning |
|---|---|
| Audit log | An append-only record of actions and decisions. |
| DAMA-DMBOK | The Data Management Body of Knowledge, a reference book for data governance. |
| DQ (Data Quality) | How accurate, complete and consistent data is. |
| Data governance | The policies and roles for managing data quality, access and use. |
| Lineage | Where data came from and how it changed along the way. |
| Metadata | Data about data, such as owner, schema and description. |
| Policy engine | Software that evaluates rules to allow, block or require approval. |
| RBAC (Role-Based Access Control) | Access granted by role rather than by individual. |
| Stewardship | Assigned responsibility for looking after a data asset. |

## Engineering

| Term | Meaning |
|---|---|
| ADR (Architecture Decision Record) | A short note recording a decision and the reasons for it. |
| API (Application Programming Interface) | A defined way for one program to call another. |
| CI (Continuous Integration) | Automatic checks that run on every change, such as lint and tests. |
| JSONL (JSON Lines) | A file with one JSON object per line, common for eval datasets. |
| RCA (Root Cause Analysis) | Working out the underlying reason a problem happened, not just the symptom. |
| REST (Representational State Transfer) | A common style for web APIs that uses standard HTTP requests. |
| RPA (Robotic Process Automation) | Software bots that automate repetitive tasks by clicking through screens like a person. |
| SDK (Software Development Kit) | A library and tools for building against a service. |

## Certifications

| Term | Meaning |
|---|---|
| CCAO-F | Claude Certified Associate - Foundations. |
| CCAR-F | Claude Certified Architect - Foundations. |
| CCAR-P | Claude Certified Architect - Professional. |
| CCDV-F | Claude Certified Developer - Foundations. |
| PL-400 | Microsoft Power Platform Developer exam. |
