local PlayerBaiZhanXiongShi = class("PlayerBaiZhanXiongShi", BattleCls.CPlayerCommonSkill)

function PlayerBaiZhanXiongShi:OnInfoEvent_(eventName, params, callback)
    if "RELEASE_LIONS" == eventName then
        self:ReleaseLions_(callback)
    elseif "RELEASE_EAGLES" == eventName then  
        self:ReleaseEagles_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerBaiZhanXiongShi:ReleaseLions_(callback)
    local funcs = {}
    local funcChain = FuncChainMgr.GetFuncChain()

    local lionConfig
    if BattleConstants.Side.ATT == self.side then
        lionConfig = self.skillInfo.lionAtt
    elseif BattleConstants.Side.DEF == self.side then
        lionConfig = self.skillInfo.lionDef
    end

    for x = -250, 250, 50 do
        table.insert(funcs, {function(callback)
            DelayCallMgr.DelayCall(function()
                local y = math.random(-50, 50) + self.hero:GetWorldPosSandbox().y
                local lionEffect = BattleHelper.CreateNodeByConfig(lionConfig, self.side)
                BattleStage.AddNodeToUnitLayer(lionEffect, true)
                lionEffect:SetPosSandbox(cc.p(x, y))
                BattleHelper.PlayNodeCreatedByConfig(lionEffect, nil, nil, function()
                    BattleStage.RemoveNodeFromUnitLayer(lionEffect, true)
                end)

                if nil ~= callback then callback() end
            end, math.random() * 0.8)
        end})
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerBaiZhanXiongShi:ReleaseEagles_(callback)
    local funcs = {}
    local funcChain = FuncChainMgr.GetFuncChain()

    local eagleConfig, deltaY
    if BattleConstants.Side.ATT == self.side then
        eagleConfig = self.skillInfo.eagleAtt
        deltaY = 0
    elseif BattleConstants.Side.DEF == self.side then
        eagleConfig = self.skillInfo.eagleDef
        deltaY = -0
    end

    for x = -250, 250, 125 do
        table.insert(funcs, {function(callback)
            DelayCallMgr.DelayCall(function()
                local y = math.random(-50, 50) + self.hero:GetWorldPosSandbox().y + deltaY
                local eagleEffect = BattleHelper.CreateNodeByConfig(eagleConfig, self.side)
                BattleStage.AddNodeToSky(eagleEffect, true)
                eagleEffect:SetPosSandbox(cc.p(x, y))
                BattleHelper.PlayNodeCreatedByConfig(eagleEffect, nil, nil, function()
                    BattleStage.RemoveNodeFromSky(eagleEffect, true)
                end)

                if nil ~= callback then callback() end
            end, math.random() * 0.8)
        end})
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

return PlayerBaiZhanXiongShi