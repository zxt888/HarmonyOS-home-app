import { getUserInfoApi, loginApi, sendSMSCodeApi } from '../../api/login';
import NavBar from '../../components/NavBar/Index';
import rvp from '../../utils/responsive';
import { router } from '@kit.ArkUI';

interface IParams {
  phone: string
}

@Entry
@Component
struct LoginCode {
  @StorageLink('token') token: string = ''
  // 倒计时开始时间
  START_TIME = 61
  @StorageProp('topHeight') topHeight: number = 0
  // 显示的时间
  @State time: number = this.START_TIME;
  // 定时器的id
  timer = 0
  @State phone: string = ''
  @State code: string = ''
  login = async () => {
    console.log(this.phone + '----' + this.code)
    const result = await loginApi(this.phone, this.code);
    this.token = result.token
    const userData = await getUserInfoApi();
    AppStorage.setOrCreate('user', userData)
    router.back({
      url: 'pages/Index'
    })
  }
  // 发送验证码
  sendSMSCode = () => {
    sendSMSCodeApi(this.phone)
    this.countDown()
  }
  // 倒计时
  countDown = () => {
    this.time--
    this.timer = setInterval(() => {
      this.time--
      if (this.time === 0) {
        clearInterval(this.timer);
        this.time = this.START_TIME
      }
    }, 1000)
  }

  aboutToAppear(): void {
    const params = router.getParams() as IParams;
    this.phone = params.phone
    this.sendSMSCode()
  }

  aboutToDisappear(): void {
    clearInterval(this.timer);
  }

  handleCodeChange = (val: string) => {
    this.code = val;
  }

  build() {
    Column() {
      NavBar({ title: '验证码登录' })

      Column() {
        Stack() {
          TextInput({ placeholder: '请输入验证码' })
            .type(InputType.Number)
            .maxLength(6)
            .backgroundColor('rgba(0, 0, 0, 0)')
            .fontSize(rvp(16))
            .fontColor($r('app.color.black'))
            .placeholderColor('#C1C1C1')
            .placeholderFont({
              size: rvp(16)
            })
            .border({
              width: {
                bottom: 1
              },
              color: '#C4EDCE'
            })
            .borderRadius(0)
            .padding({
              top: rvp(8),
              bottom: rvp(8),
              left: 0,
              right: 0
            })
            .caretColor('#C4EDCE')
            .onChange(this.handleCodeChange)


          if (this.time === this.START_TIME) {
            Text('重新获取').fontColor($r('app.color.primary')).fontSize(rvp(16)).onClick(this.sendSMSCode)
          } else {
            Text(this.time + 's').fontColor($r('app.color.primary')).fontSize(rvp(16))
          }

        }.width('100%').alignContent(Alignment.End)

        if (this.code.length === 6) {
          Button('确定')
            .width(rvp(100))
            .height(rvp(40))
            .margin({ top: rvp(40) })
            .alignSelf(ItemAlign.End)
            .backgroundColor($r('app.color.primary'))
            .onClick(this.login)

        } else {
          Button('确定')
            .width(rvp(100))
            .height(rvp(40))
            .margin({ top: rvp(40) })
            .alignSelf(ItemAlign.End)
            .backgroundColor('#F0F0F0')
            .fontColor('#C1C1C1')
            .stateEffect(false)
        }


      }.width('100%').padding({ left: rvp(37), right: rvp(37), top: rvp(40) })

    }
    .height('100%')
    .width('100%')
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [['#DEFBE5', 0], ['#ffffff', 0.3]]
    })
    .padding({ top: this.topHeight })
  }
}