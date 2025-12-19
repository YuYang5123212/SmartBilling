import { AiService, ChatMessage } from '../model/AiService';
import { DatabaseUtils } from '../model/DatabaseUtils';

@Component
export struct AnalysisPage {
  @State msgList: ChatMessage[] = [
    { isUser: false, content: '我是您的智账AI助手，您可以问我：“本月花了多少钱？”或“给我一些省钱建议”。', time: new Date().getTime() }
  ];
  @State inputText: string = '';
  @State income: number = 0;
  @State expense: number = 0;

  scroller: Scroller = new Scroller();

  async aboutToAppear() {
    const stats = await DatabaseUtils.getInstance().getStatistics();
    this.income = stats.income;
    this.expense = stats.expense;
  }

  async sendMessage() {
    if (this.inputText.trim() === '') return;

    const question = this.inputText;
    this.msgList.push({ isUser: true, content: question, time: new Date().getTime() });
    this.inputText = '';
    this.scroller.scrollEdge(Edge.Bottom);

    const reply = await AiService.getMockReply(question);

    this.msgList.push({ isUser: false, content: reply, time: new Date().getTime() });
    this.scroller.scrollEdge(Edge.Bottom);
  }

  build() {
    Column() {
      // 简易图表区
      Column() {
        Text('收支概览').fontSize(16).fontWeight(FontWeight.Bold).width('100%').margin({ bottom: 10 })
        Row() {
          Text('收').fontColor('#999').fontSize(12).width(20)
          Row().height(10).width((this.income / (this.income + this.expense + 1)) * 200).backgroundColor('#2E7D32').borderRadius(5)
          Text(' ¥' + this.income.toFixed(0)).fontSize(12).margin({ left: 5 })
        }.margin({ bottom: 5 }).width('100%')

        Row() {
          Text('支').fontColor('#999').fontSize(12).width(20)
          Row().height(10).width((this.expense / (this.income + this.expense + 1)) * 200).backgroundColor('#C62828').borderRadius(5)
          Text(' ¥' + this.expense.toFixed(0)).fontSize(12).margin({ left: 5 })
        }.width('100%')
      }
      .width('95%')
      .padding(15)
      .backgroundColor(Color.White)
      .borderRadius(10)
      .margin({ top: 10, bottom: 10 })

      Text('AI 财务顾问')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .width('95%')
        .margin({ bottom: 5 })

      // 聊天列表
      List({ scroller: this.scroller }) {
        ForEach(this.msgList, (msg: ChatMessage) => {
          ListItem() {
            Row() {
              if (msg.isUser) {
                Blank()
                Text(msg.content)
                  .padding(10)
                  .backgroundColor('#1976D2')
                  .fontColor(Color.White)
                  .borderRadius({ topLeft: 10, bottomLeft: 10, bottomRight: 10 })
                  // 【修复点】使用 constraintSize 替代 maxWidth
                  .constraintSize({ maxWidth: '80%' })
              } else {
                Image('https://img.freepik.com/free-vector/cute-robot-holding-phone-laptop-cartoon-vector-icon-illustration-science-technology-isolated_138676-4870.jpg')
                  .width(30).height(30).borderRadius(15).margin({ right: 10 })
                  .backgroundColor('#EEE')
                Text(msg.content)
                  .padding(10)
                  .backgroundColor('#FFF')
                  .fontColor('#333')
                  .borderRadius({ topRight: 10, bottomLeft: 10, bottomRight: 10 })
                  // 【修复点】使用 constraintSize 替代 maxWidth
                  .constraintSize({ maxWidth: '80%' })
                Blank()
              }
            }
            .width('100%')
            .padding({ top: 5, bottom: 5 })
          }
        })
      }
      .layoutWeight(1)
      .width('95%')
      .backgroundColor('#F0F0F0')
      .borderRadius(10)
      .padding(10)

      Row() {
        TextInput({ text: this.inputText, placeholder: '问问 AI...' })
          .layoutWeight(1)
          .height(40)
          .backgroundColor(Color.White)
          .borderRadius(20)
          .onChange(val => this.inputText = val)
          .onSubmit(() => this.sendMessage())

        Button('发送')
          .height(35)
          .fontSize(12)
          .margin({ left: 10 })
          .onClick(() => this.sendMessage())
      }
      .width('100%')
      .padding(10)
      .backgroundColor('#E0E0E0')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}