import { common } from '@kit.AbilityKit';
import { DatabaseUtils } from '../model/DatabaseUtils';
import { HomePage } from './HomePage';
import { AddPage } from './AddPage';
import { AnalysisPage } from './AnalysisPage';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State listTrigger: number = 0; // 全局状态：用于通知列表刷新

  async aboutToAppear() {
    // 初始化数据库
    const context = getContext(this) as common.UIAbilityContext;
    await DatabaseUtils.getInstance().initDB(context);
  }

  @Builder TabBuilder(title: string, index: number, icon: string) {
    Column() {
      Text(icon)
        .fontSize(24)
        .fontColor(this.currentIndex === index ? '#1976D2' : '#999')
        .margin({ bottom: 4 })
      Text(title)
        .fontColor(this.currentIndex === index ? '#1976D2' : '#999')
        .fontSize(10)
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
      // 1. 首页 (明细)
      TabContent() {
        // 将 trigger 传入子组件
        HomePage({ listTrigger: this.listTrigger, receivedTrigger: this.listTrigger })
      }
      .tabBar(this.TabBuilder('明细', 0, '🏠'))

      // 2. 记账 (中间的大按钮效果)
      TabContent() {
        AddPage({ listTrigger: this.listTrigger, currentIndex: this.currentIndex })
      }
      .tabBar(this.TabBuilder('记账', 1, '➕'))

      // 3. 智囊 (AI + 统计)
      TabContent() {
        AnalysisPage()
      }
      .tabBar(this.TabBuilder('智囊', 2, '🤖'))
    }
    .barHeight(60)
    .backgroundColor(Color.White)
    .onChange((index) => {
      this.currentIndex = index;
    })
  }
}