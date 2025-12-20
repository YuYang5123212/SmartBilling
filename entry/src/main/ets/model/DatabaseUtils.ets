import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

export interface RecordItem {
  id: number;
  type: 'income' | 'expense';
  amount: number;
  category: string;
  desc: string;
  date: number;
}

// 新增：聊天记录结构
export interface ChatMessage {
  id: number;
  role: 'user' | 'ai';
  content: string;
  timestamp: number;
}

class DatabaseUtils {
  private pref: preferences.Preferences | null = null;

  async init(context: common.UIAbilityContext) {
    try {
      this.pref = await preferences.getPreferences(context, 'SmartBillingStore');

      // 加载记账记录
      const records = await this.getAllRecords();
      AppStorage.setOrCreate('records', records);

      // 加载聊天历史
      const chatHistory = await this.getChatHistory();
      AppStorage.setOrCreate('chatHistory', chatHistory);

    } catch (err) {
      console.error('Init Error:', JSON.stringify(err));
    }
  }

  // --- 记账记录相关 (保持原样) ---
  async getAllRecords(): Promise<RecordItem[]> {
    if (!this.pref) return [];
    try {
      const jsonStr = await this.pref.get('records', '[]') as string;
      return JSON.parse(jsonStr) as RecordItem[];
    } catch (err) { return []; }
  }

  async addRecord(record: RecordItem) {
    if (!this.pref) return;
    try {
      const records = await this.getAllRecords();
      records.unshift(record);
      await this.saveRecords(records);
    } catch (err) {}
  }

  async deleteRecord(id: number) {
    if (!this.pref) return;
    try {
      let records = await this.getAllRecords();
      records = records.filter(item => item.id !== id);
      await this.saveRecords(records);
    } catch (err) {}
  }

  private async saveRecords(records: RecordItem[]) {
    if (!this.pref) return;
    await this.pref.put('records', JSON.stringify(records));
    await this.pref.flush();
    AppStorage.setOrCreate('records', records);
  }

  // --- 新增：聊天记录相关 ---
  async getChatHistory(): Promise<ChatMessage[]> {
    if (!this.pref) return [];
    try {
      const jsonStr = await this.pref.get('chat_history', '[]') as string;
      return JSON.parse(jsonStr) as ChatMessage[];
    } catch (err) { return []; }
  }

  async addChatMessage(msg: ChatMessage) {
    if (!this.pref) return;
    try {
      const history = await this.getChatHistory();
      history.push(msg); // 聊天记录是追加模式
      await this.pref.put('chat_history', JSON.stringify(history));
      await this.pref.flush();
      AppStorage.setOrCreate('chatHistory', history);
    } catch (err) {
      console.error('Save Chat Error:', JSON.stringify(err));
    }
  }

  // 清空聊天记录
  async clearChatHistory() {
    if (!this.pref) return;
    try { // 添加 try-catch 修复报错
      await this.pref.put('chat_history', '[]');
      await this.pref.flush();
      AppStorage.setOrCreate('chatHistory', []);
    } catch (err) {
      console.error('Clear History Error:', JSON.stringify(err));
    }
  }

  // --- 新增：更新单条聊天记录 (用于重试或修正内容) ---
  async updateChatMessage(msg: ChatMessage) {
    if (!this.pref) return;
    try {
      let history = await this.getChatHistory();
      // 找到对应 ID 的消息并替换
      const index = history.findIndex(item => item.id === msg.id);
      if (index !== -1) {
        history[index] = msg;
        await this.pref.put('chat_history', JSON.stringify(history));
        await this.pref.flush();
        AppStorage.setOrCreate('chatHistory', history);
      }
    } catch (err) {
      console.error('Update Chat Error:', JSON.stringify(err));
    }
  }
}

export const dbUtils = new DatabaseUtils();