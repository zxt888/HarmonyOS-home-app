import { getRoomDetailApi, reservationRoomApi } from '../../api/rentRoomDetail'
import NavBar from '../../components/NavBar/Index'
import { BORDER_RADIUS_S, PADDING } from '../../contants/size'
import { ITagItem } from '../../models/HomeData'
import {
  IDiscountsItem,
  IFormatDate,
  IFormatDateList,
  IHouseholdItem,
  IItem,
  IMetaInfoItem,
  IParams,
  IRentInfoItem,
  IRentRoomDetail,
  IReservationRoomParams,
  IRoomName,
  ISupportItem
} from '../../models/RentRoomDetailData'
import rvp from '../../utils/responsive'
import { promptAction, router } from '@kit.ArkUI'
import ScrollContainer from '../../components/ScrollContainer/Index'
import Drawer from '../../components/Drawer/Index'
import createDateList from '../../utils/dateList'

@Entry
@Component
struct RentRoomDetail {
  @StorageProp('topHeight') topHeight: number = 0
  @State room: IRentRoomDetail = {
    "houseTitle": "",
    "address": "",
    "rentPriceUnit": "",
    "housePicture": [],
    "tags": [],
    "rentPriceUnitListing": "",
    rentPriceListing: '',
    "distanceInfo": {
      "distance": '',
      "line": '',
      "name": '',
    },
    "rentTerm": {
      "checkInTime": "",
      "term": "",
      "kitchen": "",
      "lift": "",
      "seeTime": "",
      "year": "",
      "renovation": "",
      "grounding": "",
      "heating": "",
      "green": "",
      "protection": "",
      "house": ""
    },
    "metaInfo": [],
    "id": "",
    "rentArea": "",
    "discounts": [],
    "householdItem": [],
    "support": [],
    "rentInfo": []
  }
  // 房间名列表
  @State roomNameList: IRoomName[] = []
  // 房间图片列表
  @State roomPictureList: string[] = []
  // 选中下标
  @State currentRoomIndex: number = 0;
  scrollerForRoomPicture: Scroller = new Scroller()
  @State isScroll: boolean = false;
  @State visible: boolean = false
  @State dateList: IFormatDateList = createDateList()
  @State currentDate: IFormatDate = this.dateList[0]
  @State isShowDateList: boolean = true;
  @State reservationData: IReservationRoomParams = {
    name: '',
    phone: '',
    date: '',
    comment: '',
    houseId: ''
  }
  // 获取详情
  getRoomDetail = async () => {
    const params = router.getParams() as IParams;
    const result = await getRoomDetailApi(params.id);
    this.room = result;
    this.roomNameList = result.housePicture.map(item => {
      const roomName: IRoomName = {
        spaceName: item.spaceName,
        total: item.picList.length
      }
      return roomName
    })
    this.roomPictureList = result.housePicture.reduce((p: string[], c) => {
      return p.concat(c.picList)
    }, [])
  }

  aboutToAppear(): void {
    this.getRoomDetail()
  }

