/// 周利驴记账本 — 两级收支分类体系
class AppCategories {
  AppCategories._();

  // ==================== 支出一级大类 ====================
  static const List<Map<String, dynamic>> expenseCategories = [
    {
      'name': '餐饮饮食',
      'icon': '🍜',
      'subCategories': ['早餐', '午餐', '晚餐', '零食饮料', '外卖', '聚餐聚会', '买菜食材'],
    },
    {
      'name': '交通出行',
      'icon': '🚗',
      'subCategories': ['公交地铁', '出租车', '网约车', '加油充电', '停车费', '火车票', '机票'],
    },
    {
      'name': '购物消费',
      'icon': '🛒',
      'subCategories': ['衣服鞋帽', '数码电子', '日用百货', '美妆护肤', '宠物用品', '书籍文具'],
    },
    {
      'name': '住房居家',
      'icon': '🏠',
      'subCategories': ['房租', '房贷', '水电燃气', '物业费', '家具家电', '维修装修', '清洁用品'],
    },
    {
      'name': '娱乐休闲',
      'icon': '🎮',
      'subCategories': ['电影', '游戏', '旅游度假', '运动健身', 'KTV酒吧', '景点门票'],
    },
    {
      'name': '医疗健康',
      'icon': '💊',
      'subCategories': ['门诊挂号', '药品', '住院', '体检', '牙科眼科', '保健品'],
    },
    {
      'name': '教育学习',
      'icon': '📚',
      'subCategories': ['培训课程', '考试报名', '书籍资料', '文具', '网课会员'],
    },
    {
      'name': '人情往来',
      'icon': '🎁',
      'subCategories': ['红包', '礼物', '请客吃饭', '婚礼满月', '孝敬父母'],
    },
    {
      'name': '金融理财',
      'icon': '💰',
      'subCategories': ['保险', '手续费', '利息支出', '投资亏损'],
    },
    {
      'name': '其他支出',
      'icon': '📦',
      'subCategories': ['快递费', '打印复印', '其他'],
    },
  ];

  // ==================== 收入一级大类 ====================
  static const List<Map<String, dynamic>> incomeCategories = [
    {
      'name': '工资收入',
      'icon': '💼',
      'subCategories': ['基本工资', '绩效奖金', '加班费', '年终奖', '补贴'],
    },
    {
      'name': '投资收益',
      'icon': '📈',
      'subCategories': ['股票基金', '理财收益', '房租收入', '分红', '利息'],
    },
    {
      'name': '兼职副业',
      'icon': '💡',
      'subCategories': ['兼职', '接单', '自媒体', '稿费', '咨询'],
    },
    {
      'name': '红包礼金',
      'icon': '🧧',
      'subCategories': ['红包收入', '礼金', '压岁钱', '份子钱', '奖金'],
    },
    {
      'name': '报销退款',
      'icon': '💳',
      'subCategories': ['报销', '退款', '返现', '退税'],
    },
    {
      'name': '其他收入',
      'icon': '📦',
      'subCategories': ['其他'],
    },
  ];

  /// 根据类型获取分类列表
  static List<Map<String, dynamic>> getCategories(bool isExpense) {
    return isExpense ? expenseCategories : incomeCategories;
  }

  /// 获取某分类的图标
  static String getIcon(String primaryCategory, bool isExpense) {
    final cats = getCategories(isExpense);
    for (final c in cats) {
      if (c['name'] == primaryCategory) return c['icon'] as String;
    }
    return '📦';
  }

  /// 获取某一级分类的二级分类列表
  static List<String> getSubCategories(String primaryCategory, bool isExpense) {
    final cats = getCategories(isExpense);
    for (final c in cats) {
      if (c['name'] == primaryCategory) {
        return (c['subCategories'] as List<dynamic>).cast<String>();
      }
    }
    return ['其他'];
  }
}
