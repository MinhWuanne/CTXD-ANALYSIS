local PlayerYunTaiShenJiang = class("PlayerYunTaiShenJiang", BattleCls.CPlayerCommonSkill)

function PlayerYunTaiShenJiang:OnInfoEvent_(eventName, params, callback)
    if "RELEASE_HORSES" == eventName then
        self:ReleaseHorses_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerYunTaiShenJiang:ReleaseHorses_(callback)
    local funcs = {}
    local funcChain = FuncChainMgr.GetFuncChain()

    for x = -300, 300, 150 do
        for i = 1, 2 do
            table.insert(funcs, {function(callback)
                DelayCallMgr.DelayCall(function()
                    self:ReleaseOneHorse_(cc.p(
                        x + math.random(-20, 20),
                        math.random(-50, 50) + self.hero:GetWorldPosSandbox().y))

                    if nil ~= callback then callback() end
                end, math.random() * 1.2)
            end})
        end
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerYunTaiShenJiang:ReleaseOneHorse_(pos, callback)
    local horse = BattleCls.CDispYunTaiShenJiangHorse.new()
    horse:Init(self.side)
    horse:Hide()
    BattleStage.AddNodeToUnitLayer(horse, true)
    horse:SetPosSandbox(pos)
    horse:Show()
    horse:MoveForwardAndHide(800, function()
        BattleStage.RemoveNodeFromUnitLayer(horse, true)
    end)
end

return PlayerYunTaiShenJiang