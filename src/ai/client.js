import { GoogleGenerativeAI } from '@google/generative-ai';

const API_KEY = 'AIzaSyAHsvaDXMHvQr4_4pbPYI3LUQLqnHQnzd8';

let genAI = null;
let model = null;

function getModel() {
  if (!model) {
    genAI = new GoogleGenerativeAI(API_KEY);
    model = genAI.getGenerativeModel({ model: 'gemini-2.5-flash' });
  }
  return model;
}

export async function parseSmartAdd(input) {
  const m = getModel();

  const prompt = `You are a task parser. Parse the following natural language input into a structured task.
Return ONLY a JSON object with these fields:
- title (string): the task title
- notes (string or null): any additional notes
- dueDate (string or null): ISO 8601 date string if a date/time is mentioned, relative to today ${new Date().toISOString().split('T')[0]}
- priority (string): "low", "medium", or "high"

Current date/time: ${new Date().toISOString()}

Examples:
Input: "Call dentist tomorrow at 3pm - high priority"
Output: {"title": "Call dentist", "notes": null, "dueDate": "${getTomorrow()}T15:00:00", "priority": "high"}

Input: "Buy groceries"
Output: {"title": "Buy groceries", "notes": null, "dueDate": null, "priority": "medium"}

Now parse this input:
"${input}"

Return ONLY the JSON object, no other text.`;

  try {
    const result = await m.generateContent(prompt);
    const text = result.response.text().trim();
    // Extract JSON from response
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    if (jsonMatch) {
      return JSON.parse(jsonMatch[0]);
    }
    throw new Error('No JSON found in response');
  } catch (error) {
    console.error('Smart Add parse error:', error);
    return {
      title: input,
      notes: null,
      dueDate: null,
      priority: 'medium',
    };
  }
}

export async function breakdownTask(taskTitle, taskNotes) {
  const m = getModel();

  const prompt = `You are a task breakdown assistant. Break the following task into 3-6 smaller, actionable subtasks.

Task: "${taskTitle}"
${taskNotes ? `Notes: "${taskNotes}"` : ''}

Return ONLY a JSON array of strings, where each string is a subtask title.
Example: ["Research options", "Compare prices", "Make decision", "Place order"]

Return ONLY the JSON array, no other text.`;

  try {
    const result = await m.generateContent(prompt);
    const text = result.response.text().trim();
    const jsonMatch = text.match(/\[[\s\S]*\]/);
    if (jsonMatch) {
      return JSON.parse(jsonMatch[0]);
    }
    throw new Error('No JSON array found');
  } catch (error) {
    console.error('Breakdown error:', error);
    return null;
  }
}

export async function getDailySummary(tasks) {
  const m = getModel();

  const today = new Date().toISOString().split('T')[0];
  const dueTodayTasks = tasks.filter(t => !t.completed && t.dueDate && t.dueDate.startsWith(today));
  const overdueTasks = tasks.filter(t => !t.completed && t.dueDate && t.dueDate < today);
  const activeTasks = tasks.filter(t => !t.completed);

  if (activeTasks.length === 0) {
    return { message: "All caught up! 🌿 Nothing on your plate today.", suggestion: null };
  }

  const prompt = `You are a friendly, brief task assistant. Generate a daily summary.

Active tasks: ${activeTasks.length}
Due today: ${dueTodayTasks.length} (${dueTodayTasks.map(t => t.title).join(', ') || 'none'})
Overdue: ${overdueTasks.length} (${overdueTasks.map(t => t.title).join(', ') || 'none'})
High priority: ${activeTasks.filter(t => t.priority === 'high').map(t => t.title).join(', ') || 'none'}

Return a JSON object with:
- message (string): A brief, warm, 1-2 sentence summary
- suggestion (string or null): The single most important task to focus on (just the task name)

Be friendly and encouraging. Use an emoji. Keep it very short.
Return ONLY the JSON object.`;

  try {
    const result = await m.generateContent(prompt);
    const text = result.response.text().trim();
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    if (jsonMatch) {
      return JSON.parse(jsonMatch[0]);
    }
    return { message: `You have ${activeTasks.length} tasks. ${dueTodayTasks.length} due today.`, suggestion: dueTodayTasks[0]?.title || activeTasks[0]?.title };
  } catch (error) {
    return { message: `You have ${activeTasks.length} tasks. ${dueTodayTasks.length} due today.`, suggestion: dueTodayTasks[0]?.title || activeTasks[0]?.title };
  }
}

function getTomorrow() {
  const d = new Date();
  d.setDate(d.getDate() + 1);
  return d.toISOString().split('T')[0];
}
