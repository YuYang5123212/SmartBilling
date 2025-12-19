import { http } from '@kit.NetworkKit';
import { SECRET_CONFIG } from './Secret';

// 1. 定义豆包 API 返回的数据结构
interface DoubaoResponse {
  choices: DoubaoChoice[];
}

interface DoubaoChoice {
  message: DoubaoMessage;
}

interface DoubaoMessage {
  content: string;
}

const API_URL = 'https://ark.cn-beijing.volces.com/api/v3/chat/completions';

export class AiService {
  static async chatToAI(userMessage: string): Promise<string> {
    const req = http.createHttp();

    // ... (中间配置 Key 的代码保持不变) ...
    const apiKey = SECRET_CONFIG.apiKey;
    const modelId = SECRET_CONFIG.modelId;

    if (!apiKey) return "配置错误";

    try {
      const response = await req.request(API_URL, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${apiKey}`
        },
        extraData: {
          "model": modelId,
          "messages": [
            { "role": "system", "content": "你是一个专业的记账理财助手..." },
            { "role": "user", "content": userMessage }
          ],
          "stream": false
        },
        readTimeout: 60000,
        connectTimeout: 60000
      });

      if (response.responseCode === 200) {
        // 2. 修复报错：显式指定类型，避免 any
        // ArkTS 中 JSON.parse 需要断言为具体类型
        const result = JSON.parse(response.result as string) as DoubaoResponse;

        // 安全访问属性（使用可选链 ?.）
        if (result.choices && result.choices.length > 0) {
          return result.choices[0].message.content;
        }
        return "AI 没有返回有效内容。";
      } else {
        return `请求失败，状态码: ${response.responseCode}`;
      }
    } catch (error) {
      // 3. 错误日志必须转为字符串，不能直接传 error 对象
      console.error('AI Request Error:', JSON.stringify(error));
      return "网络连接异常，请检查网络设置。";
    } finally {
      req.destroy();
    }
  }
}