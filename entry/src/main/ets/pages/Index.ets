import { common } from '@kit.AbilityKit';
import { dbUtils } from '../model/DatabaseUtils';
import { HomePage } from './HomePage';
import { AddPage } from './AddPage';
import { AnalysisPage } from './AnalysisPage';

@Entry
@Component
struct Index {
  @Provide('pageStack') pageStack: NavPathStack = new NavPathStack();

  async aboutToAppear() {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    await dbUtils.init(context);
  }

  @Builder
  PageMap(name: string) {
    if (name === 'AddPage') {
      AddPage()
    } else if (name === 'AnalysisPage') {
      AnalysisPage()
    }
  }

  @Builder
  FloatingButtons() {
    Column({ space: 20 }) { // 增加间距
      // 智囊按钮 (AI)
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        // 使用 Image 组件并设置为 cover 填充
        Image($r('app.media.SB'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover) // 关键：铺满按钮
      }
      .width(60) // 调整大小与下方加号接近
      .height(60)
      .backgroundColor(Color.White) // 背景设为白，防止透色
      .shadow({ radius: 8, color: '#40000000', offsetY: 4 })
      .onClick(() => {
        this.pageStack.pushPath({ name: 'AnalysisPage' });
      })

      // 记账按钮 (+)
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('+')
          .fontSize(40)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Lighter)
          .margin({ bottom: 4 }) // 微调加号位置
      }
      .width(64)
      .height(64)
      .backgroundColor('#4A90E2')
      .shadow({ radius: 8, color: '#40000000', offsetY: 4 })
      .onClick(() => {
        this.pageStack.pushPath({ name: 'AddPage' });
      })
    }
    .alignItems(HorizontalAlign.Center)
    .padding({ right: 24, bottom: 48 })
  }

  build() {
    Navigation(this.pageStack) {
      Stack({ alignContent: Alignment.BottomEnd }) {
        // 主页内容
        HomePage()
          .width('100%')
          .height('100%')

        // 悬浮按钮
        this.FloatingButtons()
      }
      .height('100%')
      .width('100%')
      .backgroundColor('#F5F5F5')
    }
    .mode(NavigationMode.Stack)
    .navDestination(this.PageMap)
    .hideTitleBar(true)
  }
}