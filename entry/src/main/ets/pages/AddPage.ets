import { DatabaseUtils } from '../model/DatabaseUtils';
import { promptAction } from '@kit.ArkUI';

@Component
export struct AddPage {
  @Link listTrigger: number; // 成功后通过此变量通知首页刷新
  @Link currentIndex: number; // 成功后跳转回首页

  @State amount: string = '';
  @State note: string = '';
  @State type: number = 0; // 0支出, 1收入
  @State selectedCategory: string = '餐饮';

  private categoriesOut = ['餐饮', '交通', '购物', '娱乐', '居住', '医疗'];
  private categoriesIn = ['工资', '奖金', '兼职', '理财'];

  async saveRecord() {
    if (!this.amount || parseFloat(this.amount) <= 0) {
      promptAction.showToast({ message: '请输入有效金额' });
      return;
    }

    await DatabaseUtils.getInstance().insertRecord({
      amount: parseFloat(this.amount),
      type: this.type,
      category: this.selectedCategory,
      note: this.note,
      createTime: new Date().getTime()
    });

    promptAction.showToast({ message: '记账成功' });

    // 重置表单
    this.amount = '';
    this.note = '';

    // 触发刷新并跳转
    this.listTrigger = new Date().getTime();
    this.currentIndex = 0;
  }

  build() {
    Column() {
      // 顶部切换
      Row() {
        Text('支出')
          .fontSize(18)
          .fontWeight(this.type === 0 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.type === 0 ? '#1976D2' : '#999')
          .onClick(() => { this.type = 0; this.selectedCategory = this.categoriesOut[0]; })

        Blank().width(40)

        Text('收入')
          .fontSize(18)
          .fontWeight(this.type === 1 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.type === 1 ? '#1976D2' : '#999')
          .onClick(() => { this.type = 1; this.selectedCategory = this.categoriesIn[0]; })
      }
      .margin({ top: 30, bottom: 20 })

      // 金额输入
      TextInput({ placeholder: '0.00', text: this.amount })
        .type(InputType.Number)
        .fontSize(40)
        .fontColor('#333')
        .caretColor('#1976D2')
        .textAlign(TextAlign.Center)
        .backgroundColor(Color.Transparent)
        .onChange((val) => this.amount = val)
        .margin({ bottom: 30 })

      // 分类选择
      Text('选择分类').fontSize(14).fontColor('#999').width('90%').margin({ bottom: 10 })

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
        ForEach(this.type === 0 ? this.categoriesOut : this.categoriesIn, (item: string) => {
          Text(item)
            .fontSize(14)
            .fontColor(this.selectedCategory === item ? Color.White : '#666')
            .backgroundColor(this.selectedCategory === item ? '#1976D2' : '#F0F0F0')
            .padding({ top: 8, bottom: 8, left: 16, right: 16 })
            .borderRadius(20)
            .margin({ right: 10, bottom: 10 })
            .onClick(() => this.selectedCategory = item)
        })
      }
      .width('90%')
      .margin({ bottom: 20 })

      // 备注
      TextInput({ placeholder: '添加备注...', text: this.note })
        .width('90%')
        .height(50)
        .backgroundColor('#F5F5F5')
        .borderRadius(10)
        .onChange((val) => this.note = val)

      Blank().layoutWeight(1)

      // 键盘区（这里为了简单直接用按钮，实际APP通常用自定义数字键盘）
      Button('保 存', { type: ButtonType.Capsule })
        .width('90%')
        .height(50)
        .backgroundColor('#1976D2')
        .margin({ bottom: 30 })
        .onClick(() => this.saveRecord())
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}