  @Builder
  contentBuilder() {
    Column() {
      List({ space: rvp(16) }) {
        ForEach(this.roomNameList, (roomName: IRoomName, index) => {
          ListItem() {
            Column({ space: rvp(4) }) {
              Text(`${roomName.spaceName}(${roomName.total})`)
                .fontSize(rvp(14))
                .fontColor(this.currentRoomIndex === index ? $r('app.color.black') : $r('app.color.gray_second'))
              if (this.currentRoomIndex === index) {
                Row() {
                }.width(rvp(16)).height(rvp(2)).backgroundColor($r('app.color.primary'))
              }
            }
          }.onClick(() => {
            if (this.isScroll) {
              return;
            }
            this.currentRoomIndex = index;
            // 下标：之前图片数量的总和
            // const total = this.roomNameList.reduce((p: number, c, i) => {
            //   if (i < index) {
            //     return p + c.total;
            //   }
            //   return p
            // }, 0)
            const total = this.roomNameList.reduce((p: number, c, i) => i < index ? p + c.total : p, 0)
            this.scrollerForRoomPicture.scrollToIndex(total, true)
            this.isScroll = true;
            setTimeout(() => {
              this.isScroll = false
            }, 700)
          })
        }, (roomName: IRoomName) => roomName.spaceName)
      }
      .width('100%')
      .height(rvp(58))
      .padding(rvp(PADDING))
      .listDirection(Axis.Horizontal)
      .edgeEffect(EdgeEffect.None)
      .scrollBar(BarState.Off)
      .margin({ top: rvp(44) + this.topHeight })

      List({ scroller: this.scrollerForRoomPicture }) {
        ForEach(this.roomPictureList, (pic: string) => {
          ListItem() {
            Image(pic).width(rvp(318)).height('100%').objectFit(ImageFit.Fill)
          }.margin({ left: rvp(16) })
        })

        ListItem() {
        }.width(rvp(16))
      }
      .width('100%')
      .height(rvp(208))
      .padding({ bottom: rvp(PADDING) })
      .listDirection(Axis.Horizontal)
      .edgeEffect(EdgeEffect.None)
      .scrollBar(BarState.Off)
      .onScrollIndex((startIndex) => {
        if (this.isScroll) {
          return;
        }
        this.currentRoomIndex = this.roomNameList.findIndex((item) => {
          if (startIndex < item.total) {
            return true
          } else {
            startIndex -= item.total
            return false
          }
        })
      })

      Column({ space: rvp(16) }) {
        ForEach(this.room.discounts, (discount: IDiscountsItem) => {
          Row({ space: 8 }) {
            Image(discount.image).height(rvp(20))
            Text(discount.txt).fontSize(rvp(12)).fontColor($r('app.color.gray'))
            Blank()
            Image($r('app.media.arrow_right')).width(rvp(4)).fillColor($r('app.color.primary'))
          }.width('100%')
        }, (discount: IDiscountsItem) => discount.txt)
      }.padding({ left: rvp(PADDING), right: rvp(PADDING) })

      Row({ space: rvp(4) }) {
        Row() {
          Grid() {
            ForEach(this.room.metaInfo, (item: IMetaInfoItem) => {
              GridItem() {
                Column({ space: rvp(8) }) {
                  Text(item.name).fontSize(rvp(12)).fontColor($r('app.color.gray'))
                  Text(item.desc).fontSize(rvp(14))
                }.alignItems(HorizontalAlign.Start).width('100%')
              }
            }, (item: IMetaInfoItem) => item.name)
          }
          .height('100%')
          .rowsTemplate('1fr 1fr')
          .columnsTemplate('1fr 1fr')
          .columnsGap(rvp(10))
          .rowsGap(rvp(8))
        }.height('100%').padding(rvp(10)).width(rvp(162)).backgroundColor('#F8F9FC')

        Column({ space: rvp(4) }) {
          Column({ space: rvp(7) }) {
            if (this.room.distanceInfo?.line) {
              Row({ space: rvp(4) }) {
                Text(this.room.distanceInfo.line)
                  .fontSize(rvp(10))
                  .fontColor($r('app.color.white'))
                  .backgroundColor('#01ab39')
                  .padding({
                    top: rvp(2),
                    bottom: rvp(2),
                    left: rvp(7),
                    right: rvp(7)
                  })
                  .borderRadius(rvp(2))
                Text(this.room.distanceInfo.name).fontSize(rvp(12))
                Blank()
                Image($r('app.media.arrow_right')).width(rvp(4)).fillColor($r('app.color.gray'))
              }.width('100%')

              Row({ space: rvp(4) }) {
                Text('步行约').fontColor($r('app.color.gray')).fontSize(rvp(12))
                Text(this.room.distanceInfo.distance).fontSize(12).fontColor('#FF4141')
              }.width('100%')
            } else {
              Text('该房源附近没有地铁').fontSize(rvp(12))
            }
          }
          .height(rvp(50))
          .backgroundColor('#F8F9FC')
          .width('100%')
          .padding(rvp(10))
          .alignItems(HorizontalAlign.Start)

          Column({ space: rvp(7) }) {
            Row({ space: rvp(4) }) {
              Image($r('app.media.bag')).width(rvp(16))
              Text('设置公司').fontSize(rvp(12))
              Blank()
              Image($r('app.media.arrow_right')).width(rvp(4)).fillColor($r('app.color.gray'))
            }.width('100%')

            Text('这里查看到公司要多久').fontColor($r('app.color.gray')).fontSize(rvp(12)).width('100%')
          }.height(rvp(50)).backgroundColor('#F8F9FC').width('100%').padding(rvp(8))
        }.width(rvp(162)).height('100%')
      }
      .width('100%')
      .height(rvp(104))
      .margin({ top: rvp(16) })
      .padding({ left: rvp(PADDING), right: rvp(PADDING) })

      Row({ space: rvp(14) }) {
        ForEach(this.room.tags.slice(0, 4), (item: ITagItem) => {
          Text(item.name)
            .fontSize(rvp(10))
            .backgroundColor('#F8F9FC')
            .padding({
              top: rvp(4),
              bottom: rvp(4),
              left: rvp(8),
              right: rvp(8)
            })
        }, (item: ITagItem) => item.name)
      }.width('100%').margin({ top: rvp(8) }).padding({ left: rvp(PADDING), right: rvp(PADDING) })

      Column({ space: rvp(16) }) {
        Row({ space: rvp(16) }) {
          Text('入住').grayText(14)
          Text(this.room.rentTerm.term)
        }

        Row({ space: rvp(16) }) {
          Text('租期').grayText(14)
          Text(this.room.rentTerm.checkInTime)
        }

        Row() {
          Row({ space: rvp(16) }) {
            Text('厨房').grayText(14)
            Text(this.room.rentTerm.kitchen)
          }.width('50%')

          Row({ space: rvp(16) }) {
            Text('电梯').grayText(14)
            Text(this.room.rentTerm.lift)
          }.width('50%')
        }.width('100%')

        Row() {
          Row({ space: rvp(16) }) {
            Text('年代').grayText(14)
            Text(this.room.rentTerm.year).fontSize(rvp(14))
          }.width('50%')

          Row({ space: rvp(16) }) {
            Text('装修').grayText(14)
            Text(this.room.rentTerm.renovation).fontSize(rvp(14))
          }.width('50%')
        }.width('100%')

        Row() {
          Row({ space: rvp(16) }) {
            Text('上架').grayText(14)
            Text(this.room.rentTerm.grounding).fontSize(rvp(14))
          }.width('50%')

          Row({ space: rvp(16) }) {
            Text('供暖').grayText(14)
            Text(this.room.rentTerm.heating).fontSize(rvp(14))
          }.width('50%')
        }.width('100%')

        Row({ space: rvp(16) }) {
          Text('绿化').grayText(14)
          Text(this.room.rentTerm.green).fontSize(rvp(14))
        }

        Row({ space: rvp(16) }) {
          Text('环保').grayText(14)
          Text(this.room.rentTerm.protection).fontSize(rvp(14))
          Row({ space: rvp(5) }) {
            Text('查看报告').grayText(12)
            Image($r('app.media.arrow_right')).width(rvp(4)).fillColor($r('app.color.gray'))
          }
        }

        Row({ space: 16 }) {
          Text('小区').grayText(14)
          Row() {
            Text(this.room.rentTerm.house).fontSize(rvp(14)).fontColor('#FF4141')
            Image($r('app.media.arrow_right')).width(rvp(4)).fillColor('#FF4141').margin({ left: rvp(5) })
          }
        }

        Row() {
          Text('*部分房源信息详见底部详解').grayText(10)
          Blank()
          Text('房屋状况说明书').grayText(10)
          Image($r('app.media.arrow_right')).width(rvp(4)).fillColor($r('app.color.gray')).margin({ left: rvp(5) })
        }.width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .margin({ top: rvp(16) })
      .padding({ left: rvp(PADDING), right: rvp(PADDING) })

      Column({ space: rvp(8) }) {
        Text('租客信息').fontSize(18).fontWeight(700)
        ForEach(this.room.rentInfo, (rentInfo: IRentInfoItem) => {
          Row({ space: rvp(8) }) {
            Image(rentInfo.image).width(rvp(34))
            Text(rentInfo.title).fontSize(rvp(12))
            Blank()
            Text(rentInfo.userTag).fontColor($r('app.color.gray')).fontSize(rvp(12))
          }
          .backgroundColor('#FAF8FB')
          .padding({
            top: rvp(4),
            bottom: rvp(4),
            left: rvp(8),
            right: rvp(8)
          })
          .width('100%')
          .height(rvp(42))
          .margin({ top: rvp(8) })
        }, (rentInfo: IRentInfoItem) => rentInfo.userTag)
        Text('*已出租房屋为您展示房屋签约人信息').fontColor($r('app.color.gray')).fontSize(rvp(10))
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ top: rvp(20) })
      .padding({ left: rvp(PADDING), right: rvp(PADDING) })

      Column({ space: rvp(16) }) {
        Text('物品配置').fontSize(rvp(18)).fontWeight(700)
        ForEach(this.room.householdItem, (household: IHouseholdItem) => {
          Column({ space: rvp(16) }) {
            Row({ space: rvp(10) }) {
              Text(household.name).fontSize(rvp(14)).fontWeight(700)
              Text(`${household.itemList.length}件物品`).grayText(10)
            }

            Grid() {
              ForEach(household.itemList, (item: IItem) => {
                GridItem() {
                  Row({ space: rvp(4) }) {
                    Image(item.icon).width(rvp(16))
                    Text(item.value).grayText(14)
                  }.justifyContent(FlexAlign.Start).width('100%').height(rvp(16))
                }
              }, (item: IItem) => item.value)
            }
            .columnsTemplate('1fr 1fr 1fr')
            .rowsGap(rvp(16))
            .width('100%')
            .height(rvp(16 * (Math.ceil(household.itemList.length / 3) * 2 - 1)))
          }.alignItems(HorizontalAlign.Start)
        }, (household: IHouseholdItem) => household.name)
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ top: rvp(20) })
      .padding({ left: rvp(PADDING), right: rvp(PADDING) })


      Column({ space: rvp(8) }) {
        Text('租住服务与保障').fontSize(rvp(18)).fontWeight(700)
        Text('谷粒专享').grayText(12)
        Grid() {
          ForEach(this.room.support, (support: ISupportItem) => {
            GridItem() {
              Row({ space: rvp(10) }) {
                Image(support.image).width(rvp(28))
                Column() {
                  Text(support.title).fontSize(rvp(14))
                  Text(support.subTitle).grayText(10)
                }.alignItems(HorizontalAlign.Start)
              }.width('100%')
            }
          }, (support: ISupportItem) => support.title)
        }
        .columnsTemplate('1fr 1fr')
        .rowsTemplate('1fr 1fr')
        .rowsGap(rvp(16))
        .height(rvp(76))
        .margin({ top: rvp(5) })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ top: rvp(20) })
      .padding({ left: rvp(PADDING), right: rvp(PADDING) })

