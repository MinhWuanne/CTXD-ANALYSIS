ChariotConfig = ChariotConfig or { }

ChariotConfig.TARGET = { DEFAULT = 1, HEROFATE = 2, Recharge = 3, Creature = 4, Card = 5, }

local chariotData = {
    ["5520"] = 
    {
        -- 英雄ID
        id = 5520,
        name = "zixingjushou",
        -- 英雄name
        pic = "zixingjushou",
        -- 英雄图片
        x = { 626 },
        -- x坐标
        y = { 300},
        -- y坐标
        scale = { 1 },
        -- 缩放比例
        flipX = { false },
        -- X轴翻转
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["5523"] = 
    {
        -- 虎车
        -- 英雄ID
        id = 5523,
        name = "bawangmenghu",
        -- 英雄name
        pic = "bawangmenghu",
        -- 英雄图片
        x = { 626 },
        -- x坐标
        y = { 300},
        -- y坐标
        scale = { 1 },
        -- 缩放比例
        flipX = { false },
        -- X轴翻转
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["5524"] = 
    {
        -- 羊车
        -- 英雄ID
        id = 5524,
        name = "hanxuezhanyang",
        -- 英雄name
        pic = "hanxuezhanyang",
        -- 英雄图片
        x = { 626 },
        -- x坐标
        y = { 300},
        -- y坐标
        scale = { 1 },
        -- 缩放比例
        flipX = { false },
        -- X轴翻转
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["5100"] =
    {
        -- 英雄ID
        id = 5100,
        name = "liaowangta",
        -- 英雄name
        pic = "liaowangta",
        -- 英雄图片
        x = { 626 },
        -- x坐标
        y = { 375},
        -- y坐标
        scale = { 1 },
        -- 缩放比例
        flipX = { false },
        -- X轴翻转
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["5101"] =
    {
        id = 5101,
        name = "huowuche",
        pic = "huowuche",
        x = { 581},
        y = { 353},
        scale = { 1 },
        flipX = { false },
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["5102"] =
    {
        id = 5102,
        name = "gongchengyunti",
        pic = "gongchengyunti",
        x = { 617},
        y = { 369},
        scale = { 1 },
        flipX = { false },
        particle = "",
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["5103"] =
    {
        id = 4,
        name = "muniuliuma",
        pic = "muniuliuma",
        x = { 610 },
        y = { 353 },
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["5104"] =
    {
        id = 5,
        name = "xuanwuchongche",
        pic = "xuanwuchongche",
        x = { 621},
        y = { 325 },
        scale = { 1},
        flipX = { false },
        particle = "",
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },
    ["5105"] =
    {
        id = 6,
        name = "menghuosuanni",
        pic = "menghuosuanni",
        x = { 636},
        y = { 323},
        scale = { 1 },
        flipX = { false },
        particle = "",
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["5106"] =
    {
        id = 7,
        name = "zhanzhengjushou",
        pic = "zhanzhengjushou",
        x = { 609},
        y = { 340},
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["5107"] =
    {
        id = 8,
        name = "jitieliannu",
        pic = "jitieliannu",
         x = { 664},
        y = { 370},
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["5108"] =
    {
        id = 9,
        name = "miejuelongpao",
        -- 英雄name
        pic = "miejuelongpao",
        -- 英雄图片
        x = {645},
        y = {392},
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "liangjunduizhi",-- 对应原画（副本中用到）
    },
    ["5109"] =
    {
        id = 10,
        name = "pilifeishi",
        -- 英雄name
        pic = "pilifeishi",
        -- 英雄图片
        x = { 667},
        y = { 369},
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["5110"] =
    {
        id = 11,
        name = "nanmanjuxie",
        -- 英雄name
        pic = "nanmanjuxie",
        -- 英雄图片
         x = { 609},
        y = { 340},
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["5111"] =
    {
        id = 12,
        name = "xuanjiazhanlang",
        -- 英雄name
        pic = "xuanjiazhanlang",
        -- 英雄图片
        -- 英雄图片
         x = { 609},
        y = { 340},
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["5112"] =
    {
        id = 13,
        name = "tiedundaoche",
        -- 英雄name
        pic = "tiedundaoche",
        -- 英雄图片
        x = { 615},
        --
        y = { 289},
        --
        scale = { 1},
        --
        flipX = { false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
    ["5113"] =
    {
        id = 14,
        name = "xianluojuxiang",
        -- 英雄name
        pic = "xianluojuxiang",
        -- 英雄图片
        x = { 592 },
        --
        y = { 334},
        --
        scale = { 1 },
        --
        flipX = { false},
        --
        particle = "",
        -- 例子效果
        randsound = { },
        pittura = "jitanshifa",-- 对应原画（副本中用到）
    },
    ["5114"] =
    {
        id = 15,
        name = "kongmingfeiting",
        -- 英雄name
        pic = "kongmingfeiting",
        -- 英雄图片
         -- 英雄图片
        x = { 622},
        y = { 395},
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "qingong",-- 对应原画（副本中用到）
    },
    ["5115"] =
    {
        id = 16,
        name = "nanmanjuxie",
        -- 英雄name
        pic = "nanmanjuxie",
        -- 英雄图片
         x = { 609},
        y = { 340},
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "shiji",-- 对应原画（副本中用到）
    },
    ["5116"] =
    {
        id = 17,
        name = "xuanjiazhanlang",
        -- 英雄name
        pic = "xuanjiazhanlang",
        -- 英雄图片
         x = { 609},
        y = { 340},
        scale = { 1},
        flipX = { false},
        particle = "",
        randsound = { },
        pittura = "shuizhan",-- 对应原画（副本中用到）
    },
}
---------------------------------------------------------------------------------
ChariotConfig.preHero = -1
ChariotConfig.SoundDuration = 30
ChariotConfig.SoundTimer = nil


function ChariotConfig.IschariotDataExist(id, target)
    if chariotData[tostring(id)] then
        return true
    else
        return false
    end
end

function ChariotConfig.GetChariotIdByPic( pic )
    if type(pic) ~= "string" then
        return
    end
    local id = nil 
    for k,info in pairs(chariotData) do
        if info.pic == pic then
            id = k
            break
        end
    end
    return id
end

function ChariotConfig.GetName(id, target)
    assert(chariotData[tostring(id)], "战车数据不存在" .. id)
    local data = chariotData[tostring(id)]
    return data.name
end

function ChariotConfig.GetPos(id, target)
    assert(chariotData[tostring(id)], "战车数据不存在" .. id)
    target = target or ChariotConfig.TARGET.DEFAULT
    local data = chariotData[tostring(id)]
    return cc.p(data.x[target] or 0, data.y[target] or 0)
end

function ChariotConfig.GetPic(id, target)
    assert(chariotData[tostring(id)], "战车数据不存在" .. id)
    target = target or ChariotConfig.TARGET.DEFAULT
    local data = chariotData[tostring(id)]
    return "Data/Art/Frame/pic/hero/" .. ChariotConfig.GetName(id, target) .. ".png"
end

function ChariotConfig.GetScale(id, target)
    assert(chariotData[tostring(id)], "战车数据不存在" .. id)
    target = target or ChariotConfig.TARGET.DEFAULT
    local data = chariotData[tostring(id)]
    return data.scale[target] or 1
end

function ChariotConfig.GetFlipX(id, target)
    assert(chariotData[tostring(id)], "战车数据不存在" .. id)
    target = target or ChariotConfig.TARGET.DEFAULT
    local data = chariotData[tostring(id)]
    return data.flipX[target] or false
end

function ChariotConfig.GetParticle(id, target)
    assert(chariotData[tostring(id)], "战车数据不存在" .. id)
    target = target or ChariotConfig.TARGET.DEFAULT
    local data = chariotData[tostring(id)]
    return data.particle
end

function ChariotConfig.GetHeroRandSound(id, target)
    assert(chariotData[tostring(id)], "战车数据不存在" .. id)
    target = target or ChariotConfig.TARGET.DEFAULT
    local data = chariotData[tostring(id)]
    local sound = data.name .. "-yangcheng"
    if #(data.randsound) ~= 0 then
        local num = math.random(#(data.randsound))
        sound = sound .. num
    end
    return sound
end

function ChariotConfig.GetHeroPittura(key, isName)
    if isName then
        for _, info in pairs(chariotData) do
            if info.name == key then
                return info.pittura
            end
        end
    else
        local data = chariotData[tostring(key)]
        return data.pittura
    end
end

function ChariotConfig.GetchariotDataByID(id)
    assert(chariotData[tostring(id)], "战车数据不存在" .. id)
    return chariotData[tostring(id)]
end

function ChariotConfig.GetAllHeroId()
    return table.keys(chariotData)
end

-- 获取排除红将之外的英雄id列表
function ChariotConfig.GetExclueRedHeroId()
    local keys = { }
    for k, v in pairs(chariotData) do
        if tonumber(k) <= 44 then
            keys[#keys + 1] = k
        end
    end
    return keys
end

function ChariotConfig.GetHeroInfoByName(name)
    for champ_id, info in pairs(chariotData) do
        if info.name == name then
            return champ_id
        end
    end
    return -1
end

function ChariotConfig.GetHeroInfoByPic(pic)
    for champ_id, info in pairs(chariotData) do
        if info.pic == pic then
            return champ_id
        end
    end
    return -1
end

-- 单播放声音时，退出页面需要调用ChariotConfig.ResetChariotConfig()关闭声音
function ChariotConfig.UpdateHeroPic(node, key, isName, playsound, target, panel)
    if nil == playsound then playsound = false end
    target = target or ChariotConfig.TARGET.DEFAULT
    local id = nil
    if isName then
        id = ChariotConfig.GetHeroInfoByName(key)
    else
        id = key
    end
    if id == -1 then return end
    local hero_pic = node
    hero_pic:Show()
    local chariotData = ChariotConfig.GetchariotDataByID(id)
    hero_pic:SetImageInfo(chariotData.pic)
    local o_pos = hero_pic:GetLocalPos()
    hero_pic:SetLocalPos(cc.pAdd(cc.p(0,0), cc.p(chariotData.x[target], chariotData.y[target])))
    hero_pic:SetLocalScale(chariotData.scale[target])
    if chariotData.flipX[target] then
        hero_pic:SetLocalScale(cc.p(- chariotData.scale[target], chariotData.scale[target]))
        hero_pic:SetLocalPos(cc.p(hero_pic:GetImage():GetArea().w * chariotData.scale[target] + chariotData.x[target] + o_pos.x, chariotData.y[target] + o_pos.y))
    end
    if particle ~= "" then
    end

    -- 使用新卡牌加载
    if panel then
        UIPic.SetPic(panel, PicType.hero, chariotData.name, cc.p(0, 0), chariotData.flipX[target])
    end

    if playsound then
        ChariotConfig.PlayHeroTalk(id)
    end
end

function ChariotConfig.PlayHeroTalk(id)
    if ChariotConfig.preHero ~= -1 then
        if ChariotConfig.SoundTimer then
            wolf.TimerMgr:GetInstance():RemoveTimer(ChariotConfig.SoundTimer)
            ChariotConfig.SoundTimer = nil
        end
        local pre_sound = ChariotConfig.GetHeroRandSound(ChariotConfig.preHero)
        AudioMgr.StopSound(pre_sound)
    end
    local function OnDelay()
        ChariotConfig.preHero = id
        ChariotConfig.PlaySound(id)
    end
    if not ChariotConfig.SoundTimer then
        ChariotConfig.SoundTimer = wolf.TimerMgr:GetInstance():CreateTimer(OnDelay, ChariotConfig.SoundDuration, false)
    end
    OnDelay()
end

function ChariotConfig.PlaySound(id)
    local sound = ChariotConfig.GetHeroRandSound(id)
    AudioMgr.PlaySound(sound)
end

function ChariotConfig.ResetChariotConfig()
    if ChariotConfig.preHero ~= -1 then
        local pre_sound = ChariotConfig.GetHeroRandSound(ChariotConfig.preHero)
        AudioMgr.StopSound(pre_sound)
        ChariotConfig.preHero = -1
    end
    if ChariotConfig.SoundTimer then
        wolf.TimerMgr:GetInstance():RemoveTimer(ChariotConfig.SoundTimer)
        ChariotConfig.SoundTimer = nil
    end
end
