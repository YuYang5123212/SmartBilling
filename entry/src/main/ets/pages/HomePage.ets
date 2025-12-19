import { DatabaseUtils, AccountRecord } from '../model/DatabaseUtils';

@Component
export struct HomePage {
  @Link listTrigger: number; // 用于触发列表刷新
  @State records: AccountRecord[] = [];
  @State totalIncome: number = 0;
  @State totalExpense: number = 0;

  async aboutToAppear() {
    this.refreshData();
  }

  // 监听触发器变化，刷新数据
  @Watch('refreshData') @Link receivedTrigger: number;

  async refreshData() {
    this.records = await DatabaseUtils.getInstance().queryAll();
    this.calculateTotal();
  }

  calculateTotal() {
    this.totalIncome = 0;
    this.totalExpense = 0;
    this.records.forEach(r => {
      if (r.type === 1) this.totalIncome += r.amount;
      else this.totalExpense += r.amount;
    });
  }

  // 格式化时间
  formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getMonth() + 1}-${date.getDate()} ${date.getHours()}:${date.getMinutes().toString().padStart(2, '0')}`;
  }

  build() {
    Column() {
      // 顶部资产卡片
      Column() {
        Text('本月结余').fontColor(Color.White).fontSize(14).opacity(0.8)
        Text((this.totalIncome - this.totalExpense).toFixed(2))
          .fontColor(Color.White).fontSize(36).fontWeight(FontWeight.Bold).margin({ top: 5 })

        Row() {
          Column() {
            Text('收入').fontColor(Color.White).fontSize(12).opacity(0.8)
            Text(this.totalIncome.toFixed(2)).fontColor(Color.White).fontSize(16)
          }.alignItems(HorizontalAlign.Start)

          Blank().width(40)

          Column() {
            Text('支出').fontColor(Color.White).fontSize(12).opacity(0.8)
            Text(this.totalExpense.toFixed(2)).fontColor(Color.White).fontSize(16)
          }.alignItems(HorizontalAlign.Start)
        }
        .margin({ top: 20 })
        .width('100%')
      }
      .width('90%')
      .height(160)
      .backgroundColor('#1976D2') // 主题蓝
      .borderRadius(20)
      .margin({ top: 20 })
      .padding(20)
      .alignItems(HorizontalAlign.Start)
      .shadow({ radius: 10, color: '#401976D2', offsetY: 5 })

      // 交易列表
      List() {
        ForEach(this.records, (item: AccountRecord) => {
          ListItem() {
            Row() {
              // 图标
              Circle({ width: 40, height: 40 })
                .fill(item.type === 1 ? '#E8F5E9' : '#FFEBEE')
              Text(item.type === 1 ? '收' : '支')
                .fontColor(item.type === 1 ? '#2E7D32' : '#C62828')
                .fontSize(14)
                .position({ x: 13, y: 10 }) // 简单定位

              Column() {
                Text(item.category).fontSize(16).fontColor('#333')
                Text(item.note ? item.note : '无备注').fontSize(12).fontColor('#999').margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 10 })
              .layoutWeight(1)

              Column() {
                Text((item.type === 1 ? '+' : '-') + item.amount.toFixed(2))
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(item.type === 1 ? '#2E7D32' : '#C62828')
                Text(this.formatDate(item.createTime)).fontSize(10).fontColor('#BBB').margin({ top: 4 })
              }.alignItems(HorizontalAlign.End)
            }
            .width('100%')
            .padding({ left: 15, right: 15, top: 15, bottom: 15 })
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ bottom: 10 })
          }
        })
      }
      .width('90%')
      .layoutWeight(1)
      .margin({ top: 20 })
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}