import { RecordItem, ChatMessage, dbUtils } from '../model/DatabaseUtils';
import { AiService } from '../model/AiService';

@Component
export struct AnalysisPage {
  @Consume('pageStack') pageStack: NavPathStack;
  @StorageLink('chatHistory') messages: ChatMessage[] = [];
  @StorageLink('records') records: RecordItem[] = [];

  @State inputText: string = '';
  @State isTyping: boolean = false;
  private scroller: Scroller = new Scroller();

  // --- 发送消息逻辑 ---
  async sendMessage(text: string, isSystemAnalysis: boolean = false) {
    if (!text.trim() || this.isTyping) return;

    // 1. 保存用户消息
    const userMsg: ChatMessage = {
      id: Date.now(),
      role: 'user',
      content: text,
      timestamp: Date.now()
    };
    await dbUtils.addChatMessage(userMsg);

    this.inputText = '';
    this.isTyping = true;
    this.scrollToBottom();

    // 2. 创建 "分析中..." 占位消息
    const aiMsgId = Date.now() + 1;
    const loadingMsg: ChatMessage = {
      id: aiMsgId,
      role: 'ai',
      content: "Analyzing...",
      timestamp: Date.now()
    };
    await dbUtils.addChatMessage(loadingMsg);
    this.scrollToBottom();

    // 3. 准备 Prompt
    const recentRecords = this.records.slice(0, 10).map(r =>
    `${r.category}${r.desc ? '(' + r.desc + ')' : ''}:${r.amount}元`
    ).join('; ');

    const totalExp = this.records.filter(r => r.type === 'expense').reduce((a, b) => a + b.amount, 0);
    const totalInc = this.records.filter(r => r.type === 'income').reduce((a, b) => a + b.amount, 0);

    let fullPrompt = "";
    if (isSystemAnalysis) {
      fullPrompt = `请根据以下数据分析我的财务状况：总收入${totalInc}元，总支出${totalExp}元。近期消费明细(含备注)：${recentRecords}。请给出理财建议。`;
    } else {
      fullPrompt = `(用户当前财务背景：总收入${totalInc}，总支出${totalExp}，近期明细(含备注)：${recentRecords})。用户提问：${text}`;
    }

    // 4. 请求 AI
    this.requestAiAndUpdate(aiMsgId, fullPrompt);
  }

  async requestAiAndUpdate(msgId: number, prompt: string) {
    try {
      const aiResponse = await AiService.chatToAI(prompt);

      const updatedMsg: ChatMessage = {
        id: msgId,
        role: 'ai',
        content: aiResponse,
        // 关键点：更新时间戳，配合 ForEach 的 key 变化触发 UI 刷新
        timestamp: Date.now()
      };
      await dbUtils.updateChatMessage(updatedMsg);
    } catch (error) {
      const errorMsg: ChatMessage = {
        id: msgId,
        role: 'ai',
        content: "网络连接异常，请稍后再试。",
        timestamp: Date.now()
      };
      await dbUtils.updateChatMessage(errorMsg);
    } finally {
      this.isTyping = false;
      this.scrollToBottom();
    }
  }

