import { http } from '@kit.NetworkKit';

export interface ChatMessage {
  isUser: boolean;
  content: string;
  time: number;
}

export class AiService {
  // 模拟 AI 回复（兜底方案，防止演示时网络不好或 Key 过期）
  static async getMockReply(question: string): Promise<string> {
    return new Promise((resolve) => {
      setTimeout(() => {
        let reply = '';
        if (question.includes('吃') || question.includes('饭')) {
          reply = '民以食为天，但也要注意恩格尔系数哦！建议查看本月餐饮支出。';
        } else if (question.includes('省钱') || question.includes('建议')) {
          reply = '理财的第一步是记账。建议您坚持记录每一笔开销，并减少不必要的奶茶和外卖消费。';
        } else if (question.includes('你好')) {
          reply = '你好！我是你的智能记账助手，有什么可以帮你的吗？';
        } else {
          reply = '我听到了您的想法。根据您的账单数据，保持收支平衡是实现财务自由的关键。';
        }
        resolve(reply);
      }, 1000); // 模拟网络延迟
    });
  }

  // 真实 API 调用 (可选，若有 Key 可开启)
  // 这是一个通用的 HTTP 请求模板
  static async callRealAiApi(question: string): Promise<string> {
    // 示例：调用某大模型 API
    // 实际开发中请替换 url 和 apiKey
    /*
    let httpRequest = http.createHttp();
    let response = await httpRequest.request("https://api.example.com/v1/chat", {
      method: http.RequestMethod.POST,
      header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer YOUR_KEY' },
      extraData: { prompt: question }
    });
    // 解析返回结果...
    */
    return this.getMockReply(question); // 暂时返回模拟数据
  }
}