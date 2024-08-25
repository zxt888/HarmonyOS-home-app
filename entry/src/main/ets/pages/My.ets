import ScrollContainer from '../components/ScrollContainer/Index'
import { PADDING } from '../contants/size'
import { IColor } from '../models/HomeData'
import rvp from '../utils/responsive'
import Bg from '../views/My/Bg'
import NavBar from '../views/My/NavBar'
import Order from '../views/My/Order'
import PlanList from '../views/My/PlanList'
import TimePlan from '../views/My/TimePlan'
import UserInfo from '../views/My/UserInfo'

@Component
export default struct My {
  @StorageProp('topHeight') topHeight: number = 0

  @Builder
  navBuilder($$: IColor) {
    NavBar({ fontColor: $$.fontColor })
  }

  @Builder
  contentBuilder() {
    Stack() {
      Bg()
      Column() {
        UserInfo()
        TimePlan()
        Order()
        PlanList()
      }
      .padding({
        left: rvp(PADDING),
        right: rvp(PADDING),
        top: rvp(44) + this.topHeight,
        bottom: rvp(PADDING)
      })
    }.width('100%').align(Alignment.TopStart).backgroundColor($r('app.color.bg_gray'))
  }

  build() {
    ScrollContainer({
      contentBuilderParam: () => {
        this.contentBuilder()
      },
      navBuilderParam: this.navBuilder,
    })
  }
}