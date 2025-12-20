import { dbUtils } from '../model/DatabaseUtils';

@Component
export struct AddPage {
  @Consume('pageStack') pageStack: NavPathStack;
  @State type: 'expense' | 'income' = 'expense';
  @State amount: string = '';
  @State desc: string = '';

  build() {
    NavDestination() {
      Column() {
        // 类型切换
        Row() {
          this.TypeBtn('支出', 'expense')
          this.TypeBtn('收入', 'income')
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 30, bottom: 30 })

        // 简约输入
        Text('金额').fontSize(14).fontColor('#999').width('100%')

        TextInput({ text: this.amount, placeholder: '0.00' })
          .type(InputType.Number)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .backgroundColor(Color.Transparent)
          // 修复：给左右增加内边距，防止光标贴在屏幕最左边
          .padding({ left: 16, right: 16, top: 10, bottom: 10 })
          .margin({ bottom: 20 })
          .onChange(v => this.amount = v)
          // 修复：确保文字水平居左（默认）或居中，视你喜好，这里保持默认
          .width('100%')

        Divider().color('#eee')

        Text('备注').fontSize(14).fontColor('#999').width('100%').margin({ top: 20 })
        TextInput({ text: this.desc, placeholder: '吃喝玩乐...' })
          .backgroundColor(Color.Transparent)
          // 修复：备注框也同步增加内边距
          .padding({ left: 16, right: 16 })
          .margin({ bottom: 40 })
          .onChange(v => this.desc = v)

        Button('完成', { type: ButtonType.Capsule })
          .width('100%')
          .height(50)
          .backgroundColor('#111')
          .onClick(() => {
            const val = parseFloat(this.amount);
            if (!val) return;
            dbUtils.addRecord({
              id: Date.now(), type: this.type, amount: val,
              category: this.type === 'expense' ? '支出' : '收入',
              desc: this.desc || (this.type === 'expense' ? '一般支出' : '一般收入'),
              date: Date.now()
            });
            this.pageStack.pop();
          })
      }
      .padding(24)
      .height('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .title('记一笔')
  }

  @Builder TypeBtn(text: string, val: 'expense' | 'income') {
    Text(text)
      .fontSize(16)
      .fontWeight(this.type === val ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.type === val ? '#111' : '#999')
      .padding({ left: 20, right: 20, top: 10, bottom: 10 })
      .backgroundColor(this.type === val ? '#F0F0F0' : Color.Transparent)
      .borderRadius(20)
      .onClick(() => this.type = val)
  }
}