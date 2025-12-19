import { common } from '@kit.AbilityKit';
import { DatabaseUtils } from '../model/DatabaseUtils';
import { HomePage } from './HomePage';
import { AddPage } from './AddPage';
import { AnalysisPage } from './AnalysisPage';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State listTrigger: number = 0;

  async aboutToAppear() {
    // 【修复点】获取上下文并显式断言类型，虽然仍有 deprecate 警告，但在API 17目前是标准写法之一
    // 或者可以使用 this.getUIContext().getHostContext()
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
      TabContent() {
        HomePage({ listTrigger: this.listTrigger, receivedTrigger: this.listTrigger })
      }
      .tabBar(this.TabBuilder('明细', 0, '🏠'))

      TabContent() {
        AddPage({ listTrigger: this.listTrigger, currentIndex: this.currentIndex })
      }
      .tabBar(this.TabBuilder('记账', 1, '➕'))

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