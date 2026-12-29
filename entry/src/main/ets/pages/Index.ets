import Home from './Home'
import See from './See'
import Service from './Service'
import Discover from './Discover'
import My from './My'

import rvp from '../utils/responsive'
import { window } from '@kit.ArkUI'
import { setStatusBarColor } from '../utils/statusBar'

// PersistentStorage 特点：需要再首个页面进行初始化
PersistentStorage.persistProp('token', '')

@Entry
@Component
struct Index {
  @StorageProp('bottomHeight') bottomHeight: number = 0
  @State currentTabBarIndex: number = 0;
  setNavBarColor = async (color: string) => {
    const windowClass = await window.getLastWindow(getContext(this))
    setStatusBarColor(windowClass, color)
  }

  @Builder
  tabBarBuilder(image: Resource, activeImage: Resource, text: string, index: number) {
    Column() {
      Image(this.currentTabBarIndex === index ? activeImage : image).width(rvp(28)).height(rvp(28))
      Text(text)
        .fontSize(rvp(10))
        .fontColor(this.currentTabBarIndex === index ? $r('app.color.black') : $r('app.color.gray_text'))
    }.height('100%')
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentTabBarIndex }) {
      TabContent() {
        Home()
      }.tabBar(this.tabBarBuilder($r('app.media.tabbar_home'), $r('app.media.tabbar_home_active'), '首页', 0))

      TabContent() {
        See()
      }.tabBar(this.tabBarBuilder($r('app.media.tabbar_see'), $r('app.media.tabbar_see_active'), '想看', 1))

      TabContent() {
        Service()
      }.tabBar(this.tabBarBuilder($r('app.media.tabbar_service'), $r('app.media.tabbar_service_active'), '服务', 2))

      TabContent() {
        Discover()
      }.tabBar(this.tabBarBuilder($r('app.media.tabbar_discover'), $r('app.media.tabbar_discover_active'), '发现', 3))

      TabContent() {
        My()
      }.tabBar(this.tabBarBuilder($r('app.media.tabbar_my'), $r('app.media.tabbar_my_active'), '我的', 4))
    }
    .barHeight(rvp(50) + this.bottomHeight) // tab栏的高度（默认值是56）
    .scrollable(false) // 禁止滚动切换tab
    .onChange((index: number) => {
      this.currentTabBarIndex = index;

      if (index === 1) {
        this.setNavBarColor('#000000')
      } else {
        this.setNavBarColor('#FFFFFF')
      }
    })
  }
}