import { BORDER_RADIUS } from '../../contants/size';
import rvp from '../../utils/responsive';

@Component
export default struct Index {
  @BuilderParam contentBuilderParam: () => void = this.customBuilder
  @Prop cardPadding: number = 8;

  @Builder
  customBuilder() {
  }

  build() {
    Column() {
      this.contentBuilderParam()
    }
    .width('100%')
    .padding(rvp(this.cardPadding))
    .borderRadius(rvp(BORDER_RADIUS))
    .backgroundColor($r('app.color.white'))
    .alignItems(HorizontalAlign.Start)
  }
}