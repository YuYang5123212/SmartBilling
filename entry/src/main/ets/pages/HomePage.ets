import { RecordItem, dbUtils } from '../model/DatabaseUtils';

@Component
export struct HomePage {
  // 关键修改：添加 @Watch('calculate')
  // 意思是：当 records 发生变化时，自动调用 this.calculate()
  @StorageLink('records') @Watch('calculate') records: RecordItem[] = [];

  @State income: number = 0;
  @State expense: number = 0;
  @State balance: number = 0;

  aboutToAppear() {
    this.calculate();
  }

  calculate() {
    // 判空处理，防止计算出错
    if (!this.records || this.records.length === 0) {
      this.income = 0;
      this.expense = 0;
      this.balance = 0;
      return;
    }

    this.income = this.records
      .filter(r => r.type === 'income')
      .reduce((sum, r) => sum + r.amount, 0);

    this.expense = this.records
      .filter(r => r.type === 'expense')
      .reduce((sum, r) => sum + r.amount, 0);

    this.balance = this.income - this.expense;
  }

  build() {
    Column() {
      // --- 1. 顶部资产卡片 ---
      Stack({ alignContent: Alignment.TopStart }) {
        // 背景部分
        Image($r('app.media.app_icon'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .opacity(0) // 占位

        Column() {
          Text('本月结余')
            .fontColor(Color.White)
            .opacity(0.9)
            .fontSize(14)
            .margin({ bottom: 8 })

          Text(`¥ ${this.balance.toFixed(2)}`)
            .fontColor(Color.White)
            .fontSize(36)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 24 })

          Row() {
            Column() {
              Text(this.income.toFixed(2))
                .fontColor(Color.White)
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
              Text('本月收入')
                .fontColor(Color.White)
                .opacity(0.8)
                .fontSize(12)
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Center)

            Column() {
              Text(this.expense.toFixed(2))
                .fontColor(Color.White)
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
              Text('本月支出')
                .fontColor(Color.White)
                .opacity(0.8)
                .fontSize(12)
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Center)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceEvenly) // 关键：均匀分布，实现 1/3 和 2/3 视觉效果
        }
        .width('100%')
        .padding(24)
        .backgroundColor('#4A90E2') // 经典蓝
        .borderRadius({ bottomLeft: 24, bottomRight: 24 })
        .shadow({ radius: 10, color: '#204A90E2', offsetY: 5 })
      }
      .height(220)
      .width('100%')
      .margin({ bottom: 10 })

      // --- 2. 交易明细列表 ---
      Row() {
        Text('近期明细')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333')
      }
      .width('100%')
      .padding({ left: 16, bottom: 10 })

      // 空状态处理：如果没有记录，显示提示
      if (this.records.length === 0) {
        Column() {
          Text('还没有记账哦，点击右下角 + 号记一笔吧')
            .fontSize(14)
            .fontColor('#999')
            .margin({ top: 50 })
        }
        .width('100%')
      } else {
        List({ space: 10 }) {
          ForEach(this.records, (item: RecordItem) => {
            ListItem() {
              Row() {
                // 左侧图标/分类
                Column() {
                  Text(item.category.substring(0, 1))
                    .fontSize(16)
                    .fontColor(Color.White)
                    .fontWeight(FontWeight.Bold)
                }
                .width(40)
                .height(40)
                .borderRadius(20)
                .backgroundColor(item.type === 'expense' ? '#FF6B6B' : '#4ECDC4')
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .margin({ right: 12 })

                // 中间描述
                Column() {
                  Text(item.desc || item.category)
                    .fontSize(16)
                    .fontColor('#333')
                    .fontWeight(FontWeight.Medium)
                  Text(new Date(item.date).toLocaleDateString())
                    .fontSize(12)
                    .fontColor('#999')
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                // 右侧金额
                Text((item.type === 'expense' ? '-' : '+') + item.amount.toFixed(2))
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(item.type === 'expense' ? '#333' : '#E53935')
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .shadow({ radius: 4, color: '#05000000', offsetY: 2 })
            }
            .swipeAction({ end: this.DeleteButton(item.id) })
          }, (item: RecordItem) => item.id.toString())
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, bottom: 100 }) // 底部留白
      }
    }
    .height('100%')
    .backgroundColor('#F7F8FA')
  }

  @Builder DeleteButton(id: number) {
    Button() {
      Text('删除')
        .fontColor(Color.White)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
    }
    .backgroundColor('#FF3B30')
    .width(60)
    .height('90%')
    .margin({ left: 10 })
    .borderRadius(10)
    .onClick(() => {
      dbUtils.deleteRecord(id);
      // 注意：这里不需要手动 call calculate 了，因为 deleteRecord 会更新 AppStorage，
      // 进而触发上面的 @Watch('calculate')
    })
  }
}