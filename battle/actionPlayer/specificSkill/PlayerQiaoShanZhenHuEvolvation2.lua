local PlayerQiaoShanZhenHuEvolvation2 = class("PlayerQiaoShanZhenHuEvolvation2", BattleCls.CPlayerXuChuSkill)

function PlayerQiaoShanZhenHuEvolvation2:OnInfoEvent_(eventName, params, callback)
    if "EVOLVE" == eventName then
        self:Evolve_(callback)
    elseif "ROTATE_LIGHT_WAVE" == eventName then
        self:RotateLightWave_(params["sender"], callback)
    else
        BattleCls.CPlayerXuChuSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerQiaoShanZhenHuEvolvation2:Evolve_(callback)
    local function IsEvolveAct(act)
        if  BattleConstants.ActType.MODIFY_BUFF == act.type and
            act.srcTroop == self.act.srcTroop and not act.started
        then
            for _, buffCmd in pairs(act.buff.buffCmds) do
                if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.EVOLVATION == buffCmd.status then
                    return true
                end
            end
        end

        return false
    end

    self:PlayChildActs_(self.act:SearchActChildren(function(act)
        return IsEvolveAct(act)
    end), callback)
end

function PlayerQiaoShanZhenHuEvolvation2:RotateLightWave_(lightWave, callback)
    local from = BattleStage.CalcPosPerspective(lightWave:GetWorldPosSandbox(), lightWave:GetWorldHeight())

    local to, delta
    if BattleConstants.Side.ATT == self.side then
        to = BattleStage.CalcPosPerspective(cc.pAdd(lightWave:GetWorldPosSandbox(), cc.p(0, 100)), lightWave:GetWorldHeight())
        delta = 15
    elseif BattleConstants.Side.DEF == self.side then
        to = BattleStage.CalcPosPerspective(cc.pAdd(lightWave:GetWorldPosSandbox(), cc.p(0, -100)), lightWave:GetWorldHeight())
        delta = -15
    end
    local theta = - math.atan2(to.y - from.y, to.x - from.x) / math.pi * 180    

    lightWave:GetNodeBattlefield():SetLocalRotate(theta - delta)
    local rotate = wolf.DoRotateTo:Create(0.6, theta + delta)
    if nil ~= callback then
        rotate:AddEventLua(Evt.Evt_Core_DoAction_Over, callback)
    end
    lightWave:GetNodeBattlefield():RunAction(rotate)
end

return PlayerQiaoShanZhenHuEvolvation2