      Row() {
        Button('查看全部内容')
          .type(ButtonType.Normal)
          .width('100%')
          .height(rvp(44))
          .fontSize(rvp(12))
          .fontColor('#ABA9AC')
          .margin({ top: rvp(25) })
          .backgroundColor($r('app.color.white'))
          .border({ width: 1, color: '#F5F5F5', radius: rvp(BORDER_RADIUS_S) })
      }.width('100%').padding({ left: rvp(PADDING), right: rvp(PADDING) })
    }.width('100%').padding({ bottom: rvp(50) })
  }

  @Builder
  navBuilder() {
    NavBar({ title: this.room.houseTitle })
  }

  build() {
    Stack() {
      ScrollContainer({
        navBuilderParam: () => {
          this.navBuilder()
        },
        contentBuilderParam: () => {
          this.contentBuilder()
        },
        isDark: true
      })

      Row() {
        Column({ space: rvp(4) }) {
          Image($r('app.media.love')).width(rvp(18))
          Text('99+').fontSize(rvp(10)).fontColor($r('app.color.gray'))
        }

        Column({ space: rvp(4) }) {
          Image($r('app.media.message')).width(rvp(18)).fillColor($r('app.color.black'))
          Text('咨询').fontSize(rvp(10)).fontColor($r('app.color.gray'))
        }

        Button('立即预定', { type: ButtonType.Normal })
          .borderRadius(rvp(2))
          .backgroundColor('#24A17B')
          .padding({ left: rvp(30), right: rvp(30) })
          .height(rvp(34))
          .onClick(() => {
            this.visible = true
          })
        Button('去看房', { type: ButtonType.Normal })
          .borderRadius(rvp(2))
          .backgroundColor('#6BE3BE')
          .padding({ left: rvp(30), right: rvp(30) })
          .height(rvp(34))
      }
      .backgroundColor($r('app.color.white'))
      .height(rvp(50))
      .justifyContent(FlexAlign.SpaceEvenly)
      .width('100%')
      .margin({ top: rvp(16) })

      Drawer({ visible: $visible, contentHeight: 180 }) {
        Text('预约信息').fontSize(rvp(18)).fontColor($r('app.color.black')).fontWeight(700)

        Column() {
          Row({ space: rvp(16) }) {
            Text('姓名').width(rvp(56)).fontSize(rvp(14))
            TextInput({ placeholder: '请输入姓名' })
              .backgroundColor($r('app.color.white'))
              .layoutWeight(1)
              .onChange((val) => {
                this.reservationData.name = val
              })
          }.width('100%')

          Row({ space: rvp(16) }) {
            Text('手机号').width(rvp(56)).fontSize(rvp(14))
            TextInput({ placeholder: '请输入手机号' })
              .backgroundColor($r('app.color.white'))
              .layoutWeight(1)
              .onChange((val) => {
                this.reservationData.phone = val
              })
          }.width('100%')

          Row({ space: rvp(16) }) {
            Text('预约日期').width(rvp(56)).fontSize(rvp(14))
            Text(`${this.currentDate.date}（${this.currentDate.week}）`)
              .fontSize(rvp(14))
              .fontColor('#999')
              .layoutWeight(1)
            if (this.isShowDateList) {
              Image($r('app.media.arrow_up_5')).width(rvp(24)).height(rvp(24)).onClick(() => {
                this.isShowDateList = false
              })
            } else {
              Image($r('app.media.arrow_down_5')).width(rvp(24)).height(rvp(24)).onClick(() => {
                this.isShowDateList = true
              })
            }
          }.width('100%').margin({ top: rvp(10), bottom: rvp(5) })

          if (this.isShowDateList) {
            Grid() {
              ForEach(this.dateList, (date: IFormatDate) => {
                GridItem() {
                  Column() {
                    Text(`(${date.week})`)
                      .fontSize(rvp(10))
                      .fontColor(this.currentDate.date === date.date ? "#24A17B" : '#999')
                    Text(date.date)
                      .fontSize(rvp(10))
                      .fontColor(this.currentDate.date === date.date ? "#24A17B" : '#999')
                  }
                  .height(rvp(32))
                  .width(rvp(73))
                  .border({
                    width: 1,
                    color: this.currentDate.date === date.date ? "#24A17B" : '#E4E4E4'
                  })
                  .borderRadius(rvp(BORDER_RADIUS_S))
                  .justifyContent(FlexAlign.Center)
                }.onClick(() => {
                  this.currentDate = date;
                })
              }, (date: IFormatDate) => date.date)
            }
            .width(rvp(231))
            .columnsTemplate('1fr 1fr 1fr')
            .columnsGap(rvp(6))
            .rowsGap(rvp(8))
            .height(rvp(118))
            .alignSelf(ItemAlign.End)
            .margin({ bottom: rvp(5) })
          }

          Row({ space: rvp(16) }) {
            Text('备注信息').width(rvp(56)).fontSize(rvp(14))
            TextArea({ placeholder: '请输入备注信息' })
              .backgroundColor('#F6F6F6')
              .layoutWeight(1)
              .borderRadius(0)
              .maxLines(2)
              .height(rvp(60))
              .onChange((val) => {
                this.reservationData.comment = val
              })
          }.width('100%')
        }.width('100%').backgroundColor($r('app.color.white')).padding(rvp(PADDING)).margin({
          top: rvp(16),
          bottom: rvp(16)
        })

        Button('预约看房').type(ButtonType.Normal).width('100%').backgroundColor('#24A17B').onClick(async () => {
          try {
            const params = router.getParams() as IParams;

            const data: IReservationRoomParams = {
              name: this.reservationData.name,
              phone: this.reservationData.phone,
              comment: this.reservationData.comment,
              date: this.currentDate.date,
              houseId: params.id
            }
            await reservationRoomApi(data)

            this.visible = false;

            promptAction.showToast({ message: '预约成功' })
          } catch (e) {
            console.log(JSON.stringify(e))
          }
        })
      }
    }.width('100%').height('100%').alignContent(Alignment.Bottom)
  }
}

@Extend(Text)
function grayText(size: number) {
  .fontColor($r('app.color.gray')).fontSize(rvp(size))
}