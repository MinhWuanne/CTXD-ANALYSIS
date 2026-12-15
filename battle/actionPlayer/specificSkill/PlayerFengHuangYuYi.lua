local PlayerFengHuangYuYi = class("PlayerFengHuangYuYi", BattleCls.CPlayerCommonSkill)

function PlayerFengHuangYuYi:OnInfoEvent_(eventName, params, callback)
    if "ENHANCE_BUFF" == eventName then
        self:EnhanceBuff_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerFengHuangYuYi:EnhanceBuff_(callback)
    local HP_PERCENT = 10
    local ENHANCE_PERCENT = 10
    local unitHP = math.round(self.troopEntity:GetData().hpMax * HP_PERCENT / 100)
    local scale
    if self.troopEntity:GetData().hp <= 0 then
        scale = 100 / ENHANCE_PERCENT
    else
        scale = math.floor((self.troopEntity:GetData().hp + self.act.parentAct.damage) / unitHP) - math.floor(self.troopEntity:GetData().hp / unitHP)
    end
    if scale > 0 then
        local showTextNodeOnHero = self.troopDisplay.showTextNodeOnHero
        self.troopDisplay.showTextNodeOnHero = true
        local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.LABEL)
        textNode:Show(self.troopDisplay:GetShowTextPos(), string.format(wolf.TranslateMgr:GetInstance():GetText("battle_phoenix_plumage_enhanced"), ENHANCE_PERCENT * scale), "new_zhandou_shuxing1", 2, self.troopDisplay:GetShowTextOwner())
        self.troopDisplay.showTextNodeOnHero = showTextNodeOnHero
    
        if nil ~= callback then
            DelayCallMgr.DelayCall(callback, 0.3)
        end
    
    else
        if nil ~= callback then callback() end
    end
end

return PlayerFengHuangYuYi