  scrollToBottom() {
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 100);
  }

  build() {
    NavDestination() {
      Column() {
        // --- 标题栏 ---
        Row() {
          Button({ type: ButtonType.Circle }) {
            Text('<').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#333')
          }
          .backgroundColor(Color.Transparent)
          .width(40).height(40)
          .onClick(() => this.pageStack.pop())

          Column(){
            Text('智账助手')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .textAlign(TextAlign.Center)

            Text('Smart Billing')
              .fontSize(16)
              .fontColor(Color.Gray)
              .fontWeight(FontWeight.Bold)
              .textAlign(TextAlign.Center)
          }
          .layoutWeight(1)
          .margin({ right: 40 })
        }
        .width('100%')
        .padding(10)
        .backgroundColor(Color.White)
        .shadow({ radius: 2, color: '#05000000', offsetY: 1 })

        // --- 聊天列表 ---
        List({ scroller: this.scroller, space: 16 }) {
          ListItem().height(10)

          ForEach(this.messages, (msg: ChatMessage) => {
            ListItem() {
              Row() {
                if (msg.role === 'user') {
                  Blank()
                  Text(msg.content)
                    .backgroundColor('#4A90E2')
                    .fontColor(Color.White)
                    .padding(12)
                    .borderRadius({ topLeft: 16, topRight: 4, bottomLeft: 16, bottomRight: 16 })
                    .fontSize(16)
                    .constraintSize({ maxWidth: '80%' })
                } else {
                  Row({ space: 8 }) {
                    Image($r('app.media.SB'))
                      .width(36).height(36).borderRadius(18)
                      .objectFit(ImageFit.Cover)
                      .alignSelf(ItemAlign.Start)

                    Column() {
                      if (msg.content === 'Analyzing...') {
                        Text('分析中...')
                          .fontSize(14)
                          .fontColor('#999')
                          .padding(12)
                      } else {
                        // 正常显示 Markdown
                        MarkdownText({ content: msg.content })
                      }
                    }
                    .backgroundColor(Color.White)
                    .padding(12)
                    .borderRadius({ topLeft: 4, topRight: 16, bottomLeft: 16, bottomRight: 16 })
                    .constraintSize({ maxWidth: '80%' })
                    .shadow({ radius: 2, color: '#10000000', offsetY: 1 })
                  }
                  .alignItems(VerticalAlign.Top)
                }
              }
              .width('100%')
              .padding({ left: 16, right: 16 })
            }
          }, (item: ChatMessage) => {
            // 【关键修复】: 键值加入时间戳
            // 这样当时间戳变化（从占位变成回复）时，UI 会强制重绘
            return item.id.toString() + '_' + item.timestamp;
          })
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor('#F5F5F5')

        // --- 底部输入栏 ---
        Row({ space: 8 }) {
          Button({ type: ButtonType.Circle }) {
            Text('✨').fontSize(20)
          }
          .width(40).height(40)
          .backgroundColor('#FFF')
          .shadow({ radius: 2, color: '#20000000' })
          .onClick(() => this.sendMessage("帮我深度分析一下当前的财务状况", true))

          TextInput({ text: this.inputText, placeholder: '问点什么...' })
            .layoutWeight(1)
            .backgroundColor(Color.White)
            .height(40)
            .borderRadius(20)
            .padding({ left: 16 })
            .onChange((val) => this.inputText = val)
            .onSubmit(() => this.sendMessage(this.inputText))

          Button(this.isTyping ? '...' : '发送')
            .width(60)
            .height(40)
            .borderRadius(20)
            .backgroundColor(this.isTyping ? '#ccc' : '#4A90E2')
            .enabled(!this.isTyping)
            .onClick(() => this.sendMessage(this.inputText))
        }
        .padding(12)
        .backgroundColor('#F0F0F0')
      }
      .height('100%')
    }
    .hideTitleBar(true)
    .onShown(() => this.scrollToBottom())
  }
}

// --- Markdown 渲染组件 (修复标题带**的问题) ---
@Component
struct MarkdownText {
  @Prop content: string;

  // 辅助方法：去除标题中的 ** 符号
  cleanTitle(text: string): string {
    return text.replace(/\*\*/g, '').trim();
  }

  build() {
    Column({ space: 6 }) {
      ForEach(this.content.split('\n'), (line: string) => {
        if (line.trim().length > 0) {
          // 匹配不同级别的标题，并使用 cleanTitle 清理多余符号
          if (line.trim().startsWith('#### ')) {
            Text(this.cleanTitle(line.replace('#### ', '')))
              .fontSize(16).fontWeight(FontWeight.Bold).fontColor('#444').margin({ top: 4, bottom: 2 })
          }
          else if (line.trim().startsWith('### ')) {
            Text(this.cleanTitle(line.replace('### ', '')))
              .fontSize(17).fontWeight(FontWeight.Bold).fontColor('#333').margin({ top: 5, bottom: 2 })
          }
          else if (line.trim().startsWith('## ')) {
            Text(this.cleanTitle(line.replace('## ', '')))
              .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#222').margin({ top: 8, bottom: 4 })
          }
          else if (line.trim().startsWith('# ')) {
            Text(this.cleanTitle(line.replace('# ', '')))
              .fontSize(24).fontWeight(FontWeight.Bold).fontColor('#000').margin({ top: 10, bottom: 5 })
          }
          else if (line.trim().startsWith('- ')) {
            Row() {
              Text('•').margin({ right: 6 }).fontColor('#666')
              this.RichLine(line.replace('- ', '').trim())
            }.alignItems(VerticalAlign.Top)
          }
          else {
            this.RichLine(line)
          }
        }
      })
    }.alignItems(HorizontalAlign.Start)
  }

  @Builder RichLine(text: string) {
    Text() {
      ForEach(text.split('**'), (part: string, index: number) => {
        Span(part)
          .fontWeight(index % 2 === 1 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor('#333')
          .fontSize(15)
      })
    }
    .lineHeight(24)
  }
}