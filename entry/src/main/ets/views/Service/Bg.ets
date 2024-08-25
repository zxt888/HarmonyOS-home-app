import rvp from '../../utils/responsive'

@Component
export default struct Bg {
  @StorageProp('topHeight') topHeight: number = 0

  build() {
    Stack() {
      Image($r('app.media.service_bg')).width('100%').height(rvp(221 - 36) + this.topHeight).objectFit(ImageFit.Fill)
      Image($r('app.media.arrow_down_2'))
        .width(rvp(10))
        .height(rvp(3))
        .margin({ bottom: rvp(12) })
        .objectFit(ImageFit.Fill)
    }
    .width('100%')
    .alignContent(Alignment.Bottom)
  }
}