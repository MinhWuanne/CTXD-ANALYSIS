local BattleBuff = class("BattleBuff")

function BattleBuff:Init(data)
    self.id = data.type
    self.stack = data.stack

    local config = BattleMgr.BattleBuffsConfig[tostring(self.id)]

    self.name = config.name
    self.pic = config.pic
    self.intro = config.intro

    self.isDeBuff = "1" == config.debuff and true or false
end

return BattleBuff