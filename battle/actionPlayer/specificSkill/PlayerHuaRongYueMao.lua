local PlayerHuaRongYueMao = class("PlayerHuaRongYueMao", BattleCls.CPlayerCommonSkill)

function PlayerHuaRongYueMao:OnInfoEvent_(eventName, params, callback)
    if "CREATE_MOON" == eventName then
        self:CreateMoon_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerHuaRongYueMao:CreateMoon_(callback)    
    DelayCallMgr.DelayCall(function()
        local moonEffect = BattleHelper.CreateNodeByConfig(self.skillInfo.moon, false)
        BattleStage.AddNodeToSky(moonEffect, true)
        BattleHelper.PlayNodeCreatedByConfig(moonEffect, nil, nil, function()
            BattleStage.RemoveNodeFromSky(moonEffect, true)
        end)

        if nil ~= callback then callback() end
    end, 0)
end

return PlayerHuaRongYueMao
