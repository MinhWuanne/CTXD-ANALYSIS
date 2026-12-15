local DispYunTaiShenJiangHorse = class("DispYunTaiShenJiangHorse", BattleCls.CBattlefieldDisplay, BattleCls.CBattlefieldDisplayEffectExtend)

function DispYunTaiShenJiangHorse:Init(side)
    BattleCls.CBattlefieldDisplay.Init(self, nil)

    self.effectConfig = SkillEffectTable.skill[BattleConstants.SkillId.YUN_TAI_SHEN_JIANG].horse
    self.side = side

    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(self.effectConfig.node.file)
    if BattleConstants.Side.ATT == self.side then
        node:SetDragonBones(self.effectConfig.node.attRes)
    elseif BattleConstants.Side.DEF == self.side then
        node:SetDragonBones(self.effectConfig.node.defRes)
    end

    self.horseNode = BattleCls.CBattlefieldDisplay.new()
    self.horseNode:Init(node, "horse")

    local scale = 1 / (ResScaleTable[self.effectConfig.node.file] or 1)
    self.horseNode:SetScaleSandbox(cc.p(scale, scale))

    self:AddChild(self.horseNode)

    node:Play()

    BattleCls.CBattlefieldDisplayEffectExtend.Init(self, self.horseNode, true)
end

function DispYunTaiShenJiangHorse:Dispose()
    self:RemoveChild(self.horseNode)
    self.horseNode:Dispose()
    self.horseNode = nil

    self.effectConfig = nil
    self.side = nil

    BattleCls.CBattlefieldDisplayEffectExtend.Dispose(self)
    BattleCls.CBattlefieldDisplay.Dispose(self)
end

function DispYunTaiShenJiangHorse:Update(delta)
    BattleCls.CBattlefieldDisplay.Update(self, delta)
    BattleCls.CBattlefieldDisplayEffectExtend.Update(self, delta)
end

function DispYunTaiShenJiangHorse:Show()
    BattleCls.CBattlefieldDisplay.Show(self)
    BattleCls.CBattlefieldDisplayEffectExtend.Show(self)

    self:PlayEffectsByConfig(self.effectConfig.show)
end

function DispYunTaiShenJiangHorse:Hide()
    BattleCls.CBattlefieldDisplay.Hide(self)
    BattleCls.CBattlefieldDisplayEffectExtend.Hide(self)
end

function DispYunTaiShenJiangHorse:DarkenByModal(darkValue, duration)
    BattleCls.CBattlefieldDisplay.DarkenByModal(self, darkValue, duration)
    BattleCls.CBattlefieldDisplayEffectExtend.DarkenByModal(self, darkValue, duration)
end

function DispYunTaiShenJiangHorse:LightByModal(duration)
    BattleCls.CBattlefieldDisplay.LightByModal(self, duration)
    BattleCls.CBattlefieldDisplayEffectExtend.LightByModal(self, duration)
end

function DispYunTaiShenJiangHorse:FadeIn(duration, callback)
    BattleCls.CBattlefieldDisplay.FadeIn(self, duration, callback)
    BattleCls.CBattlefieldDisplayEffectExtend.FadeIn(self, duration)
end

function DispYunTaiShenJiangHorse:FadeOut(duration, callback)
    BattleCls.CBattlefieldDisplay.FadeOut(self, duration, callback)
    BattleCls.CBattlefieldDisplayEffectExtend.FadeOut(self, duration)
end

function DispYunTaiShenJiangHorse:MoveForwardAndHide(distance, callback)
    local duration = distance / 450
    local HIDE_DURATION = 0.5
    local SHAKE_SCREEN_DELAY = 0.2
    if duration < HIDE_DURATION then duration = HIDE_DURATION end

    local targetPos = self:GetPosSandbox()
    if BattleConstants.Side.ATT == self.side then
        targetPos.y = targetPos.y + distance
    elseif BattleConstants.Side.DEF == self.side then
        targetPos.y = targetPos.y - distance
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self:MoveInSandbox(targetPos, duration, nil, nil, callback)

            for i = 1, math.floor(duration / SHAKE_SCREEN_DELAY) do
                DelayCallMgr.DelayCall(function()
                    BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.MIDDLE)
                end, SHAKE_SCREEN_DELAY * i)
            end
        end},

        {function(callback)
            DelayCallMgr.DelayCall(function()
                self:FadeOut(0.5, callback)
            end, duration - 0.5)
        end},

        {function(callback)
            self:PlayEffectsByConfig(self.effectConfig.streak, self.side, BattleConstants.TROOP_LOC_NONE, nil, nil, callback)
        end})

    funcChain:Run(callback)
end

return DispYunTaiShenJiangHorse