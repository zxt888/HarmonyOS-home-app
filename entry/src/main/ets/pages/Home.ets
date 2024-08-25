import { getHomeDataApi } from '../api/home';
import { BannerListDataSource, IColor, INavList, IPlanList, ITileList } from '../models/HomeData';

import SwiperLayout from '../views/Home/SwiperLayout';
import SearchBar from '../views/Home/SearchBar';
import NavList from '../views/Home/NavList';
import TileList from '../views/Home/TileList';
import PlanList from '../views/Home/PlanList';
import RoomRecommend from '../views/Home/RoomRecommend';
import ScrollContainer from '../components/ScrollContainer/Index';

import { PADDING, SHADOW_RADIUS } from '../contants/size';
import rvp from '../utils/responsive';

@Component
export default struct Home {
  @State bannerList: BannerListDataSource = new BannerListDataSource()
  @State navList: INavList = []
  @State tileList: ITileList = []
  @State planList: IPlanList = []
  @State adPicture: string = '';
  // 获取首页数据函数
  getHomeData = async () => {
    const result = await getHomeDataApi()
    this.bannerList.setList(result.bannerList);
    this.navList = result.navList;
    this.tileList = result.tileList;
    this.planList = result.planList;
    this.adPicture = result.adPicture;
  }

  // 生命周期函数：初始化渲染时触发
  aboutToAppear(): void {
    this.getHomeData()
  }

  @Builder
  navBuilder($$: IColor) {
    // 搜索栏
    SearchBar({ fontColor: $$.fontColor })
  }

  @Builder
  contentBuilder() {
    // Builder函数this指向默认是undefined
    // 轮播图组件（使用prop通信）
    SwiperLayout({ bannerList: this.bannerList })
    Column() {
      // 导航栏
      NavList({ navList: this.navList })
      // tileList
      TileList({ tileList: this.tileList })
      // 计划列表
      PlanList({ planList: this.planList })
      // 广告
      Image(this.adPicture)
        .width('100%')
        .height(rvp(60))
        .objectFit(ImageFit.Fill)
        .margin({ top: rvp(10) })
        .shadow({
          offsetX: 0,
          offsetY: 0,
          radius: rvp(SHADOW_RADIUS),
          color: 'rgba(0, 0, 0, 0.14)'
        })
    }
    .width('100%').padding({ left: rvp(PADDING), right: rvp(PADDING) })

    // 房源推荐
    RoomRecommend()
  }

  build() {
    ScrollContainer({
      navBuilderParam: this.navBuilder,
      contentBuilderParam: () => {
        // 让 Builder 函数 this 指向组件实例
        this.contentBuilder()
      },
    })
  }
}