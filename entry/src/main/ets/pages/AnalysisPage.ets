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

  // 核心逻辑：带上下文的发送
  async sendMessage(text: string, isSystemAnalysis: boolean = false) {
    if (!text.trim() || this.isTyping) return;

    // 1. 准备用户显示的消息
    const userMsg: ChatMessage = {
      id: Date.now(),
      role: 'user',
      content: text,
      timestamp: Date.now()
    };
    await dbUtils.addChatMessage(userMsg);
    this.inputText = '';
    this.scrollToBottom();

    // 2. 准备发给 AI 的“暗语” (注入上下文)
    this.isTyping = true;

    // 计算当前财务数据
    const totalExp = this.records.filter(r => r.type === 'expense').reduce((a, b) => a + b.amount, 0);
    const totalInc = this.records.filter(r => r.type === 'income').reduce((a, b) => a + b.amount, 0);
    const recentRecords = this.records.slice(0, 5).map(r => `${r.category}:${r.amount}元`).join('; ');

    // 构造 Prompt
    let fullPrompt = "";
    if (isSystemAnalysis) {
      // 如果是点击了分析按钮，直接构造完整指令
      fullPrompt = `请根据以下数据分析我的财务状况：总收入${totalInc}元，总支出${totalExp}元。近期消费：${recentRecords}。请给出简短、幽默的理财建议。使用Markdown格式。`;
    } else {
      // 如果是普通对话，把数据作为背景信息附带在最后
      fullPrompt = `(当前用户数据背景：总收入${totalInc}，总支出${totalExp}，近期：${recentRecords})。用户提问：${text}`;
    }

    // 3. 请求 AI
    // 注意：这里我们发给 AI 的是 fullPrompt，但用户界面上只显示 text
    // 如果是系统分析指令，用户界面上我们可能想显示“帮我分析一下”或者直接显示 AI 回复
    // 为了简单，我们只在界面显示“请求财务分析...”

    const aiResponse = await AiService.chatToAI(fullPrompt);

    // 4. 保存 AI 回复
    const aiMsg: ChatMessage = {
      id: Date.now() + 1,
      role: 'ai',
      content: aiResponse,
      timestamp: Date.now()
    };
    await dbUtils.addChatMessage(aiMsg);
    this.isTyping = false;
    this.scrollToBottom();
  }

  scrollToBottom() {
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 100);
  }

  build() {
    NavDestination() {
      Column() {
        // --- 1. 自定义标题栏 (带返回) ---
        Row() {
          // 返回按钮
          Button({ type: ButtonType.Circle }) {
            Image($r('sys.media.ohos_ic_public_arrow_left')) // 系统返回图标
              .width(24).height(24)
          }
          .backgroundColor(Color.Transparent)
          .width(40).height(40)
          .onClick(() => {
            this.pageStack.pop();
          })

          Column(){
            Text('智账助手')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .textAlign(TextAlign.Center)

            Text('Smart Billing')
              .fontSize(20)
              .fontColor(Color.Gray)
              .fontWeight(FontWeight.Bold)
              .textAlign(TextAlign.Center)
          }
          .layoutWeight(1)
          .margin({ right: 40 }) // 平衡左边按钮的宽度，让标题居中
        }
        .width('100%')
        .padding({ top: 10, bottom: 10, left: 10, right: 10 })
        .backgroundColor(Color.White)
        .shadow({ radius: 2, color: '#05000000', offsetY: 1 })

        // --- 2. 聊天列表 ---
        List({ scroller: this.scroller, space: 16 }) {
          // 顶部占位，防止遮挡
          ListItem().height(10)

          ForEach(this.messages, (msg: ChatMessage) => {
            ListItem() {
              Row() {
                if (msg.role === 'user') {
                  Blank()
                  Text(msg.content)
                    .backgroundColor('#4A90E2') // 用户气泡蓝
                    .fontColor(Color.White)
                    .padding(12)
                    .borderRadius({ topLeft: 16, topRight: 4, bottomLeft: 16, bottomRight: 16 })
                    .fontSize(16)
                    .constraintSize({ maxWidth: '80%' })
                } else {
                  // AI 回复
                  Row({ space: 8 }) {
                    Image($r('app.media.SB'))
                      .width(36).height(36).borderRadius(18)
                      .objectFit(ImageFit.Cover)
                      .alignSelf(ItemAlign.Start)

                    Column() {
                      // 使用自定义 Markdown 渲染器
                      MarkdownText({ content: msg.content })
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
          }, (item: ChatMessage) => item.id.toString())
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor('#F5F5F5')

        // --- 3. 底部输入栏 (带魔棒) ---
        Row({ space: 8 }) {
          // 一键分析按钮 (魔棒)
          Button({ type: ButtonType.Circle }) {
            // 这里可以用个图标，暂时用文字代替或者找个星形图标
            Text('✨').fontSize(20)
          }
          .width(40).height(40)
          .backgroundColor('#FFF')
          .shadow({ radius: 2, color: '#20000000' })
          .onClick(() => {
            this.sendMessage("帮我深度分析一下当前的财务状况", true);
          })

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
            .onClick(() => this.sendMessage(this.inputText))
        }
        .padding(12)
        .backgroundColor('#F0F0F0')
      }
      .height('100%')
    }
    .hideTitleBar(true) // 隐藏系统原本的，使用我们自定义的
    .onShown(() => {
      this.scrollToBottom();
    })
  }
}

// --- 4. Markdown 渲染组件 (修复符号问题) ---
@Component
struct MarkdownText {
  @Prop content: string;

  build() {
    Column({ space: 6 }) {
      ForEach(this.content.split('\n'), (line: string) => {
        if (line.trim().length > 0) {
          // 处理标题
          if (line.trim().startsWith('###')) {
            Text(line.replace(/#+/g, '').trim())
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111')
          }
          else if (line.trim().startsWith('##')) {
            Text(line.replace(/#+/g, '').trim())
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111')
          }
          else if (line.trim().startsWith('#')) {
            Text(line.replace(/#+/g, '').trim())
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111')
          }
          // 处理列表 (-)
          else if (line.trim().startsWith('-')) {
            Row() {
              Text('•').margin({ right: 6 }).fontColor('#666')
              this.RichLine(line.replace('-', '').trim())
            }
            .alignItems(VerticalAlign.Top)
          }
          // 普通文本
          else {
            this.RichLine(line)
          }
        }
      })
    }
    .alignItems(HorizontalAlign.Start)
  }

  // 解析行内样式 (**bold**)
  @Builder
  RichLine(text: string) {
    Text() {
      // 这里的逻辑：按 ** 分割
      // "abc **def** ghi" -> ["abc ", "def", " ghi"]
      // 偶数索引是普通，奇数索引是粗体
      ForEach(text.split('**'), (part: string, index: number) => {
        Span(part)
          .fontWeight(index % 2 === 1 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor('#333')
          .fontSize(15)
      })
    }
    .lineHeight(22)
  }
}