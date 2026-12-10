# ProjectTaskAI

A Business Central AL extension that asks an AI model to suggest a priority and a one-line summary for a Project Task. This is the code for **Part 8** of my series *AL Development in Business Central* on Medium.

## What it does
- Adds AI fields to the Project Task from Part 4: AI Suggested Priority, AI Summary, AI Suggested At and AI Model Used
- Adds a **Suggest Priority** action that calls an OpenAI-compatible chat endpoint
- Stores the API key in Isolated Storage, encrypted when the server has an encryption key. The key is never kept in the source code
- Works with Groq (`openai/gpt-oss-20b`) or a local Ollama model (`qwen3.5:4b`)

## Requirements
- Business Central 28 container (see Parts 1 to 3)
- The TaskProject extension from Part 4
- A free Groq API key, or Ollama running locally

## Setup
1. Clone the repo, and set `launch.json` to point to your container
2. Download symbols and publish the extension
3. Open **Project Task AI Setup**, then enter the Base URL, Model and API Key
4. Open a Project Task and choose **Suggest Priority**

## Article
Read the full walkthrough on Medium: https://medium.com/@albertassaad