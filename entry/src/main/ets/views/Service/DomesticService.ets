import Card from '../../components/Card/Index'
import { IHomeServiceItem, IHomeServiceList } from '../../models/ServiceData'
import rvp from '../../utils/responsive'

@Component
export default struct DomesticService {
  @Prop homeServiceList: IHomeServiceList

  build() {
    Column() {
      Card() {
        Row() {
          Text('家庭服务').fontSize(rvp(16)).fontColor($r('app.color.black')).fontWeight(700)
          Row({ space: rvp(10) }) {
            Text('全部服务').fontSize(rvp(12)).fontColor($r('app.color.gray'))
            Image($r('app.media.arrow_right')).width(rvp(4)).height(rvp(9)).fillColor($r('app.color.gray'))
          }
        }.width('100%').justifyContent(FlexAlign.SpaceBetween)

        Grid() {
          ForEach(this.homeServiceList, (item: IHomeServiceItem) => {
            GridItem() {
              Column({ space: rvp(9) }) {
                Image(item.icon).width(rvp(24)).height(rvp(24)).objectFit(ImageFit.Fill)
                Text(item.title).fontSize(rvp(12)).fontColor($r('app.color.black'))
              }
            }
          }, (item: IHomeServiceItem) => item.title)
        }
        .width('100%')
        .height(rvp(187))
        .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
        .rowsGap(rvp(23))
        .margin({ top: rvp(20) })
      }
    }.width('100%').margin({ top: rvp(43) })
  }
}