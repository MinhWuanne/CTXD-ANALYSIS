HeroConfig = HeroConfig or { }

HeroConfig.TARGET = { DEFAULT = 1, HEROFATE = 2, Recharge = 3, Creature = 4, Card = 5, CircleCard = 6, God = 7, FinalGod = 8, BattleResult = 9}
-- 1:默认(剧情，战斗)  2：宿命  3：充值  4：动态图   5：养成card图  6：圆形头像  7：金将阁 8 : 神将馆 9： 战斗结算
local heroData = {
    ["1"] =
    {
        -- 英雄ID
        champId = 1,
        hero_name = "zhenji",
        -- 英雄name
        pic = "zhenji",
        -- 英雄图片
        x = { -180, -52, 136, -109, -40, 49,357 },
        -- x坐标
        y = { 0, -133, -111, -150, -86, -44,-74 },
        -- y坐标
        scale = { 1, 1, 46, 100, 85,1,75},
        -- 缩放比例
        flipX = { false, false, false, false, false, false , false},
        -- X轴翻转
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["2"] =
    {
        champId = 2,
        hero_name = "zhanghe",
        pic = "zhanghe",
        x = { -50, 22, 0, -53, -168, 60 ,320},
        y = { 0, -135, 0, -39, -65, -33,54 },
        scale = { 1, 1, 1, 85, 85,1,65 },
        flipX = { false, false, false, true, true, false, false, false },
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["3"] =
    {
        champId = 3,
        hero_name = "xiahoudun",
        pic = "xiahoudun",
        x = { -390, 0, 0, 4, -21, 11 ,285},
        y = { 0, -155, 0, -57, -36, -32,110 },
        scale = { 1, 1, 1, 215, 200,1,145 },
        flipX = { false, true, false, true, true, false },
        particle = "",
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["4"] =
    {
        champId = 4,
        hero_name = "simayi",
        pic = "simayi",
        x = { -20, 18, 0, -113, -110, -4 ,362},
        y = { 0, -142, 0, -96, -99, -33 ,93},
        scale = { 1, 1, 1, 210, 200,1,135 },
        flipX = { false, true, false, true, true, false , false},
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["5"] =
    {
        champId = 5,
        hero_name = "jiaxu",
        pic = "jiaxu",
        x = { -290, -70, 0, -348, -137, 89,277 },
        y = { 0, -140, 0, -107, -66, -39 ,49},
        scale = { 1, 1, 1, 240, 200 ,1,150},
        flipX = { false, true, false, false, true, false, false },
        particle = "",
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },
    ["6"] =
    {
        champId = 6,
        hero_name = "caoren",
        pic = "caoren",
        x = { -370, -76, 0, -507, -433, 58 ,53},
        y = { 0, -136, 0, -84, -63, -44,34 },
        scale = { 1, 1, 1, 200, 185,1,150},
        flipX = { false, true, false, false, false, false, false },
        particle = "",
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["7"] =
    {
        champId = 7,
        hero_name = "lejin",
        pic = "lejin",
        x = { -370, -55, 0, -375, -245, 39,1 },
        y = { 0, -137, 0, -67, -39, -47,1 },
        scale = { 1, 1, 1, 92, 80 ,1,1},
        flipX = { false, true, false, true, true, false , false},
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["8"] =
    {
        champId = 8,
        hero_name = "zhaoyun",
        pic = "zhaoyun",
        x = { -400, 50, 0, -540, -495, 65 ,121},
        y = { 0, -100, 0, -40, -74, -44 ,85},
        scale = { 1, 1, 1, 100, 90,1,60 },
        flipX = { false, true, false, false, false, false, false },
        particle = "",
        randsound = { 1, 2 },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["9"] =
    {
        champId = 9,
        hero_name = "machao",
        -- 英雄name
        pic = "machao",
        -- 英雄图片
        x = { -340, -84, 0, -495, -533, 36,123 },
        --
        y = { 0, -151, 0, -35, -29, -28 ,131},
        --
        scale = { 1, 1, 1, 200, 200,1,130 },
        --
        flipX = { false, false, false, false, false, false , false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["10"] =
    {
        champId = 10,
        hero_name = "huangzhong",
        -- 英雄name
        pic = "huangzhong",
        -- 英雄图片
        x = { -440, -130, -13, -541, -283, 26 ,182},
        --
        y = { 0, -122, -142, -95, -53, -40 ,100},
        --
        scale = { 1, 100, 1, 120, 100,1,80 },
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["11"] =
    {
        champId = 11,
        hero_name = "huangyueying",
        -- 英雄name
        pic = "huangyueying",
        -- 英雄图片
        x = { -150, -94, 0, -156, -132, 75,123 },
        --
        y = { 0, -193, 0, -58, -32, -50,50 },
        --
        scale = { 1, 1, 1, 90, 85,1,60 },
        --
        flipX = { true, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["12"] =
    {
        champId = 12,
        hero_name = "pangtong",
        -- 英雄name
        pic = "pangtong",
        -- 英雄图片
        x = { -260, -125, 0, -198, -185, 28,369 },
        --
        y = { 0, -130, 0, -112, -77, -46,106 },
        --
        scale = { 1, 1, 1, 110, 100 ,1,65},
        --
        flipX = { false, false, false, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["13"] =
    {
        champId = 13,
        hero_name = "weiyan",
        -- 英雄name
        pic = "weiyan",
        -- 英雄图片
        x = { -400, -58, 0, -429, -279, 43,264 },
        --
        y = { 0, -113, 0, -44, -66, -36,113 },
        --
        scale = { 1, 1, 1, 85, 82,1,56 },
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["14"] =
    {
        champId = 14,
        hero_name = "jiangwei",
        -- 英雄name
        pic = "jiangwei",
        -- 英雄图片
        x = { -100, -63, 0, -132, -132, 50,390 },
        --
        y = { 0, -114, 0, -41, -41, -69,132 },
        --
        scale = { 1, 1, 1, 170, 150 ,1,100},
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },
    ["15"] =
    {
        champId = 15,
        hero_name = "daqiao",
        -- 英雄name
        pic = "daqiao",
        -- 英雄图片
        x = { -190, -44, 0, -229, -165, 45, 303 },
        x_jp = { -190, -24, 0, -155, -165, 45, 303 },
        --
        y = { 0, -195, 0, -161, -136, -51, 54 },
        y_jp = { 0, -75, 0, -152, -136, -51, 54 },
        --
        scale = { 1, 1, 1, 90, 85 ,1,55},
        scale_jp = { 1, 1, 1, 90, 85 ,1,55},
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["16"] =
    {
        champId = 16,
        hero_name = "xiaoqiao",
        -- 英雄name
        pic = "xiaoqiao",
        -- 英雄图片
        x = { -120, -100, 0, -329, -295, 11,293 },
        --
        y = { 0, -145, 0, -60, -44, -57,123 },
        --
        scale = { 1, 1, 1, 190, 180,1,115 },
        --
        flipX = { false, false, false, false, false , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["17"] =
    {
        champId = 17,
        hero_name = "ganning",
        -- 英雄name
        pic = "ganning",
        -- 英雄图片
        x = { -20, -88, -20, -68, -80, 49 ,412},
        --
        y = { 0, -150, 0, -64, 0, -77,86 },
        --
        scale = { 1, 90, 1, 92, 80,1,55 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["18"] =
    {
        champId = 18,
        hero_name = "taishici",
        -- 英雄name
        pic = "taishici",
        -- 英雄图片
        x = { -130, -60, 0, -218, -100, -2,338 },
        --
        y = { 0, -91, 0, -60, -52, -35,126 },
        --
        scale = { 1, 1, 1, 85, 80,1,50 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["19"] =
    {
        champId = 19,
        hero_name = "luxun",
        -- 英雄name
        pic = "luxun",
        -- 英雄图片
        x = { -70, -77, 0, -54, -106, 65,399 },
        --
        y = { 0, -59, 0, -55, -164, -34,110 },
        --
        scale = { 1, 1, 1, 95, 100,1,58 },
        --
        flipX = { false, false, false, false, false , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },
    ["20"] =
    {
        champId = 20,
        hero_name = "lvmeng",
        -- 英雄name
        pic = "lvmeng",
        -- 英雄图片
        x = { -400, -100, 0, -463, -265, 57 ,254},
        --
        y = { 0, -126, 0, -95, -80, -46,95},
        --
        scale = { 1, 1, 1, 110, 95,1,65 },
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["21"] =
    {
        champId = 21,
        hero_name = "sunce",
        -- 英雄name
        pic = "sunce",
        -- 英雄图片
        x = { -140, -73, 0, -54, -374, 57,459 },
        --
        y = { 0, -149, 0, -58, -49, -41,110 },
        --
        scale = { 1, 1, 1, 100, 90,1,60 },
        --
        flipX = { false, true, false, false, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["22"] =
    {
        champId = 22,
        hero_name = "diaochan",
        -- 英雄name
        pic = "diaochan",
        -- 英雄图片
        x = { -190, -30, 0, -238, -46, 62 ,365},
        x_hw = { -190, -30, 0, -129, -90, 32 ,198},
        --
        y = { 0, -130, 0, -129, -63, -56 ,103},
        y_hw = { 0, -130, 0, -129, -90, -56 ,103},
        --
        scale = { 1, 1, 1, 85, 75,1,55 },
        scale_hw = { 1, 1, 1, 190, 160,1,120 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["23"] =
    {
        champId = 23,
        hero_name = "yanliang",
        -- 英雄name
        pic = "yanliang",
        -- 英雄图片
        x = { -260, -61, 0, -226, -187, 27,370 },
        --
        y = { 0, -123, 0, -63, -60, -29,128 },
        --
        scale = { 1, 1, 1, 200, 190,1,115 },
        --
        flipX = { false, true, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["24"] =
    {
        champId = 24,
        hero_name = "yuji",
        -- 英雄name
        pic = "yuji",
        -- 英雄图片
        x = { -270, -110, 0, -329, -325, 24,228 },
        --
        y = { 0, -150, 0, -88, -50, -44,98 },
        --
        scale = { 1, 1, 1, 100, 90,1,60 },
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["25"] =
    {
        champId = 25,
        hero_name = "dongzhuo",
        -- 英雄name
        pic = "dongzhuo",
        -- 英雄图片
        x = { -80, -58, 0, -91, -68, 56,415 },
        --
        y = { 0, -150, 0, -24, -42, -75,127 },
        --
        scale = { 1, 1, 1, 150, 150 ,1,100},
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["26"] =
    {
        champId = 26,
        hero_name = "luzhi",
        -- 英雄name
        pic = "luzhi",
        -- 英雄图片
        x = { -430, -89, 0, -308, -201, 45,1 },
        --
        y = { 0, -130, 0, -79, -65, -56,1},
        --
        scale = { 1, 1, 1, 92, 85,1,1 },
        --
        flipX = { false, false, false, false, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },
    ["27"] =
    {
        champId = 27,
        hero_name = "huaxiong",
        -- 英雄name
        pic = "huaxiong",
        -- 英雄图片
        x = { -490, -89, 0, -528, -478, 26,161 },
        --
        y = { 0, -170, 0, -57, -75, -40,108},
        --
        scale = { 1, 1, 1, 120, 110 ,1,70},
        --
        flipX = { false, false, false, false, false , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["28"] =
    {
        champId = 28,
        hero_name = "wenchou",
        -- 英雄name
        pic = "wenchou",
        -- 英雄图片
        x = { -330, -29, 0, -318, -389, 57,230 },
        --
        y = { 0, -100, 0, -28, -70, -27,125 },
        --
        scale = { 1, 1, 1, 92, 100,1,60 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["29"] =
    {
        champId = 29,
        hero_name = "lidian",
        -- 英雄name
        pic = "lidian",
        -- 英雄图片
        x = { -410, -166, 0, -300, -226, -6,462 },
        --
        y = { 0, -86, 0, -56, -70, -48,123 },
        --
        scale = { 1, 1, 1, 205, 175,1,120 },
        --
        flipX = { false, false, false, true, true, false , false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        -- 养成英雄音效（单个是空table，多个{1,2,...}）
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["30"] =
    {
        champId = 30,
        hero_name = "zhangchunhua",
        -- 英雄name
        pic = "zhangchunhua",
        -- 英雄图片
        x = { 10, -5, 0, -5, 27, 87,1 },
        --
        y = { 0, -155, 0, -46, -28, -26 ,1},
        --
        scale = { 1, 1, 1, 86, 80,1,1 },
        --
        flipX = { false, false, false, false, false , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["31"] =
    {
        champId = 31,
        hero_name = "dianwei",
        -- 英雄name
        pic = "dianwei",
        -- 英雄图片
        x = { -500, -108, 0, -146, -156, 65 ,149},
        --
        y = { 0, -138, 0, -46, -51, -41 ,105},
        --
        scale = { 1, 1, 1, 110, 100,1,65 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },

    ["32"] =
    {
        champId = 32,
        hero_name = "guanyinping",
        -- 英雄name
        pic = "guanyinping",
        -- 英雄图片
        x = { 0, -69, 0, -22, -19, 55,1 },
        --
        y = { 0, -100, 0, -16, -29, -59,1 },
        --
        scale = { 1, 1, 1, 83, 75 ,1,1},
        --
        flipX = { false, true, false, false, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["33"] =
    {
        champId = 33,
        hero_name = "mayunlu",
        -- 英雄name
        pic = "mayunlu",
        -- 英雄图片
        x = { 10, -116, 0, 28, -61, 84,1 },
        --
        y = { 0, -180, 0, -28, -45, -51,1 },
        --
        scale = { 1, 1, 1, 72, 75 ,1,1},
        --
        flipX = { false, true, false, false, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["34"] =
    {
        champId = 34,
        hero_name = "guanping",
        -- 英雄name
        pic = "guanping",
        -- 英雄图片
        x = { -310, -110, 0, -325, -325, -5,1 },
        --
        y = { 0, -110, 0, -35, -54, -65,1 },
        --
        scale = { 1, 1, 1, 75, 75 ,1,1},
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["35"] =
    {
        champId = 35,
        hero_name = "guanyu",
        -- 英雄name
        pic = "guanyu",
        -- 英雄图片
        x = { -390, -75, 0, -407, -254, 26 ,192},
        --
        y = { 0, -139, 0, -64, -69, -56,103 },
        --
        scale = { 1, 1, 1, 115, 110 ,1,70},
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "zhuangyuan",-- 对应原画（副本中用到）
    },
    ["36"] =
    {
        champId = 36,
        hero_name = "zhoutai",
        -- 英雄name
        pic = "zhoutai",
        -- 英雄图片
        x = { 0, -201, 0, -21, -57, 76 ,1},
        --
        y = { 0, -151, 0, -37, -43, -53,1 },
        --
        scale = { 1, 1, 1, 98, 100 ,1,1},
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["37"] =
    {
        champId = 37,
        hero_name = "bulianshi",
        -- 英雄name
        pic = "bulianshi",
        -- 英雄图片
        x = { -65, -62, 0, -71, -57, 49 ,400},
        x_hw = { -65, -62, 0, -71, -57, 49 ,400},
        x_jp = { -65, -62, 0, -71, -57, 49 ,400},
        --
        y = { 0, -153, 0, -31, -43, -44 ,65},
        y_hw = { 0, -153, 0, -31, -43, -44 ,65},
        y_jp = { 0, -153, 0, -31, -43, -44 ,65},
        --
        scale = { 1, 1, 1, 90, 90 ,1,65},
        scale_hw = { 1, 1, 1, 180, 180 ,1,130},
        scale_jp = { 1, 1, 1, 100, 100 ,1,72},
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },
    ["38"] =
    {
        champId = 38,
        hero_name = "huanggai",
        -- 英雄name
        pic = "huanggai",
        -- 英雄图片
        x = { -100, -92, -92, -54, -66, 41 ,406},
        --
        y = { 0, -129, -92, -73, -39, -68 ,118},
        --
        scale = { 1, 1, -1, 90, 83,1,55 },
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["39"] =
    {
        champId = 39,
        hero_name = "zhouyu",
        -- 英雄name
        pic = "zhouyu",
        -- 英雄图片
        x = { -190, -60, -190, -113, -100, 16 ,363},
        --
        y = { 0, -124, 0, -139, -167, -21,84 },
        --
        scale = { 1, 100, 1, 100, 100,1,60 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },

    ["40"] =
    {
        champId = 40,
        hero_name = "caiwenji",
        -- 英雄name
        pic = "caiwenji",
        -- 英雄图片
        x = { -30, -50, 0, -50, -141, 65 ,1},
        --
        y = { 0, -125, 0, -62, -131, -49 ,1},
        --
        scale = { 1, 1, 1, 80, 80 ,1,1},
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["41"] =
    {
        champId = 41,
        hero_name = "zhangliang",
        -- 英雄name
        pic = "zhangliang",
        -- 英雄图片
        x = { -430, -101, 0, -309, -309, 42,1 },
        --
        y = { 0, -128, 0, -73, -63, -38,1 },
        --
        scale = { 1, 1, 1, 88, 85,1,1 },
        --
        flipX = { false, false, false, false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },
    ["42"] =
    {
        champId = 42,
        hero_name = "zhurong",
        -- 英雄name
        pic = "zhurong",
        -- 英雄图片
        x = { -320, -6, 0, -16, -15, 24 ,1},
        --
        y = { 0, -155, 0, -105, -130, -72 ,1},
        --
        scale = { 1, 1, 1, 95, 95 ,1,1},
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },
    ["43"] =
    {
        champId = 43,
        hero_name = "lvlingqi",
        -- 英雄name
        pic = "lvlingqi",
        -- 英雄图片
        x = { -30, -167, 0, -41, -55, -14 ,443},
        --
        y = { 0, -100, 0, -45, -109, -24 ,124},
        --
        scale = { 1, 1, 0, 190, 200 ,1,120},
        --
        flipX = { false, false, false, false, false , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["44"] =
    {
        champId = 44,
        hero_name = "zhangjiao",
        -- 英雄name
        pic = "zhangjiao",
        -- 英雄图片
        x = { -250, -33, 0, -357, -130, 31,261 },
        --
        y = { 0, -131, 0, -85, -83, -25,116 },
        --
        scale = { 1, 1, 1, 95, 90 ,1,55},
        --
        flipX = { false, true, false, false, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["45"] =
    {
        champId = 45,
        hero_name = "zhangfei",
        -- 英雄name
        pic = "zhangfei",
        -- 英雄图片
        x = { 0, -30, 0, -38, -30, 83,468 },
        --
        y = { 0, -183, 0, -71, -78, -57,128 },
        --
        scale = { 1, 1, 1, 85, 85 ,1,50},
        --
        flipX = { false, false, false, false, false, false , false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["46"] =
    {
        -- 暂无资源
        champId = 46,
        hero_name = "fazheng",
        -- 英雄name
        pic = "fazheng",
        -- 英雄图片
        x = { 0, -30 },
        --
        y = { 0, -183 },
        --
        scale = { 1, 1 },
        --
        flipX = { false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["47"] =
    {
        champId = 47,
        hero_name = "liubei",
        -- 英雄name
        pic = "liubei",
        -- 英雄图片
        x = { -110, -30, 0, -77, -16, 40,275 },
        --
        y = { 0, -100, 0, -47, -85, -69,52 },
        --
        scale = { 1, 1, 1, 110, 100, 75,75 },
        --
        flipX = { false, true, false, true, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "zhuangyuan",-- 对应原画（副本中用到）
    },
    ["48"] =
    {
        -- 暂无资源
        champId = 48,
        hero_name = "xushu",
        -- 英雄name
        pic = "xushu",
        -- 英雄图片
        x = { 0, -10, 0, -116, -122, 98,401 },
        --
        y = { 0, -153, 0, -65, -148, -61,97 },
        --
        scale = { 1, 1, 1, 92, 100,1,60 },
        --
        flipX = { false, false, false, false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["49"] =
    {
        -- 暂无资源
        champId = 49,
        hero_name = "zhugeliang",
        -- 英雄name
        pic = "zhugeliang",
        -- 英雄图片
        x = { 0, -110, 0, -80, -255, 85,455 },
        --
        y = { 0, -133, 0, -288, -230, -48,-6 },
        --
        scale = { 1, 80, 1, 90, 80 ,1,55},
        --
        flipX = { false, true, false, false, true, false , false},
        --
        particle = "",
        -- 例子效果
        randsound = {1, 2},
        pittura = "",-- 对应原画（副本中用到）
    },
    ["50"] =
    {
        -- 暂无资源
        champId = 50,
        hero_name = "xuchu",
        -- 英雄name
        pic = "xuchu",
        -- 英雄图片
        x = { 0, -30, 0, -159 ,-167, 83,350},
        --
        y = { 0, -133, 0, -20 ,-22, 43,125},
        --
        scale = { 1, 1, 1, 100 ,100,70,70},
        --
        flipX = { false, false, false, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["51"] =
    {
        -- 暂无资源
        champId = 51,
        hero_name = "xiahouyuan",
        -- 英雄name
        pic = "xiahouyuan",
        -- 英雄图片
        x = { 0, -30, 0, -251,-136, 92,350 },
        --
        y = { 0, -133, 0, -47 ,-124, -67,64},
        --
        scale = { 1, 1, 1, 90 ,100,70,70},
        --
        flipX = { false, false, false, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["52"] =
    {
        champId = 52,
        hero_name = "caocao",
        -- 英雄name
        pic = "caocao",
        -- 英雄图片
        x = { -220, -69, 0, -164, -162, 50 ,257},
        --
        y = { 0, -146, 0, -147, -146, -43 ,75},
        --
        scale = { 1, 1, 1, 90, 85,55 ,55},
        --
        flipX = { false, true, false, true, true,false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["53"] =
    {
        -- 暂无资源
        champId = 53,
        hero_name = "yujin",
        -- 英雄name
        pic = "yujin",
        -- 英雄图片
        x = { 0, -30 },
        --
        y = { 0, -183 },
        --
        scale = { 1, 1 },
        --
        flipX = { false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["54"] =
    {
        -- 暂无资源
        champId = 54,
        hero_name = "zhangliao",
        -- 英雄name
        pic = "zhangliao",
        -- 英雄图片
        x = { 0, -30, 0, -183, -100, 120,321 },
        --
        y = { 0, -83, 0, -52, -50, 3 ,109},
        --
        scale = { 1, 92, 1, 110, 100 ,1,70},
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["55"] =
    {
        -- 暂无资源
        champId = 55,
        hero_name = "guojia",
        -- 英雄name
        pic = "guojia",
        -- 英雄图片
        x = { 0, -150, 0, -104 ,-95, 19,378},
        --
        y = { 0, -153, 0, -63 ,-77, -54,90},
        --
        scale = { 1, 1, 1, 100 ,100,70,70},
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["56"] =
    {
        -- 暂无资源
        champId = 56,
        hero_name = "sunshangxiang",
        -- 英雄name
        pic = "sunshangxiang",
        -- 英雄图片
        x = { 0, -91, 0, -277, -458, 18,232 },
        --
        y = { 0, -145, 0, -54, -85, -63,132 },
        --
        scale = { 1, 1, 1, 92, 92 ,1,55},
        --
        flipX = { false, false, false, false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["57"] =
    {
        champId = 57,
        hero_name = "sunquan",
        -- 英雄name
        pic = "sunquan",
        -- 英雄图片
        x = { -200, -85, 0, -79, -125 ,47,370},
        --
        y = { 0, -161, 0, -30, -90 , -57,66},
        --
        scale = { 1, 1, 1, 80, 85 ,60,60},
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["58"] =
    {
        -- 暂无资源
        champId = 58,
        hero_name = "chengpu",
        -- 英雄name
        pic = "chengpu",
        -- 英雄图片
        x = { 0, -30 },
        --
        y = { 0, -183 },
        --
        scale = { 1, 1 },
        --
        flipX = { false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["59"] =
    {
        -- 暂无资源
        champId = 59,
        hero_name = "sunjian",
        -- 英雄name
        pic = "sunjian",
        -- 英雄图片
        x = { 0, -60, 0, -82, -125, 50,234 },
        --
        y = { 0, -163, 0, -109, -220, -59,76 },
        --
        scale = { 1, 100, 1, 100, 120,1,65 },
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["60"] =
    {
        -- 暂无资源
        champId = 60,
        hero_name = "lusu",
        -- 英雄name
        pic = "lusu",
        -- 英雄图片
        x = { 0, -30, 0, -59, -34, 47,446 },
        --
        y = { 0, -183, 0, -20, -50, -35 ,132},
        --
        scale = { 1, 1, 1, 95, 95,1,60 },
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["61"] =
    {
        -- 暂无资源
        champId = 61,
        hero_name = "menghuo",
        -- 英雄name
        pic = "menghuo",
        -- 英雄图片
        x = { 0, -167, 0, -266, -300, 1,269 },
        --
        y = { 0, -163, 0, -55, -90, -62,117 },
        --
        scale = { 1, 1, 1, 85, 85,1,53},
        --
        flipX = { false, false, false, false, false , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["62"] =
    {
        -- 暂无资源
        champId = 62,
        hero_name = "yuanshao",
        -- 英雄name
        pic = "yuanshao",
        -- 英雄图片
        x = { -260, -51, 0, -109, -9, 6,352 },
        --
        y = { 0, -83, 0, -20, -70, -38 ,134},
        scale = { 1, 1, 1, 80, 80,1,53 },
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["63"] =
    {
        -- 暂无资源
        champId = 63,
        hero_name = "gongsunzan",
        -- 英雄name
        pic = "gongsunzan",
        -- 英雄图片
        x = { 0, -30 },
        --
        y = { 0, -183 },
        --
        scale = { 1, 1 },
        --
        flipX = { false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["64"] =
    {
        -- 暂无资源
        champId = 64,
        hero_name = "yuanshu",
        -- 英雄name
        pic = "yuanshu",
        -- 英雄图片
        x = { 0, -60, 0, -123, -100, 7,459 },
        --
        y = { 0, -183, 0, -85, -220, -75,105 },
        --
        scale = { 1, 1, 1, 90, 110,1,53 },
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["65"] =
    {
        champId = 65,
        hero_name = "lvbu",
        -- 英雄name
        pic = "lvbu",
        -- 英雄图片
        x = { -310, -38, 0, -481, -282, 36 ,240},
        --
        y = { 0, -146, 0, -191, -51, -49,126 },
        --
        scale = { 1, 1, 1, 110, 80 ,1,55},
        --
        flipX = { false, true, false, false, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["66"] =
    {
        -- 暂无资源
        champId = 66,
        hero_name = "zuoci",
        -- 英雄name
        pic = "zuoci",
        -- 英雄图片
        x = { 0, -30, 0, -87, -104, 86 ,393},
        --
        y = { 0, -183, 0, -371, -436, -57 ,-74},
        --
        scale = { 1, 1, 1, 105, 105,1,65 },
        --
        flipX = { false, false, false, false, false , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["67"] =
    {
        -- 暂无资源
        champId = 67,
        hero_name = "shenmiren",
        -- 英雄name
        pic = "shenmiren",
        -- 英雄图片
        x = { -200, -85 },
        --
        y = { 0, -161 },
        --
        scale = { 1, 1 },
        --
        flipX = { false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["68"] =
    {
        -- 暂无资源
        champId = 68,
        hero_name = "shenmiren2",
        -- 英雄name
        pic = "shenmiren2",
        -- 英雄图片
        x = { -190, -44 },
        --
        y = { 0, -195 },
        --
        scale = { 1, 1 },
        --
        flipX = { false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["77"] =
    {
        champId = 77,
        hero_name = "sunbofu",
        -- 英雄name
        pic = "sunbofu",
        -- 英雄图片
        x = { 0, -56, 0, -161, -265, 86 ,393, 357},
        --
        y = { 0, -183, 0, -169, -187, -57 ,-74, -59},
        --
        scale = { 1, 1, 1, 100, 100, 1, 65 , 80},
        --
        flipX = { false, false, true, true, true , false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["75"] =
    {
        champId = 75,
        hero_name = "zhaozilong",
        -- 英雄name
        pic = "zhaozilong",
        -- 英雄图片
        x = { 0, -223, 0, -104, -80, 86, 393, 267, 50},
        --
        y = { 0, -183, 0, -81, -100, -57 ,-74, -130, -50},
        --
        scale = { 1, 1, 1, 92, 100, 1, 65 , 100, 100},
        --
        flipX = { false, false, false, false, false , false, false,false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["76"] =
    {
        champId = 76,
        hero_name = "yueshendiaochan",
        -- 英雄name
        pic = "yueshendiaochan",
        -- 英雄图片
        x = { 0, -204, 0, -136, -40, 86 ,393, 296},
        --
        y = { 0, -183, 0, -171, -185, -57 ,-74, -57},
        --
        scale = { 1, 1, 1, 105, 105,1,65 , 80},
        --
        flipX = { false, false, false, false, false , false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["78"] =
    {
        champId = 79,
        hero_name = "huoshenzhurong",
        -- 英雄name
        pic = "huoshenzhurong",
        -- 英雄图片
        x = { 0, -204, 0, -136, -100, 86 ,393, 350, -0},
        --
        y = { 0, -183, 0, -171, -130, -57 ,-74, -57, -130},
        --
        scale = { 1, 1, 1, 105, 105, 1, 65 , 80, 105},
        --
        flipX = { false, false, false, false, false , false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["79"] =
    {
        champId = 79,
        hero_name = "taishiziyi",
        -- 英雄name
        pic = "taishiziyi",
        -- 英雄图片
        x = { 0, -204, 0, -136, -200, 86 ,393, 296, -20},
        --
        y = { 0, -183, 0, -171, -185, -57 ,-74, -57, -185},
        --
        scale = { 1, 1, 1, 105, 105, 1, 65 , 80, 105},
        --
        flipX = { false, false, false, false, false , false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["80"] =
    {
        champId = 80,
        hero_name = "simazhongda",
        -- 英雄name
        pic = "simazhongda",
        -- 英雄图片
        x = { 0, -204, 0, -136, -80, 86 ,393, 330, 0},
        --
        y = { 0, -183, 0, -171, -250, -57 ,-74, -150, -280},
        --
        scale = { 1, 1, 1, 105, 105, 1, 65 , 80, 105},
        --
        flipX = { false, false, false, false, false , false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
	["81"] =
    {
        champId = 81,
        hero_name = "liubei",
        -- 英雄name
        pic = "liubei",
        -- 英雄图片
        x = { 0, -204, 0, -250, -250, 86 ,393, 120, -150 },
        --
        y = { 0, -183, 0, -171, -250, -57 ,-74, -250, -220 },
        --
        scale = { 1, 1, 1, 75, 75, 1, 75 , 70, 75 },
        --
        flipX = { false, true, false, true, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
	["82"] =
    {
        champId = 82,
        hero_name = "caocao",
        -- 英雄name
        pic = "caocao",
        -- 英雄图片
        x = { -220, -69, 0, -164, -162, 50 ,257},
        --
        y = { 0, -146, 0, -147, -146, -43 ,75},
        --
        scale = { 1, 1, 1, 90, 85,55 ,55},
        --
        flipX = { false, true, false, true, true,false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["83"] =
    {
        champId = 83,
        hero_name = "sunquan",
        -- 英雄name
        pic = "sunquan",
        -- 英雄图片
        x = { -200, -85, 0, -79, -125 ,47,370},
        --
        y = { 0, -161, 0, -30, -90 , -57,66},
        --
        scale = { 1, 1, 1, 80, 85 ,60,60},
        --
        flipX = { false, true, false, true, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
	["85"] =
    {
        champId = 85,
        hero_name = "huatuo",
        -- 英雄name
        pic = "huatuo",
        -- 英雄图片
        x = { 0, -204, 0, -250, -250, 86 ,393, 120, -150},
        --
        y = { 0, -183, 0, -171, -250, -57 ,-74, -250, -220},
        --
        scale = { 1, 1, 1, 75, 75, 1, 75 , 70, 75},
        --
        flipX = { false, false, false, false, false , false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
	["1004"] =
    {
        champId = 1004,
        hero_name = "xiahoudun",
        pic = "xiahoudun",
        x = { -390, 0, 0, 4, -21, 11 ,285},
        y = { 0, -155, 0, -57, -36, -32,110 },
        scale = { 1, 1, 1, 215, 200,1,145 },
        flipX = { false, true, false, true, true, false },
        particle = "",
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },	
    ["1005"] =
    {
        champId = 1005,
        hero_name = "simayi",
        pic = "simayi",
        x = { -20, 18, 0, -113, -110, -4 ,362},
        y = { 0, -142, 0, -96, -99, -33 ,93},
        scale = { 1, 1, 1, 210, 200,1,135 },
        flipX = { false, true, false, true, true, false , false},
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },	
    ["1006"] =
    {
        champId = 1006,
        hero_name = "zhurong",
        -- 英雄name
        pic = "zhurong",
        -- 英雄图片
        x = { -320, -6, 0, -16, -15, 24 ,1},
        --
        y = { 0, -155, 0, -105, -130, -72 ,1},
        --
        scale = { 1, 1, 1, 95, 95 ,1,1},
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },	
	 ["1007"] =
    {
        -- 暂无资源
        champId = 1007,
        hero_name = "xuchu",
        -- 英雄name
        pic = "xuchu",
        -- 英雄图片
        x = { 0, -30, 0, -159 ,-167, 83,350},
        --
        y = { 0, -133, 0, -20 ,-22, 43,125},
        --
        scale = { 1, 1, 1, 100 ,100,70,70},
        --
        flipX = { false, false, false, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
	 ["1008"] =
    {
        -- 暂无资源
        champId = 1008,
        hero_name = "guojia",
        -- 英雄name
        pic = "guojia",
        -- 英雄图片
        x = { 0, -150, 0, -104 ,-95, 19,378},
        --
        y = { 0, -153, 0, -63 ,-77, -54,90},
        --
        scale = { 1, 1, 1, 100 ,100,70,70},
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["1009"] =
    {
        -- 暂无资源
        champId = 1009,
        hero_name = "zuoci",
        -- 英雄name
        pic = "zuoci",
        -- 英雄图片
        x = { 0, -30, 0, -87, -104, 86 ,393},
        --
        y = { 0, -183, 0, -371, -436, -57 ,-74},
        --
        scale = { 1, 1, 1, 105, 105,1,65 },
        --
        flipX = { false, false, false, false, false , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },	
   ["1010"] =
    {
        champId = 1010,
        hero_name = "diaochan",
        -- 英雄name
        pic = "diaochan",
        -- 英雄图片
        x = { -190, -30, 0, -238, -46, 62 ,365},
        x_hw = { -190, -30, 0, -129, -90, 32 ,198},
        --
        y = { 0, -130, 0, -129, -63, -56 ,103},
        y_hw = { 0, -130, 0, -129, -90, -56 ,103},
        --
        scale = { 1, 1, 1, 85, 75,1,55 },
        scale_hw = { 1, 1, 1, 190, 160,1,120 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },	
    ["1011"] =
    {
        -- 暂无资源
        champId = 1011,
        hero_name = "xiahouyuan",
        -- 英雄name
        pic = "xiahouyuan",
        -- 英雄图片
        x = { 0, -30, 0, -251,-136, 92,350 },
        --
        y = { 0, -133, 0, -47 ,-124, -67,64},
        --
        scale = { 1, 1, 1, 90 ,100,70,70},
        --
        flipX = { false, false, false, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["1012"] =
    {
        champId = 1012,
        hero_name = "huangzhong",
        -- 英雄name
        pic = "huangzhong",
        -- 英雄图片
        x = { -440, -130, -13, -541, -283, 26 ,182},
        --
        y = { 0, -122, -142, -95, -53, -40 ,100},
        --
        scale = { 1, 100, 1, 120, 100,1,80 },
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["1013"] =
    {
        champId = 1013,
        hero_name = "huangyueying",
        -- 英雄name
        pic = "huangyueying",
        -- 英雄图片
        x = { -150, -94, 0, -156, -132, 75,123 },
        --
        y = { 0, -193, 0, -58, -32, -50,50 },
        --
        scale = { 1, 1, 1, 90, 85,1,60 },
        --
        flipX = { true, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },	
   ["1014"] =
    {
        -- 暂无资源
        champId = 1014,
        hero_name = "sunshangxiang",
        -- 英雄name
        pic = "sunshangxiang",
        -- 英雄图片
        x = { 0, -91, 0, -277, -458, 18,232 },
        --
        y = { 0, -145, 0, -54, -85, -63,132 },
        --
        scale = { 1, 1, 1, 92, 92 ,1,55},
        --
        flipX = { false, false, false, false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },	
   ["1015"] =
    {
        champId = 1015,
        hero_name = "liubei",
        -- 英雄name
        pic = "liubei",
        -- 英雄图片
        x = { -110, -30, 0, -77, -16, 40,275 },
        --
        y = { 0, -100, 0, -47, -85, -69,52 },
        --
        scale = { 1, 1, 1, 110, 100, 75,75 },
        --
        flipX = { false, true, false, true, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "zhuangyuan",-- 对应原画（副本中用到）
    },
   ["1016"] =
    {
        champId = 1016,
        hero_name = "caocao",
        -- 英雄name
        pic = "caocao",
        -- 英雄图片
        x = { -220, -69, 0, -164, -162, 50 ,257},
        --
        y = { 0, -146, 0, -147, -146, -43 ,75},
        --
        scale = { 1, 1, 1, 90, 85,55 ,55},
        --
        flipX = { false, true, false, true, true,false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
   ["1017"] =
    {
        champId = 1017,
        hero_name = "yuji",
        -- 英雄name
        pic = "yuji",
        -- 英雄图片
        x = { -270, -110, 0, -329, -325, 24,228 },
        --
        y = { 0, -150, 0, -88, -50, -44,98 },
        --
        scale = { 1, 1, 1, 100, 90,1,60 },
        --
        flipX = { false, false, false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },	

   ["1018"] =
    {
        champId = 1018,
        hero_name = "liubei",
        -- 英雄name
        pic = "liubei",
        -- 英雄图片
        x = { -110, -30, 0, -77, -16, 40,275 },
        --
        y = { 0, -100, 0, -47, -85, -69,52 },
        --
        scale = { 1, 1, 1, 110, 100, 75,75 },
        --
        flipX = { false, true, false, true, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "zhuangyuan",-- 对应原画（副本中用到）
    },
   ["1019"] =
    {
        champId = 1019,
        hero_name = "caocao",
        -- 英雄name
        pic = "caocao",
        -- 英雄图片
        x = { -220, -69, 0, -164, -162, 50 ,257},
        --
        y = { 0, -146, 0, -147, -146, -43 ,75},
        --
        scale = { 1, 1, 1, 90, 85,55 ,55},
        --
        flipX = { false, true, false, true, true,false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["1020"] =
    {
        champId = 1020,
        hero_name = "sunquan",
        -- 英雄name
        pic = "sunquan",
        -- 英雄图片
        x = { -200, -85, 0, -79, -125 ,47,370},
        --
        y = { 0, -161, 0, -30, -90 , -57,66},
        --
        scale = { 1, 1, 1, 80, 85 ,60,60},
        --
        flipX = { false, true, false, true, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
	["1021"] =
	{
        -- 暂无资源
        champId = 1021,
        hero_name = "huoshenzhurong",
        -- 英雄name
        pic = "huoshenzhurong",
        -- 英雄图片
        x = { 0, -204, 0, -136, -100, 86 ,393, 350, -0},
        --
        y = { 0, -183, 0, -171, -130, -57 ,-74, -57, -130},
        --
        scale = { 1, 1, 1, 105, 105, 1, 65 , 80, 105},
        --
        flipX = { false, false, false, false, false , false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
	["1022"] =
	{
        -- 暂无资源
        champId = 1022,
        hero_name = "simazhongda",
        -- 英雄name
        pic = "simazhongda",
        -- 英雄图片
        x = { 0, -204, 0, -136, -80, 86 ,393, 330, 0},
        --
        y = { 0, -183, 0, -171, -250, -57 ,-74, -150, -280},
        --
        scale = { 1, 1, 1, 105, 105, 1, 65 , 80, 105},
        --
        flipX = { false, false, false, false, false , false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
	["1023"] =
	{
        -- 暂无资源
        champId = 1023,
        hero_name = "taishiziyi",
        -- 英雄name
        pic = "taishiziyi",
        -- 英雄图片
        x = { 0, -204, 0, -136, -200, 86 ,393, 296, -20},
        --
        y = { 0, -183, 0, -171, -185, -57 ,-74, -57, -185},
        --
        scale = { 1, 1, 1, 105, 105, 1, 65 , 80, 105},
        --
        flipX = { false, false, false, false, false , false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
	["1024"] =
    {
        champId = 1024,
        hero_name = "huatuo",
        -- 英雄name
        pic = "huatuo",
        -- 英雄图片
        x = { 0, -204, 0, -250, -250, 86 ,393, 120, -150},
        --
        y = { 0, -183, 0, -171, -250, -57 ,-74, -250, -220},
        --
        scale = { 1, 1, 1, 75, 75, 1, 75 , 70, 75},
        --
        flipX = { false, false, false, false, false , false, false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["1025"] =
    {
        champId = 1025,
        hero_name = "zhaozilong",
        -- 英雄name
        pic = "zhaozilong",
        -- 英雄图片
        x = { 0, -223, 0, -104, -80, 86, 393, 267, 50},
        --
        y = { 0, -183, 0, -81, -100, -57 ,-74, -130, -50},
        --
        scale = { 1, 1, 1, 92, 100, 1, 65 , 100, 100},
        --
        flipX = { false, false, false, false, false , false, false,false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["1026"] =
    {
        champId = 1026,
        hero_name = "yueshendiaochan",
        -- 英雄name
        pic = "yueshendiaochan",
        -- 英雄图片
        x = { 0, -204, 0, -136, -40, 86 ,393, 296},
        --
        y = { 0, -183, 0, -171, -185, -57 ,-74, -57},
        --
        scale = { 1, 1, 1, 105, 105,1,65 , 80},
        --
        flipX = { false, false, false, false, false , false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["1027"] =
    {
        champId = 1027,
        hero_name = "lvbu",
        -- 英雄name
        pic = "lvbu",
        -- 英雄图片
        x = { -310, -38, 0, -481, -282, 36 ,240},
        --
        y = { 0, -146, 0, -191, -51, -49,126 },
        --
        scale = { 1, 1, 1, 110, 80 ,1,55},
        --
        flipX = { false, true, false, false, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
	["1028"] =
    {
        champId = 1028,
        hero_name = "guanyu",
        -- 英雄name
        pic = "guanyu",
        -- 英雄图片
        x = { -390, -75, 0, -407, -254, 26 ,192},
        --
        y = { 0, -139, 0, -64, -69, -56,103 },
        --
        scale = { 1, 1, 1, 115, 110 ,1,70},
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "zhuangyuan",-- 对应原画（副本中用到）
    },
    ["1029"] =
    {
        champId = 1029,
        hero_name = "sunbofu",
        -- 英雄name
        pic = "sunbofu",
        -- 英雄图片
        x = { 0, -56, 0, -161, -265, 86 ,393, 357},
        --
        y = { 0, -183, 0, -169, -187, -57 ,-74, -59},
        --
        scale = { 1, 1, 1, 100, 100, 1, 65 , 80},
        --
        flipX = { false, false, true, true, true , false, false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["1030"] =
    {
        champId = 1030,
        hero_name = "zhouyu",
        -- 英雄name
        pic = "zhouyu",
        -- 英雄图片
        x = { -190, -60, -190, -113, -100, 16 ,363},
        --
        y = { 0, -124, 0, -139, -167, -21,84 },
        --
        scale = { 1, 100, 1, 100, 100,1,60 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["1031"] =
    {
        champId = 1031,
        hero_name = "zhangfei",
        -- 英雄name
        pic = "zhangfei",
        -- 英雄图片
        x = { 0, -30, 0, -38, -30, 83,468 },
        --
        y = { 0, -183, 0, -71, -78, -57,128 },
        --
        scale = { 1, 1, 1, 85, 85 ,1,50},
        --
        flipX = { false, false, false, false, false, false , false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["1032"] =
    {
        -- 暂无资源
        champId = 1032,
        hero_name = "zhugeliang",
        -- 英雄name
        pic = "zhugeliang",
        -- 英雄图片
        x = { 0, -110, 0, -80, -255, 85,455 },
        --
        y = { 0, -133, 0, -288, -230, -48,-6 },
        --
        scale = { 1, 80, 1, 90, 80 ,1,55},
        --
        flipX = { false, true, false, false, true, false , false},
        --
        particle = "",
        -- 例子效果
        randsound = {1, 2},
        pittura = "",-- 对应原画（副本中用到）
    },
    ["1033"] =
    {
        -- 暂无资源
        champId = 1033,
        hero_name = "zuoci",
        -- 英雄name
        pic = "zuoci",
        -- 英雄图片
        x = { 0, -30, 0, -87, -104, 86 ,393},
        --
        y = { 0, -183, 0, -371, -436, -57 ,-74},
        --
        scale = { 1, 1, 1, 105, 105,1,65 },
        --
        flipX = { false, false, false, false, false , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
	 ["1034"] =
    {
        -- 暂无资源
        champId = 1034,
        hero_name = "xuchu",
        -- 英雄name
        pic = "xuchu",
        -- 英雄图片
        x = { 0, -30, 0, -159 ,-167, 83,350},
        --
        y = { 0, -133, 0, -20 ,-22, 43,125},
        --
        scale = { 1, 1, 1, 100 ,100,70,70},
        --
        flipX = { false, false, false, true, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["1035"] =
    {
        -- 暂无资源
        champId = 1035,
        hero_name = "sunfuren",
        -- 英雄name
        pic = "sunfuren",
        -- 英雄图片
        x = { 0, -223, 0, -104, -80, 86, 393, 267, 50},
        --
        y = { 0, -183, 0, -81, -100, -57 ,-74, -130, -50},
        --
        scale = { 1, 1, 1, 92, 100, 1, 65 , 100, 100},
        --
        flipX = { false, false, false, false, false , false, false,false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["1036"] =
    {
        champId = 1036,
        hero_name = "machao",
        -- 英雄name
        pic = "machao",
        -- 英雄图片
        x = { -340, -84, 0, -495, -533, 36,123 },
        --
        y = { 0, -151, 0, -35, -29, -28 ,131},
        --
        scale = { 1, 1, 1, 200, 200,1,130 },
        --
        flipX = { false, false, false, false, false, false , false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["1037"] =
    {
        champId = 1037,
        hero_name = "dianwei",
        -- 英雄name
        pic = "dianwei",
        -- 英雄图片
        x = { -500, -108, 0, -146, -156, 65 ,149},
        --
        y = { 0, -138, 0, -46, -51, -41 ,105},
        --
        scale = { 1, 1, 1, 110, 100,1,65 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "",-- 对应原画（副本中用到）
    },
    ["1038"] =
    {
        champId = 1038,
        hero_name = "huangyueying",
        -- 英雄name
        pic = "huangyueying",
        -- 英雄图片
        x = { -150, -94, 0, -156, -132, 75,123 },
        --
        y = { 0, -193, 0, -58, -32, -50,50 },
        --
        scale = { 1, 1, 1, 90, 85,1,60 },
        --
        flipX = { true, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["1039"] =
    {
        champId = 1039,
        hero_name = "yuji",
        pic = "yuji",
        x = { -400, 50, 0, -540, -495, 65 ,121},
        y = { 0, -100, 0, -40, -74, -44 ,85},
        scale = { 1, 1, 1, 100, 90,1,60 },
        flipX = { false, true, false, false, false, false, false },
        particle = "",
        randsound = { 1, 2 },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["1040"] =
    {
        champId = 1040,
        hero_name = "huangzhong",
        -- 英雄name
        pic = "huangzhong",
        -- 英雄图片
        x = { -440, -130, -13, -541, -283, 26 ,182},
        --
        y = { 0, -122, -142, -95, -53, -40 ,100},
        --
        scale = { 1, 100, 1, 120, 100,1,80 },
        --
        flipX = { false, true, false, true, true , false, false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["1041"] =
    {
        champId = 1041,
        hero_name = "ganning",
        -- 英雄name
        pic = "ganning",
        -- 英雄图片
        x = { -20, -88, -20, -68, -80, 49 ,412},
        --
        y = { 0, -150, 0, -64, 0, -77,86 },
        --
        scale = { 1, 90, 1, 92, 80,1,55 },
        --
        flipX = { false, true, false, true, true, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["1042"] =
    {
        champId = 1042,
        hero_name = "jiaxu",
        pic = "jiaxu",
        x = { -290, -70, 0, -348, -137, 89,277 },
        y = { 0, -140, 0, -107, -66, -39 ,49},
        scale = { 1, 1, 1, 240, 200 ,1,150},
        flipX = { false, true, false, false, true, false, false },
        particle = "",
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },	
    ["201"] =
    {
        champId = 201,
        hero_name = "daiyanren1",
        -- 英雄name
        pic = "daiyanren1",
        -- 英雄图片
        x = { 130, 130, 130, 0, 0 },
        --
        y = { 0, 0, 0, 0, 0 },
        --
        scale = { 1, 1, 1, 80, 80 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["202"] =
    {
        champId = 202,
        hero_name = "daiyanren2",
        -- 英雄name
        pic = "daiyanren2",
        -- 英雄图片
        x = { -30, -50, 0, 130, 130},
        --
        y = { 0, -125, 0, -330, -330 },
        --
        scale = { 1, 1, 1, 110, 110 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["203"] =
    {
        champId = 203,
        hero_name = "daiyanren3",
        -- 英雄name
        pic = "daiyanren3",
        -- 英雄图片
        x = { 130, 130, 130, 0, 0 },
        --
        y = { 0, 0, 0, 0, 0 },
        --
        scale = { 1, 1, 1, 80, 80 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["204"] =
    {
        champId = 204,
        hero_name = "daiyanren4",
        -- 英雄name
        pic = "daiyanren4",
        -- 英雄图片
        x = { 130, 130, 130, 0, 0 },
        --
        y = { 0, 0, 0, 0, 0 },
        --
        scale = { 1, 1, 1, 80, 80 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["205"] =
    {
        champId = 205,
        hero_name = "daiyanren5",
        -- 英雄name
        pic = "daiyanren5",
        -- 英雄图片
        x = { 130, 130, 130, 0, 0 },
        --
        y = { 0, 0, 0, 0, 0 },
        --
        scale = { 1, 1, 1, 80, 80 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["206"] =
    {
        champId = 206,
        hero_name = "daiyanren6",
        -- 英雄name
        pic = "daiyanren6",
        -- 英雄图片
        x = { 130, 130, 130, -50, -141 },
        --
        y = { 0, 0, 0, -62, -131 },
        --
        scale = { 1, 1, 1, 80, 80 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["207"] =
    {
        champId = 207,
        hero_name = "daiyanren7",
        -- 英雄name
        pic = "daiyanren7",
        -- 英雄图片
        x = { -30, -50, 0, 130, 130 },
        --
        y = { 0, 0, 0, -400, -330 },
        --
        scale = { 1, 1, 1, 100, 110 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["208"] =
    {
        champId = 208,
        hero_name = "daiyanren8",
        -- 英雄name
        pic = "daiyanren8",
        -- 英雄图片
        x = { 130, -50, 0, -50, -141 },
        --
        y = { -10, -125, 0, -62, -131 },
        --
        scale = { 1, 1, 1, 80, 80 },
        --
        flipX = { true, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["209"] =
    {
        champId = 209,
        hero_name = "daiyanren9",
        -- 英雄name
        pic = "daiyanren9",
        -- 英雄图片
        x = { 130, -50, 0, -50, -141 },
        --
        y = { 0, -125, 0, -62, -131 },
        --
        scale = { 1, 1, 1, 80, 80 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["210"] =
    {
        champId = 210,
        hero_name = "daiyanren10",
        -- 英雄name
        pic = "daiyanren10",
        -- 英雄图片
        x = { 130, -50, 0, -50, -141 },
        --
        y = { 0, -125, 0, -62, -131 },
        --
        scale = { 1, 1, 1, 80, 80 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["211"] =
    {
        champId = 211,
        hero_name = "daiyanren11",
        -- 英雄name
        pic = "daiyanren11",
        -- 英雄图片
        x = { -30, -50, 0, 130, -141 },
        --
        y = { 0, -125, 0, -730, -131 },
        --
        scale = { 1, 1, 1, 100, 80 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["212"] =
    {
        champId = 212,
        hero_name = "daiyanren12",
        -- 英雄name
        pic = "daiyanren12",
        -- 英雄图片
        x = { 130, -50, 0, 150, -141 },
        --
        y = { 0, -125, 0, -50, -131 },
        --
        scale = { 1, 1, 1, 90, 80 },
        --
        flipX = { false, false, false, true, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
    ["213"] =
    {
        champId = 213,
        hero_name = "daiyanren13",
        -- 英雄name
        pic = "daiyanren13",
        -- 英雄图片
        x = { 130, -50, 0, -50, -141 },
        --
        y = { 0, -125, 0, -62, -131 },
        --
        scale = { 1, 1, 1, 80, 80 },
        --
        flipX = { false, false, false, false, false },
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "gongdian",-- 对应原画（副本中用到）
    },
}

---------------------------------------------------------------------------------
HeroConfig.preHero = -1
HeroConfig.SoundDuration = 30
HeroConfig.SoundTimer = nil

function HeroConfig.IsHeroDataExist(champId, target)
    champId = HeroConfig.CheckChampId(champId)
    if heroData[tostring(champId)] then
        return true
    else
        return false
    end
end

function HeroConfig.GetName(champId, target)
    champId = HeroConfig.CheckChampId(champId)
    assert(heroData[tostring(champId)], "英雄数据不存在" .. champId)
    local data = heroData[tostring(champId)]
    return data.hero_name
end

function HeroConfig.GetPos(champId, target)
    champId = HeroConfig.CheckChampId(champId)
    assert(heroData[tostring(champId)], "英雄数据不存在" .. champId)
    target = target or HeroConfig.TARGET.DEFAULT
    local data = heroData[tostring(champId)]
    if false == ProductLine.UseSexGirl then
        return cc.p(data.x[target] or 0, data.y[target] or 0)
    else
        if ProductLine.UseNation == "Japan" and data.x_jp and data.y_jp then
            return cc.p(data.x_jp[target] or 0, data.x_jp[target] or 0)
        else
            if data.x_hw and data.y_hw then
                return cc.p(data.x_hw[target] or 0, data.y_hw[target] or 0)
            else
                return cc.p(data.x[target] or 0, data.y[target] or 0)
            end
        end
    end
end

function HeroConfig.GetPic(champId, target)
    champId = HeroConfig.CheckChampId(champId)
    assert(heroData[tostring(champId)], "英雄数据不存在" .. champId)
    target = target or HeroConfig.TARGET.DEFAULT
    local data = heroData[tostring(champId)]
    return "Data/Art/Frame/pic/hero/" .. HeroConfig.GetName(champId, target) .. ".png"
end

function HeroConfig.GetScale(champId, target)
    champId = HeroConfig.CheckChampId(champId)
    assert(heroData[tostring(champId)], "英雄数据不存在" .. champId)
    target = target or HeroConfig.TARGET.DEFAULT
    local data = heroData[tostring(champId)]
    if false == ProductLine.UseSexGirl then
        return data.scale[target] or 1
    else
        if ProductLine.UseNation == "Japan" and data.scale_jp then
            return data.scale_jp[target] or 1
        else
            if data.scale_hw then
                return data.scale_hw[target] or 1
            else
                return data.scale[target] or 1
            end
        end
    end
end

function HeroConfig.GetFlipX(champId, target)
    champId = HeroConfig.CheckChampId(champId)
    assert(heroData[tostring(champId)], "英雄数据不存在" .. champId)
    target = target or HeroConfig.TARGET.DEFAULT
    local data = heroData[tostring(champId)]
    return data.flipX[target] or false
end

function HeroConfig.GetParticle(champId, target)
    champId = HeroConfig.CheckChampId(champId)
    assert(heroData[tostring(champId)], "英雄数据不存在" .. champId)
    target = target or HeroConfig.TARGET.DEFAULT
    local data = heroData[tostring(champId)]
    return data.particle
end

function HeroConfig.GetHeroRandSound(champId, target)
    champId = HeroConfig.CheckChampId(champId)
    assert(heroData[tostring(champId)], "英雄数据不存在" .. champId)
    target = target or HeroConfig.TARGET.DEFAULT
    local data = heroData[tostring(champId)]
    local sound = data.hero_name .. "-yangcheng"
    if #(data.randsound) ~= 0 then
        local num = math.random(#(data.randsound))
        sound = sound .. num
    end
    return sound
end

function HeroConfig.GetHeroPittura(key, isName)
    if isName then
        for _, info in pairs(heroData) do
            if info.hero_name == key then
                return info.pittura
            end
        end
    else
        local data = heroData[tostring(key)]
        return data.pittura
    end
end

function HeroConfig.GetHeroDataByID(champId)
    champId = HeroConfig.CheckChampId(champId)
    assert(heroData[tostring(champId)], "英雄数据不存在" .. champId)
    return heroData[tostring(champId)]
end

function HeroConfig.GetAllHeroId()
    return table.keys(heroData)
end

-- 获取排除红将之外的英雄id列表
function HeroConfig.GetExclueRedHeroId()
    local keys = { }
    for k, v in pairs(heroData) do
        if tonumber(k) <= 44 then
            keys[#keys + 1] = k
        end
    end
    return keys
end

function HeroConfig.GetHeroInfoByName(name)
    for champ_id, info in pairs(heroData) do
        if info.hero_name == name then
            return champ_id
        end
    end
    return -1
end

function HeroConfig.GetHeroInfoByPic(pic)
    for champ_id, info in pairs(heroData) do
        if info.pic == pic then
            return champ_id
        end
    end
    return -1
end

-- 单播放声音时，退出页面需要调用HeroConfig.ResetHeroConfig()关闭声音
function HeroConfig.UpdateHeroPic(node, key, isName, playsound, target, panel)
    if nil == playsound then playsound = false end
    target = target or HeroConfig.TARGET.DEFAULT
    local champId = -1
    if isName then
        champId = HeroConfig.GetHeroInfoByName(key)
    else
        champId = key
    end
    if champId == -1 then return end
    local hero_pic = node
    hero_pic:Show()
    local heroData = HeroConfig.GetHeroDataByID(champId)
    hero_pic:SetImage(heroData.pic)
    local o_pos = hero_pic:GetLocalPos()
    local pos = HeroConfig.GetPos(champId)
    local x, y, scale = 0, 0, 1
    if false == ProductLine.UseSexGirl then
        x = heroData.x[target]
        y = heroData.y[target]
        scale = heroData.scale[target]
    else
        if ProductLine.UseNation == "Japan" then
            if heroData.x_jp and heroData.y_jp then
                x = heroData.x_jp[target]
                y = heroData.y_jp[target]
                scale = heroData.scale_jp[target]
            elseif heroData.x_hw and heroData.y_hw then
                x = heroData.x_hw[target]
                y = heroData.y_hw[target]
                scale = heroData.scale_hw[target]
            else
                x = heroData.x[target]
                y = heroData.y[target]
                scale = heroData.scale[target]
            end
        else
            x = heroData.x_hw and heroData.x_hw[target] or heroData.x[target]
            y = heroData.y_hw and heroData.y_hw[target] or heroData.y[target]
            scale = heroData.scale_hw and heroData.scale_hw[target] or heroData.scale[target]
        end
    end
    hero_pic:SetLocalPos(cc.pAdd(o_pos, cc.p(x, y)))
    hero_pic:SetLocalScale(scale)
    if heroData.flipX[target] then
        hero_pic:SetLocalScale(cc.p(- scale, scale))
        hero_pic:SetLocalPos(cc.p(hero_pic:GetImage():GetArea().w * scale + x + o_pos.x, y + o_pos.y))
    end
    if particle ~= "" then
    end

    -- 使用新卡牌加载
    if panel then
        UIPic.SetPic(panel, PicType.hero, heroData.hero_name, cc.p(0, 0), heroData.flipX[target])
    end

    if playsound then
        HeroConfig.PlayHeroTalk(champId)
    end
end

function HeroConfig.PlayHeroTalk(champId)
    champId = HeroConfig.CheckChampId(champId)
    if HeroConfig.preHero ~= -1 then
        if HeroConfig.SoundTimer then
            wolf.TimerMgr:GetInstance():RemoveTimer(HeroConfig.SoundTimer)
            HeroConfig.SoundTimer = nil
        end
        local pre_sound = HeroConfig.GetHeroRandSound(HeroConfig.preHero)
        AudioMgr.StopSound(pre_sound)
    end
    local function OnDelay()
        HeroConfig.preHero = champId
        HeroConfig.PlaySound(champId)
    end
    if not HeroConfig.SoundTimer then
        HeroConfig.SoundTimer = wolf.TimerMgr:GetInstance():CreateTimer(OnDelay, HeroConfig.SoundDuration, false)
    end
    OnDelay()
end

function HeroConfig.PlaySound(champId)
    champId = HeroConfig.CheckChampId(champId)
    local sound = HeroConfig.GetHeroRandSound(champId)
    AudioMgr.PlaySound(sound)
end

function HeroConfig.ResetHeroConfig()
    if HeroConfig.preHero ~= -1 then
        local pre_sound = HeroConfig.GetHeroRandSound(HeroConfig.preHero)
        AudioMgr.StopSound(pre_sound)
        HeroConfig.preHero = -1
    end
    if HeroConfig.SoundTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(HeroConfig.SoundTimer)
        HeroConfig.SoundTimer = nil
    end
end

function HeroConfig.CheckChampId( champId )
    local new_heros = Config.GetData("hero_evolution")
    local _o_id = champId
    for i=1,#new_heros do
        local new_hero = new_heros[i]
        if new_hero.new_id == tostring(champId) then
            champId = new_hero.champ_id
            break
        end
    end

    if champId ~= _o_id then
        champId = HeroConfig.CheckChampId(champId)
    end
    return champId
end

function HeroConfig.IsExistTarget(champId, target)
    champId = HeroConfig.CheckChampId(champId)
    assert(heroData[tostring(champId)], "英雄数据不存在" .. champId)
    local data = heroData[tostring(champId)]
     if not data.x[target] and not data.y[target] then
        return false
     end
     return true
end
